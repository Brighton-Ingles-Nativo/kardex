import type { Prisma } from "../src/generated/prisma/client";

type SeedRow<T> = T & { id: number };
type CompanyRow<T extends { empresaId: number }> = Omit<T, 'empresaId'>;

export type SeedRecords = {
  areas: SeedRow<CompanyRow<Prisma.AreaUncheckedCreateInput>>[];
  centrosCosto: SeedRow<CompanyRow<Prisma.CentroCostoUncheckedCreateInput>>[];
  kardex: SeedRow<CompanyRow<Prisma.KardexUncheckedCreateInput>>[];
  movimientosCabecera: SeedRow<CompanyRow<Prisma.MovimientoCabeceraUncheckedCreateInput>>[];
  movimientosDetalle: SeedRow<CompanyRow<Prisma.MovimientoDetalleUncheckedCreateInput>>[];
  permisos: SeedRow<Prisma.PermisoUncheckedCreateInput>[];
  productos: SeedRow<CompanyRow<Prisma.ProductoUncheckedCreateInput>>[];
  proyectos: SeedRow<CompanyRow<Prisma.ProyectoUncheckedCreateInput>>[];
  rolPermisos: { rolId: number; permisoId: number }[];
  roles: SeedRow<Omit<Prisma.RolUncheckedCreateInput, 'empresaId'>>[];
  terceros: SeedRow<CompanyRow<Prisma.TerceroUncheckedCreateInput>>[];
  tiposComprobante: SeedRow<CompanyRow<Prisma.TipoComprobanteUncheckedCreateInput>>[];
  tiposExistencia: SeedRow<CompanyRow<Prisma.TipoExistenciaUncheckedCreateInput>>[];
  tiposOperacion: SeedRow<CompanyRow<Prisma.TipoOperacionUncheckedCreateInput>>[];
  tiposTercero: SeedRow<CompanyRow<Prisma.TipoTerceroUncheckedCreateInput>>[];
  unidadesMedida: SeedRow<CompanyRow<Prisma.UnidadMedidaUncheckedCreateInput>>[];
  usuarioRoles: { usuarioId: number; rolId: number }[];
  usuarios: SeedRow<Prisma.UsuarioUncheckedCreateInput>[];
};

