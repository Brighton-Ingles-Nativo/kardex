import path from 'path';

export function comprobanteUrl(filePath: string | null, empresaId: number): string | null {
  if (!filePath) return null;
  const filename = path.basename(filePath);
  if (!/^\d+-\d+\.pdf$/i.test(filename)) return null;
  return `/api/archivos/comprobantes/${encodeURIComponent(filename)}?empresaId=${empresaId}`;
}
