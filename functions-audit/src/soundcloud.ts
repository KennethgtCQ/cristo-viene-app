import {createHash} from "node:crypto";
import {getStorage} from "firebase-admin/storage";
import {getFirestore} from "firebase-admin/firestore";
import {defineSecret, defineString} from "firebase-functions/params";
import {logger} from "firebase-functions";
import {HttpsError, onCall} from "firebase-functions/v2/https";

const clientId = defineString("SOUNDCLOUD_CLIENT_ID");
const clientSecret = defineSecret("SOUNDCLOUD_CLIENT_SECRET");
const sourceUrl = defineString("SOUNDCLOUD_SOURCE_URL", {
  default: "https://soundcloud.com/cristovienecr",
});
const apiOrigin = "https://api.soundcloud.com";
const tokenUrl = "https://secure.soundcloud.com/oauth/token";

type Token = {value: string; expiresAt: number};
type SoundCloudResource = {
  urn?: string;
  kind?: string;
  sharing?: string;
  title?: string;
  username?: string;
  user?: {username?: string};
  created_at?: string;
  artwork_url?: string | null;
  permalink_url?: string;
  duration?: number;
};
type Page = {collection: SoundCloudResource[]; next_href?: string | null};

let cachedToken: Token | undefined;
let tokenRequest: Promise<Token> | undefined;

async function accessToken(): Promise<Token> {
  if (cachedToken && cachedToken.expiresAt > Date.now() + 60_000) return cachedToken;
  tokenRequest ??= (async () => {
    const credentials = Buffer.from(clientId.value() + ":" + clientSecret.value()).toString("base64");
    const response = await fetch(tokenUrl, {
      method: "POST",
      headers: {Authorization: "Basic " + credentials},
      body: new URLSearchParams({grant_type: "client_credentials"}),
      redirect: "error",
      signal: AbortSignal.timeout(10_000),
    });
    if (!response.ok) throw new Error("SoundCloud OAuth HTTP " + response.status);
    const token = await response.json() as {access_token?: string; expires_in?: number};
    if (!token.access_token || !token.expires_in) throw new Error("SoundCloud OAuth response incomplete");
    cachedToken = {value: token.access_token, expiresAt: Date.now() + token.expires_in * 1000};
    return cachedToken;
  })().finally(() => { tokenRequest = undefined; });
  return tokenRequest;
}

async function api<T>(path: string): Promise<T> {
  let url = new URL(path, apiOrigin);
  let token = await accessToken();
  let retried = false;
  for (let hop = 0; hop < 5; hop++) {
    if (url.origin !== apiOrigin) throw new Error("Unexpected SoundCloud API host");
    const response = await fetch(url, {
      headers: {Authorization: "OAuth " + token.value, Accept: "application/json"},
      redirect: "manual",
      signal: AbortSignal.timeout(10_000),
    });
    if (response.status === 302) {
      const location = response.headers.get("location");
      if (!location) throw new Error("SoundCloud redirect without location");
      url = new URL(location, url);
      continue;
    }
    if (response.status === 401 && !retried) {
      if (cachedToken === token) cachedToken = undefined;
      token = await accessToken();
      retried = true;
      continue;
    }
    if (!response.ok) throw new Error("SoundCloud API HTTP " + response.status);
    return await response.json() as T;
  }
  throw new Error("Too many SoundCloud API redirects");
}

async function collection(path: string): Promise<SoundCloudResource[]> {
  const items: SoundCloudResource[] = [];
  const seen = new Set<string>();
  let next: string | null | undefined = path;
  while (next) {
    if (seen.has(next)) throw new Error("Repeated SoundCloud page");
    seen.add(next);
    const page: Page | SoundCloudResource[] = await api(next);
    if (Array.isArray(page)) return items.concat(page);
    items.push(...page.collection);
    next = page.next_href;
  }
  return items;
}

function publicPermalink(value?: string): string | undefined {
  const url = URL.parse(value ?? "");
  if (url?.origin === "https://soundcloud.com" && url.pathname !== "/" && !url.username && !url.password) {
    return url.origin + url.pathname;
  }
  return undefined;
}

