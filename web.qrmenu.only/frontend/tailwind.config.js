/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{vue,js}'],
  theme: {
    extend: {
      colors: {
        gold: 'var(--gold)',
        slatebg: 'var(--bg)',
      },
      fontFamily: {
        sans: ['"Noto Sans Armenian"', '"Noto Sans"', 'system-ui', 'sans-serif'],
      },
    },
  },
  plugins: [],
}
