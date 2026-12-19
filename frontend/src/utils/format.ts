const priceFormatter = new Intl.NumberFormat('ru-RU', {
  style: 'currency',
  currency: 'RUB',
  minimumFractionDigits: 0,
  maximumFractionDigits: 2,
})

// 34990 → «34 990 ₽», 1999.5 → «1 999,5 ₽»
export function formatPrice(value: number): string {
  return priceFormatter.format(value)
}