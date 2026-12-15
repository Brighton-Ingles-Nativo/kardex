export function formatProductNumber(value: string): string {
  return value.padStart(6, '0');
}

export function validProductNumber(value: string): boolean {
  return /^\d+$/.test(value) && /[1-9]/.test(value);
}

export function nextProductCodeFromCodes(prefix: string, codes: string[]): string {
  let highest = 0;
  const normalizedPrefix = prefix.toUpperCase();
  for (const code of codes) {
    if (!code.toUpperCase().startsWith(normalizedPrefix)) continue;
    const suffix = code.slice(prefix.length);
    if (validProductNumber(suffix) && Number.isSafeInteger(Number(suffix))) {
      highest = Math.max(highest, Number(suffix));
    }
  }
  return prefix + formatProductNumber(String(highest + 1));
}

export function nextProductCode(prefix: string, products: Array<{ codigo?: unknown }>): string {
  return nextProductCodeFromCodes(prefix, products.map(product => String(product.codigo ?? '').trim()));
}
