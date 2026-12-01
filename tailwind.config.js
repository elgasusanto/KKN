/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        canvas: '#F8FAF7',
        ivory: '#F7F9EE',
        skywash: '#E6F0F8',
        forest: {
          DEFAULT: '#3F6B3A',
          dark: '#2B4B28',
          deep: '#18221D',
          leaf: '#58B95A',
          sage: '#A8C97A',
          tint: '#DDECC8',
          mist: '#EDF3E8'
        },
        ink: {
          DEFAULT: '#18221D',
          muted: '#52635B',
          subtle: '#7B8C84'
        },
        blueprint: '#D2DDD6'
      },
      fontFamily: {
        serif: ['"Playfair Display"', 'Georgia', 'serif'],
        sans: ['Inter', 'system-ui', '-apple-system', 'sans-serif'],
        mono: ['"JetBrains Mono"', 'ui-monospace', 'SFMono-Regular', 'monospace']
      }
    }
  },
  plugins: []
};
