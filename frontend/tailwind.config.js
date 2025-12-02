/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  darkMode: 'class',
  theme: {
    extend: {
      colors: {
        // Marrom Café - Cor primária (#8b5a2b)
        primary: {
          50: '#fbf7f4',
          100: '#f5ede6',
          200: '#ebdccf',
          300: '#dec2ad',
          400: '#ce9f82',
          500: '#8b5a2b',
          600: '#7d4d25',
          700: '#663d1e',
          800: '#52311a',
          900: '#402716',
          950: '#24150b',
        },
        // Caramelo - Destaque secundário (#d4a574)
        accent: {
          50: '#fdf9f5',
          100: '#faefe6',
          200: '#f4decb',
          300: '#ecc6a5',
          400: '#e2a979',
          500: '#d4a574',
          600: '#c58a56',
          700: '#a36d40',
          800: '#855837',
          900: '#6b4830',
          950: '#3a2517',
        },
        // Cores Dinâmicas (Light/Dark Mode)
        dark: {
          50: 'rgb(var(--color-text-title) / <alpha-value>)', // Títulos
          100: 'rgb(var(--color-text-main) / <alpha-value>)', // Texto Principal
          200: '#5d4a3b',
          300: '#705d4e',
          400: 'rgb(var(--color-text-muted) / <alpha-value>)', // Texto Secundário
          500: 'rgb(var(--color-dark-500) / <alpha-value>)',
          600: 'rgb(var(--color-dark-600) / <alpha-value>)',
          700: 'rgb(var(--color-border) / <alpha-value>)', // Bordas
          800: 'rgb(var(--color-card) / <alpha-value>)', // Cards
          900: 'rgb(var(--color-dark-900) / <alpha-value>)',
          950: 'rgb(var(--color-bg) / <alpha-value>)', // Fundo
        },
        // Mel - Destaque/Preços (#e8b86d)
        price: {
          DEFAULT: '#e8b86d',
          500: '#e8b86d',
          600: '#d6a255', // Darker for hover
        }
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
        display: ['Poppins', 'system-ui', 'sans-serif'],
      },
      backgroundImage: {
        'gradient-radial': 'radial-gradient(var(--tw-gradient-stops))',
        'hero-pattern': 'linear-gradient(to bottom right, rgba(45, 212, 168, 0.1), rgba(251, 191, 36, 0.05))',
      },
    },
  },
  plugins: [],
}
