export function nextProductCode(prefix: string, products: Array<{ codigo?: unknown }>): string {
  const numericSuffixes = products
    .map((product) => String(product.codigo ?? '').trim())
    .filter((code) => code.toUpperCase().startsWith(prefix.toUpperCase()))
    .map((code) => code.slice(prefix.length))
    .filter((suffix) => /^\d+$/.test(suffix));
  const highestNumber = numericSuffixes.reduce((highest, suffix) => Math.max(highest, Number(suffix)), -1);
  const width = Math.max(4, ...numericSuffixes.map((suffix) => suffix.length));
  return `${prefix}${String(highestNumber + 1).padStart(width, '0')}`;
}
