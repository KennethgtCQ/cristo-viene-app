export type Copia<T> = {predicas:T, vence:number};

export function cacheBajoDemanda<T>(origen: {
  recuperar(): Promise<Copia<T> | undefined>;
  actualizar(): Promise<T>;
  guardar(copia:Copia<T>): Promise<void>;
}, ahora = Date.now) {
  let copia: Copia<T> | undefined;
  let pendiente: Promise<Copia<T>> | undefined;
  let reintentarDesde = 0;
  async function obtener() {
    if (copia && ahora() < copia.vence) return copia;
    if (ahora() < reintentarDesde) {
      if (copia) return copia;
      throw new Error("Catálogo temporalmente indisponible");
    }
    try {
      copia ??= await origen.recuperar();
      if (copia && ahora() < copia.vence) return copia;
      const predicas = await origen.actualizar();
      const nueva = {predicas, vence: ahora() + 5 * 24 * 60 * 60_000};
      await origen.guardar(nueva);
      copia = nueva;
      return nueva;
    } catch (error) {
      reintentarDesde = ahora() + 5 * 60_000;
      if (copia) return copia;
      throw error;
    }
  }
  return () => pendiente ??= obtener().finally(() => { pendiente = undefined; });
}
