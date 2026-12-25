/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        void: '#08090D',
        crimson: {
          deep: '#170A0F',
          web: '#241014',
          subtle: '#2E151A',
        },
        spider: {
          red: '#E83345',
          'red-glow': 'rgba(232, 51, 69, 0.25)',
          dark: '#B01826',
        },
        suit: {
          cyan: '#35C8F2',
          'cyan-glow': 'rgba(53, 200, 242, 0.25)',
          teal: '#20A8D8',
        },
        surface: {
          DEFAULT: '#0D0E12',
          card: '#12141A',
          border: 'rgba(255, 255, 255, 0.08)',
          'border-red': 'rgba(232, 51, 69, 0.3)',
          'border-cyan': 'rgba(53, 200, 242, 0.3)',
        },
        text: {
          primary: '#F1F0ED',
          muted: '#9A969C',
          dim: '#656267',
        }
      },
      fontFamily: {
        sans: [
          '-apple-system',
          'BlinkMacSystemFont',
          '"SF Pro Display"',
          '"SF Pro Text"',
          'system-ui',
          'sans-serif'
        ],
        mono: [
          '"SF Mono"',
          'ui-monospace',
          'Menlo',
          'Monaco',
          'Consolas',
          'monospace'
        ],
      },
      animation: {
        'pulse-slow': 'pulse 3s cubic-bezier(0.4, 0, 0.6, 1) infinite',
        'float': 'float 4s ease-in-out infinite',
      },
      keyframes: {
        float: {
          '0%, 100%': { transform: 'translateY(0px)' },
          '50%': { transform: 'translateY(-6px)' },
        }
      }
    },
  },
  plugins: [],
}
