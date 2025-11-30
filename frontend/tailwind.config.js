/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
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
        // Bege Claro/Marrom - Fundo e Cards (Invertido para Light Mode)
        dark: {
          50: '#3d2b1f', // Títulos/Destaques (Marrom Café)
          100: '#4a3728', // Texto Principal (Marrom Escuro)
          200: '#5d4a3b',
          300: '#705d4e',
          400: '#6b5344', // Texto Secundário (Marrom Médio)
          500: '#a8998e',
          600: '#c4b9b0',
          700: '#e6e2dd', // Bordas
          800: '#fffdf9', // Cards (Off-white)
          900: '#e8e4de', // Detalhes/Bordas
          950: '#f5f0eb', // Fundo (Bege Claro)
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