async function catalog() {
  const source = publicPermalink(sourceUrl.value().trim());
  if (!source) throw new HttpsError("failed-precondition", "Configura un perfil o playlist público de SoundCloud.");

  // La pestaña /sets pertenece al perfil; una playlist tiene un segmento más.
  const profileOrPlaylist = source.replace(/^(https:\/\/soundcloud\.com\/[^/]+)\/sets\/?$/, "$1");
  const resolved = await api<SoundCloudResource>("/resolve?" + new URLSearchParams({url: profileOrPlaylist}));
  if (!resolved.urn) throw new Error("SoundCloud source has no URN");
  let playlists: SoundCloudResource[];
  if (resolved.kind === "user") {
    playlists = await collection("/users/" + encodeURIComponent(resolved.urn) +
      "/playlists?show_tracks=false&linked_partitioning=true&limit=100");
  } else if (resolved.kind === "playlist" && resolved.sharing !== "private") {
    playlists = [resolved];
  } else {
    throw new HttpsError("failed-precondition", "Usa un perfil o playlist público de SoundCloud.");
  }

  const result = [];
  for (const playlist of playlists) {
    if (!playlist.urn || playlist.sharing === "private") continue;
    const tracks = await collection("/playlists/" + encodeURIComponent(playlist.urn) +
      "/tracks?linked_partitioning=true");
    for (const track of tracks) {
      const permalink = publicPermalink(track.permalink_url);
      if (!track.urn || !track.title || !permalink || track.sharing === "private") continue;
      const timestamp = Date.parse(track.created_at ?? "");
      result.push({
        id: playlist.urn + "/" + track.urn,
        serie: playlist.title ?? "",
        titulo: track.title,
        autor: track.user?.username ?? playlist.user?.username ?? resolved.username ?? "",
        minutos: Math.round((track.duration ?? 0) / 60_000),
        fecha: Number.isFinite(timestamp) ? new Date(timestamp).toISOString() : null,
        imagenUrl: track.artwork_url ?? playlist.artwork_url ?? "",
        permalink,
      });
    }
  }
  return result;
}

// Evita que aperturas simultáneas dupliquen las consultas al mismo catálogo.
type Catalogo = {predicas: Awaited<ReturnType<typeof catalog>>, vence: number};
const cincoDias = 5 * 24 * 60 * 60_000;
let pendingCatalog: Promise<Catalogo> | undefined;
let copia: Catalogo | undefined;
let reintentarDesde = 0;

async function catalogoEnCache(): Promise<Catalogo> {
  if (copia && Date.now() < copia.vence) return copia;
  if (Date.now() < reintentarDesde) {
    if (copia) return copia;
    throw new HttpsError("unavailable", "Reintenta en unos minutos.");
  }
  const archivo = getStorage().bucket().file("cache-servidor/predicas-" +
    createHash("sha256").update(sourceUrl.value()).digest("hex") + ".json");
  try {
    if (!copia) {
      try {
        const [bytes] = await archivo.download();
        copia = JSON.parse(bytes.toString()) as Catalogo;
        if (Date.now() < copia.vence) return copia;
      } catch (error) {
        if ((error as {code?: number}).code !== 404) throw error;
      }
    }
    const nueva = {predicas: await catalog(), vence: Date.now() + cincoDias};
    await archivo.save(JSON.stringify(nueva), {contentType: "application/json", resumable: false});
    copia = nueva;
    return nueva;
  } catch (error) {
    reintentarDesde = Date.now() + 5 * 60_000;
    if (copia) return copia;
    throw error;
  }
}

export const catalogoPredicasSoundCloud = onCall({
  region: "us-central1",
  maxInstances: 1,
  timeoutSeconds: 120,
  secrets: [clientSecret],
}, async ({auth}) => {
  if (!auth) throw new HttpsError("unauthenticated", "Inicia sesión para consultar las prédicas.");
  const perfil = await getFirestore().collection("usuarios").doc(auth.uid).get();
  if (perfil.get("activo") !== true) throw new HttpsError("permission-denied", "Perfil inactivo.");
  pendingCatalog ??= catalogoEnCache().finally(() => { pendingCatalog = undefined; });
  try {
    return await pendingCatalog;
  } catch (error) {
    if (error instanceof HttpsError) throw error;
    logger.error("Error consultando SoundCloud", {
      motivo: error instanceof Error ? error.message : "Error inesperado",
    });
    throw new HttpsError("unavailable", "No se pudo consultar SoundCloud.");
  }
});
