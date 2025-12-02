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

    const amount = price.amount / 100
    const currency = price.currency || 'BRL'

    // Standardize symbols
    const symbols = {
      'USD': '$',
      'EUR': '€',
      'BRL': 'R$'
    }

    const symbol = symbols[currency] || currency

    // Format number with pt-BR locale (comma for decimals)
    const formattedNumber = new Intl.NumberFormat('pt-BR', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    }).format(amount)

    return `${symbol} ${formattedNumber}`
  }

  // Handle string/number format (assume BRL if just a number)
  if (!price || price === '0.00' || price === 0 || price === '0') {
    return 'Grátis'
  }

  // If it's a simple number/string, format as BRL
  const formattedNumber = new Intl.NumberFormat('pt-BR', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  }).format(parseFloat(price))

  return `R$ ${formattedNumber}`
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
