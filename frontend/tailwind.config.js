/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        primary: {
          50: '#E8F5E9',
          100: '#C8E6C9',
          200: '#A5D6A7',
          300: '#81C784',
          400: '#66BB6A',
          500: '#4CAF50',
          600: '#43A047',
          700: '#388E3C',
          800: '#2E7D32',
          900: '#1B5E20',
        },
        surface: '#F5F7FA',
        'text-primary': '#212121',
        'text-secondary': '#757575',
        'calorie-orange': '#FF6B35',
        'protein-blue': '#2196F3',
        'carbs-amber': '#FFB300',
        'fats-red': '#EF5350',
        'fiber-green': '#66BB6A',
      },
      fontFamily: {
        poppins: ['Poppins', 'sans-serif'],
      },
      borderRadius: {
        'card': '16px',
        'btn': '12px',
        'chip': '20px',
      },
      boxShadow: {
        'card': '0 4px 10px rgba(0, 0, 0, 0.08)',
        'elevated': '0 8px 20px rgba(76, 175, 80, 0.3)',
        'action': '0 6px 16px rgba(0, 0, 0, 0.15)',
      },
      animation: {
        'pulse-mic': 'pulseMic 1s ease-in-out infinite',
        'fade-in': 'fadeIn 0.6s ease-out',
        'slide-up': 'slideUp 0.5s ease-out',
        'scale-in': 'scaleIn 0.3s ease-out',
      },
      keyframes: {
        pulseMic: {
          '0%, 100%': { transform: 'scale(1)' },
          '50%': { transform: 'scale(1.3)' },
        },
        fadeIn: {
          '0%': { opacity: '0' },
          '100%': { opacity: '1' },
        },
        slideUp: {
          '0%': { opacity: '0', transform: 'translateY(20px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },
        scaleIn: {
          '0%': { opacity: '0', transform: 'scale(0.9)' },
          '100%': { opacity: '1', transform: 'scale(1)' },
        },
      },
    },
  },
  plugins: [],
}
