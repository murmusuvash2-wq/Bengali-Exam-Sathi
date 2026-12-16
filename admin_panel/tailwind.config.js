/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ['./src/**/*.{js,ts,jsx,tsx,mdx}'],
  theme: {
    extend: {
      colors: {
        canvas: '#F7F8FA',
        ink: '#141824',
        muted: '#5C6476',
        hairline: '#E3E7F0',
        indigoBrand: '#1E3A8A',
        saffron: '#D97706',
      },
    },
  },
  plugins: [],
};
