import {cacheBajoDemanda, Copia} from "./cacheCatalogo";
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
  tracks?: SoundCloudResource[];
  track_count?: number;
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
    if (!response.ok) {
      throw new Error("SoundCloud API HTTP " + response.status + " (" + url.pathname.split("/")[1] + ")");
    }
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

type Pistas = Array<{
  id: string; serie: string; titulo: string; autor: string; minutos: number;
  fecha: string | null; imagenUrl: string; permalink: string;
}>;

async function catalog(anterior: Copia<Pistas> | undefined, marcarParcial: () => void) {
  const inicio = Date.now();
  const source = publicPermalink(sourceUrl.value().trim());
  if (!source) throw new HttpsError("failed-precondition", "Configura un perfil o playlist público de SoundCloud.");

  // La pestaña /sets pertenece al perfil; una playlist tiene un segmento más.
  const profileOrPlaylist = source.replace(/^(https:\/\/soundcloud\.com\/[^/]+)\/sets\/?$/, "$1");
  const resolved = await api<SoundCloudResource>("/resolve?" + new URLSearchParams({url: profileOrPlaylist}));
  if (!resolved.urn) throw new Error("SoundCloud source has no URN");
  let playlists: SoundCloudResource[];
  if (resolved.kind === "user") {
    playlists = await collection("/users/" + encodeURIComponent(resolved.urn) +
      "/playlists?show_tracks=true&linked_partitioning=true&limit=10");
  } else if (resolved.kind === "playlist" && resolved.sharing !== "private") {
    playlists = [resolved];
  } else {
    throw new HttpsError("failed-precondition", "Usa un perfil o playlist público de SoundCloud.");
  }

  const result: Pistas = [];
  const pendientes: SoundCloudResource[] = [];
  for (const playlist of playlists) {
    if (!playlist.urn || playlist.sharing === "private") continue;
    const tracks = playlist.tracks;
    if (tracks && tracks.length === playlist.track_count &&
        tracks.every(t => t.urn && t.title && t.permalink_url)) {
      result.push(...pistasPublicas(playlist, tracks));
      continue;
    }
    const previas = anterior?.parcial
      ? anterior.predicas.filter(p => p.id.startsWith(playlist.urn + "/"))
      : [];
    if (previas.length && previas.length === playlist.track_count) result.push(...previas);
    else pendientes.push(playlist);
  }
  for (const playlist of pendientes) {
    try {
      if (Date.now() - inicio > 90_000) throw new Error("Tiempo de actualización agotado");
      const tracks = await collection("/playlists/" + encodeURIComponent(playlist.urn!) +
        "/tracks?linked_partitioning=true&limit=100");
      result.push(...pistasPublicas(playlist, tracks));
    } catch (error) {
      if (!result.length) throw error;
      logger.warn("Catálogo parcial de Prédicas", {cantidad: result.length,
        motivo: error instanceof Error ? error.message : "Error inesperado"});
      marcarParcial();
      break;
    }
  }
  logger.info("Prédicas procesadas", {listas: playlists.length, consultasAdicionales: pendientes.length, cantidad: result.length});
  return result;

  function pistasPublicas(playlist: SoundCloudResource, tracks: SoundCloudResource[]) {
    const pistas = [];
    for (const track of tracks) {
      const permalink = publicPermalink(track.permalink_url);
      if (!track.urn || !track.title || !permalink || track.sharing === "private") continue;
      const timestamp = Date.parse(track.created_at ?? "");
      pistas.push({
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
    return pistas;
  }
}

const obtenerCatalogo = cacheBajoDemanda<Pistas>({
  async recuperar() {
    try {
      const [bytes] = await archivoCatalogo().download();
      return JSON.parse(bytes.toString()) as Copia<Pistas>;
    } catch (error) {
      if ((error as {code?: number}).code !== 404) {
        logger.warn("No se pudo leer la copia de Prédicas en Storage", {
          codigo: (error as {code?: number}).code,
        });
      }
      return undefined;
    }
  },
  actualizar: catalog,
  async guardar(copia) {
    try {
      await archivoCatalogo().save(JSON.stringify(copia), {contentType:"application/json",resumable:false});
    } catch (error) {
      logger.warn("No se pudo guardar la copia de Prédicas en Storage", {
        codigo: (error as {code?: number}).code,
      });
    }
  },
});

function archivoCatalogo() {
  const origen = createHash("sha256").update(sourceUrl.value()).digest("hex");
  return getStorage().bucket().file("cache-servidor/predicas-" + origen + ".json");
}

export const catalogoPredicasSoundCloud = onCall({
  region: "us-central1",
  maxInstances: 1,
  timeoutSeconds: 120,
  secrets: [clientSecret],
}, async ({auth, data}) => {
  await validarPerfil(auth?.uid);
  const inicio = data?.inicio ?? 0;
  const consulta = data?.consulta ?? "";
  if (!Number.isSafeInteger(inicio) || inicio < 0 || typeof consulta !== "string" || consulta.length > 300) {
    throw new HttpsError("invalid-argument", "Página o búsqueda inválida.");
  }
  try {
    const copia = await obtenerCatalogo();
    const texto = consulta.trim().toLowerCase();
    const lista = copia.predicas.filter(p => !texto ||
      [p.titulo, p.serie, p.autor].join(" ").toLowerCase().includes(texto));
    lista.sort((a, b) => (b.fecha ?? "").localeCompare(a.fecha ?? "") || a.id.localeCompare(b.id));
    return {
      predicas: lista.slice(inicio, inicio + 10),
      hayMas: inicio + 10 < lista.length,
      vence: copia.vence,
    };
  } catch (error) {
    if (error instanceof HttpsError) throw error;
    logger.error("Error consultando SoundCloud", {
      motivo: error instanceof Error ? error.message : "Error inesperado",
    });
    throw new HttpsError("unavailable", "No se pudo consultar SoundCloud.");
  }
});

async function validarPerfil(uid?: string) {
  if (!uid) throw new HttpsError("unauthenticated", "Inicia sesión para consultar las prédicas.");
  const perfil = await getFirestore().collection("usuarios").doc(uid).get();
  if (perfil.get("activo") !== true) throw new HttpsError("permission-denied", "Perfil inactivo.");
}

// Los enlaces de la API todavía requieren OAuth. Solo el CDN recibe al reproductor.
async function resolverAudio(enlace: string) {
  let url = new URL(enlace);
  for (let salto = 0; salto < 5; salto++) {
    if (url.protocol !== "https:") break;
    if (url.origin !== apiOrigin) {
      logger.info("Destino de audio", {host: url.hostname, saltos: salto});
      return url.href;
    }
    const token = await accessToken();
    const respuesta = await fetch(url, {
      headers: {Authorization: "OAuth " + token.value},
      redirect: "manual",
      signal: AbortSignal.timeout(10_000),
    });
    const destino = respuesta.headers.get("location");
    if (!destino || respuesta.status < 300 || respuesta.status >= 400) {
      throw new Error("SoundCloud API HTTP " + respuesta.status + " (stream)");
    }
    url = new URL(destino, url);
  }
  throw new Error("Invalid SoundCloud stream");
}

export const audioPredicaSoundCloud = onCall({
  region: "us-central1",
  maxInstances: 1,
  timeoutSeconds: 120,
  secrets: [clientSecret],
}, async ({auth, data}) => {
  await validarPerfil(auth?.uid);
  const id = data?.id;
  if (typeof id !== "string" || !id || id.length > 256) {
    throw new HttpsError("invalid-argument", "Falta la prédica.");
  }
  try {
    const copia = await obtenerCatalogo();
    const pista = copia.predicas.find(p => p.id === id);
    if (!pista) throw new HttpsError("not-found", "Prédica fuera del catálogo.");
    const urn = pista.id.split("/").pop()!;
    const audio = await api<{hls_aac_160_url?: string; hls_aac_96_url?: string}>(
      "/tracks/" + encodeURIComponent(urn) + "/streams"
    );
    const url = audio.hls_aac_160_url || audio.hls_aac_96_url;
    if (!url || !url.startsWith("https://")) {
      throw new HttpsError("failed-precondition", "Audio no disponible para reproducción.");
    }
    return {url: await resolverAudio(url)};
  } catch (error) {
    if (error instanceof HttpsError) throw error;
    logger.warn("No se pudo abrir la pista", {
      motivo: error instanceof Error && error.message.startsWith("SoundCloud API HTTP")
        ? error.message : "Error de reproducción",
    });
    throw new HttpsError("unavailable", "No se pudo consultar el audio.");
  }
});
