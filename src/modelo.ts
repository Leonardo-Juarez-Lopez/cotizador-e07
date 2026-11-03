export type Puente = 'comercio_mundial' | 'colombia';

export type TipoCarga = 'general' | 'refrigerada' | 'peligrosa' | 'sobredimensionada';

export interface EmbarqueGeneral {
  id: string;
  pesoKg: number;
  distanciaKm: number;
  tipo: 'general';
  puente: Puente;
}

export interface EmbarqueRefrigerada {
  id: string;
  pesoKg: number;
  distanciaKm: number;
  tipo: 'refrigerada';
  puente: Puente;
}

export interface EmbarquePeligrosa {
  id: string;
  pesoKg: number;
  distanciaKm: number;
  tipo: 'peligrosa';
  puente: Puente;
  numeroUn: string;
}

export interface EmbarqueSobredimensionada {
  id: string;
  pesoKg: number;
  distanciaKm: number;
  tipo: 'sobredimensionada';
  puente: Puente;
  permiso: string;
}

export type Embarque =
  | EmbarqueGeneral
  | EmbarqueRefrigerada
  | EmbarquePeligrosa
  | EmbarqueSobredimensionada;

export interface Borrador {
  estado: 'borrador';
  embarque: Embarque;
}

export interface Cotizacion {
  fleteBruto: number;
  descuento: number;
  flete: number;
  cuotaPuente: number;
  recargo: number;
  ajusteMinimo: number;
  total: number;
}

export interface Cotizado {
  estado: 'cotizado';
  embarque: Embarque;
  cotizacion: Cotizacion;
}

export type MotivoRechazo = 'peso_invalido' | 'distancia_invalida' | 'excede_peso_maximo';

export interface Rechazado {
  estado: 'rechazado';
  embarque: Embarque;
  motivo: MotivoRechazo;
}

export type ResultadoCotizacion = Cotizado | Rechazado;

export interface Despachado {
  estado: 'despachado';
  folio: string;
  embarque: Embarque;
  cotizacion: Cotizacion;
}

export interface Reglas {
  tarifaKm: number;
  cuotaPuente: Record<Puente, number>;
  descuento: {
    umbralKg: number;
    pct: number;
    criterio: 'a_partir_de' | 'mas_de';
  };
  recargo: Record<TipoCarga, { pct: number; fija: number }>;
  baseRecargo: 'subtotal' | 'flete';
  minimo: number;
  pesoMaximoKg: number;
}

export function cotizar(borrador: Borrador, reglas: Reglas): ResultadoCotizacion {
  const { embarque } = borrador;

  if (embarque.pesoKg <= 0) {
    return { estado: 'rechazado', embarque, motivo: 'peso_invalido' };
  }

  if (embarque.distanciaKm <= 0) {
    return { estado: 'rechazado', embarque, motivo: 'distancia_invalida' };
  }

  if (embarque.tipo !== 'sobredimensionada' && embarque.pesoKg > reglas.pesoMaximoKg) {
    return { estado: 'rechazado', embarque, motivo: 'excede_peso_maximo' };
  }

  const fleteBruto = embarque.distanciaKm * reglas.tarifaKm;

  let descuento = 0;
  if (
    (reglas.descuento.criterio === 'a_partir_de' && embarque.pesoKg >= reglas.descuento.umbralKg) ||
    (reglas.descuento.criterio === 'mas_de' && embarque.pesoKg > reglas.descuento.umbralKg)
  ) {
    descuento = Math.round((fleteBruto * reglas.descuento.pct) / 100);
  }

  const flete = fleteBruto - descuento;
  const cuotaPuente = reglas.cuotaPuente[embarque.puente];
  const configRecargo = reglas.recargo[embarque.tipo];
  const baseRecargo = reglas.baseRecargo === 'subtotal' ? flete + cuotaPuente : flete;
  const recargo = Math.round((baseRecargo * configRecargo.pct) / 100) + configRecargo.fija;

  const subtotal = flete + cuotaPuente + recargo;
  const total = Math.max(subtotal, reglas.minimo);
  const ajusteMinimo = total - subtotal;

  const cotizacion: Cotizacion = {
    fleteBruto,
    descuento,
    flete,
    cuotaPuente,
    recargo,
    ajusteMinimo,
    total,
  };

  return {
    estado: 'cotizado',
    embarque,
    cotizacion,
  };
}

export function despachar(cotizado: Cotizado, folio: string): Despachado {
  return {
    estado: 'despachado',
    folio,
    embarque: cotizado.embarque,
    cotizacion: cotizado.cotizacion,
  };
}