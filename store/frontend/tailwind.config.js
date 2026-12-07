/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{vue,js}'],
  theme: {
    extend: {
      colors: {
        ink: {
          950: '#0f1419',
          900: '#1a2332',
          800: '#243044',
          700: '#2f3f56',
        },
        accent: {
          DEFAULT: '#2f9e7a',
          dark: '#247a5e',
        },
      },
      minHeight: {
        touch: '44px',
      },
    },
  },
  plugins: [],
}