export function createSeedRecords(seedPasswordHash: string): SeedRecords {
  return {
    areas: [
      { id: 3, nombre: "MARKETING" },
      { id: 12, nombre: "INFORMATICA O IT" },
    ],
    centrosCosto: [
      { id: 76, codigo: "M00010", nombre: "FERIAS", descripcion: "", activo: true },
      { id: 167, codigo: "AL0004", nombre: "ALMACEN EN LOGISTICA", descripcion: "", activo: true },
    ],
    kardex: [
      { id: 1388, productoId: 872, movimientoDetalleId: 1447, fecha: new Date("2026-11-12T14:47:32.774974-05:00"), tipoOperacion: "SALIDA", cantidad: -1.0, costoUnitario: 0.0, costoTotal: 0.0, saldoCantidad: 0.0, saldoCostoUnitario: 0.0, saldoCostoTotal: 0.0 },
    ],
    movimientosCabecera: [
      { id: 287, fecha: new Date("2026-11-12T14:47:32.774974-05:00"), tipoOperacion: "SALIDA", tipoComprobante: "00", numeroComprobante: "0000001007", observaciones: "ACTIVACIÓN CATÓLICA - CON CARGADOR", terceroId: 507, estado: "CONFIRMADO", moneda: "PEN", tipoCambio: 1.0, serieComprobante: "2026", codigoOperacionSunat: "08", areaId: 3, proyectoId: 3, centroCostoId: 76, documentoPdf: null, usuarioId: 4 },
    ],
    movimientosDetalle: [
      { id: 1447, cabeceraId: 287, productoId: 872, cantidad: 1.0, precioUnitario: 0.0, porcentajeDescuento: 0.0, porcentajeImpuesto: 18.0, costoUnitario: 0.0, costoTotal: 0.0 },
    ],
    permisos: [
      { id: 6, modulo: "terceros", accion: "ver", descripcion: "Ver directorio" },
      { id: 26, modulo: "roles", accion: "eliminar", descripcion: "Eliminar roles" },
    ],
    productos: [
      { id: 872, codigo: "MKT00050", nombre: "PARLANTE JBL PARTY BOX STAGE 320 (PARCIALMENTE ABOLLADO) + CABLE 2 PINES  (ACTIVO N° 000812)", unidadMedida: "UND", tipoMercaderia: "UTILES DE MARKETING", stockActual: 0.0, costoPromedio: 0.0, stockMinimo: 0.0, codigoExistenciaSunat: "01" },
      { id: 1594, codigo: "PRO00081", nombre: "M^2 DE PISO 60X60 GRES PORC. SIENA BEIGE EXT. 1.44 - CELIMA", unidadMedida: "UND", tipoMercaderia: "PROYECTOS", stockActual: 40.32, costoPromedio: 31.3559, stockMinimo: 0.0, codigoExistenciaSunat: "19" },
    ],
    proyectos: [
      { id: 3, nombre: "900 GENERAL" },
      { id: 11, nombre: "908 PUERTO MADERO- SUMMER PARK" },
    ],
    rolPermisos: [
      { rolId: 2, permisoId: 6 },
    ],
    roles: [
      { id: 2, nombre: "ALMACENERO", descripcion: "Gestión de productos, movimientos y terceros", esSistema: false },
      { id: 4, nombre: "JEFE_ALMACEN", descripcion: "Almacenero con capacidad de anular movimientos", esSistema: false },
    ],
    terceros: [
      { id: 507, tipoTercero: "TRABAJADOR", documentoIdentidad: "46830113", razonSocial: "LOAYZA VALDIVIA LIZBETH CAROLINA", direccion: "", telefono: "", email: "", tipoDocumentoSunat: "1" },
      { id: 574, tipoTercero: "PROVEEDOR", documentoIdentidad: "20455161135", razonSocial: "DISTRIBUCIÓN DE MATERIALES Y ACABADOS DE CONSTRUCCIÓN DIMACO S.A.C.", direccion: "CAL.BONIFAZ NRO. 108 URB. MARIA ISABEL AREQUIPA - AREQUIPA - AREQUIPA", telefono: "990 004 957", email: "lcalizaya@dimacoaqp.com", tipoDocumentoSunat: "6" },
    ],
    tiposComprobante: [
      { id: 5, codigoSunat: "00", nombre: "OTROS" },
      { id: 54, codigoSunat: "13", nombre: "REQUERIMIENTO" },
    ],
    tiposExistencia: [
      { id: 600, codigoSunat: "19", nombre: "PROYECTOS" },
      { id: 604, codigoSunat: "01", nombre: "MERCADERIA" },
      { id: 608, codigoSunat: "05", nombre: "SUMINISTROS DIVERSOS" },
    ],
    tiposOperacion: [
      { id: 7, codigoSunat: "08", nombre: "SALIDAS", tipoMovimiento: "SALIDA" },
      { id: 8, codigoSunat: "99", nombre: "AJUSTE / OTROS", tipoMovimiento: "AJUSTE" },
    ],
    tiposTercero: [
      { id: 2, nombre: "PROVEEDOR" },
      { id: 5, nombre: "TRABAJADOR" },
    ],
    unidadesMedida: [
      { id: 85, nombre: "UND" },
      { id: 3280, nombre: "KG" },
    ],
    usuarioRoles: [
      { usuarioId: 4, rolId: 4 },
    ],
    usuarios: [
      { id: 4, nombre: "Juan Quispe", email: "logistica@palmadelrioinmobiliaria.org", passwordHash: seedPasswordHash, activo: true, creadoEn: new Date("2026-05-20T14:34:32.126791-05:00"), ultimoLogin: new Date("2026-11-12T16:14:38.017569-05:00") },
    ],
  };
}
