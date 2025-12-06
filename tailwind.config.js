/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    './app/**/*.html.erb',
    './app/**/*.vue',
    './app/**/*.js',
    './app/**/*.ts',
  ],
  darkMode: 'class',
  theme: {
    extend: {
      fontFamily: {
        sans: ['Roboto Flex', 'system-ui', 'sans-serif'],
      },
    },
  },
  plugins: [],
} 