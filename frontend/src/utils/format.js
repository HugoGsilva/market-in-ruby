// Utility functions for formatting data

/**
 * Format price from API response
 * The API returns price as an object: { amount: 1499, currency: "USD", formatted: "14.99 $" }
 * @param {object|string|number} price - Price from API
 * @returns {string} Formatted price string
 */
export const formatPrice = (price) => {
  // Handle object format from API: { amount, currency, formatted }
  if (price && typeof price === 'object') {
    if (price.amount === 0) {
      return 'Grátis'
    }
    // Use formatted if available, otherwise calculate from cents
    if (price.formatted) {
      return `R$ ${price.formatted.replace(' $', '').replace('$', '')}`
    }
    return `R$ ${(price.amount / 100).toFixed(2)}`
  }
  // Handle string/number format
  if (!price || price === '0.00' || price === 0 || price === '0') {
    return 'Grátis'
  }
  return `R$ ${parseFloat(price).toFixed(2)}`
}

/**
 * Get numeric price value from API response (in currency units, not cents)
 * @param {object|string|number} price - Price from API
 * @returns {number} Price as number
 */
export const getPriceValue = (price) => {
  if (price && typeof price === 'object') {
    return price.amount / 100
  }
  return parseFloat(price) || 0
}

/**
 * Format date to locale string
 * @param {string} dateString - ISO date string
 * @returns {string} Formatted date
 */
export const formatDate = (dateString) => {
  if (!dateString) return ''
  return new Date(dateString).toLocaleDateString('pt-BR')
}
