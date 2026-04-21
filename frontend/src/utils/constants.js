// ─── Gemini API Key ─────────────────────────────────────────
// Get yours at: https://aistudio.google.com/app/apikey
export const GEMINI_API_KEY = 'YOUR_GEMINI_API_KEY';

// ─── Supported Languages ────────────────────────────────────
export const LANGUAGES = [
  { name: 'English', code: 'en-IN', native: 'English' },
  { name: 'Hindi', code: 'hi-IN', native: 'हिन्दी' },
  { name: 'Tamil', code: 'ta-IN', native: 'தமிழ்' },
  { name: 'Telugu', code: 'te-IN', native: 'తెలుగు' },
  { name: 'Bengali', code: 'bn-IN', native: 'বাংলা' },
  { name: 'Marathi', code: 'mr-IN', native: 'मराठी' },
  { name: 'Gujarati', code: 'gu-IN', native: 'ગુજરાતી' },
  { name: 'Kannada', code: 'kn-IN', native: 'ಕನ್ನಡ' },
  { name: 'Malayalam', code: 'ml-IN', native: 'മലയാളം' },
  { name: 'Hinglish', code: 'en-IN', native: 'Hinglish' },
];

// ─── Food Emoji Mapping ─────────────────────────────────────
export function getFoodEmoji(name) {
  const n = name.toLowerCase();
  if (/roti|chapati|naan/.test(n)) return '🫓';
  if (/rice|chawal|biryani|pulao/.test(n)) return '🍚';
  if (/dal|lentil|sambar|rasam/.test(n)) return '🥘';
  if (/chicken|murgh/.test(n)) return '🍗';
  if (/egg|anda|omelette/.test(n)) return '🥚';
  if (/paneer/.test(n)) return '🧀';
  if (/dosa|idli|vada|uttapam/.test(n)) return '🥞';
  if (/curry|sabzi|vegetable|bhaji/.test(n)) return '🥬';
  if (/milk|lassi|chai|tea|coffee/.test(n)) return '🍵';
  if (/fruit|apple|banana|mango/.test(n)) return '🍎';
  if (/salad|raita/.test(n)) return '🥗';
  if (/fish|machhi/.test(n)) return '🐟';
  if (/paratha/.test(n)) return '🫓';
  if (/samosa|pakora|bhatura/.test(n)) return '🥟';
  if (/sweet|halwa|gulab|jalebi/.test(n)) return '🍮';
  if (/curd|yogurt|dahi/.test(n)) return '🥛';
  if (/chole|chana/.test(n)) return '🫘';
  return '🍽️';
}
