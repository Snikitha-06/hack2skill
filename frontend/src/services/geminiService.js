import { GoogleGenerativeAI } from '@google/generative-ai';
import { GEMINI_API_KEY } from '../utils/constants';

// ─── Check if API key is configured ────────────────────────
const isKeyConfigured = GEMINI_API_KEY && GEMINI_API_KEY !== 'YOUR_GEMINI_API_KEY';

let genAI = null;
if (isKeyConfigured) {
  genAI = new GoogleGenerativeAI(GEMINI_API_KEY);
}

const FOOD_PROMPT = `You are an expert Indian nutritionist AI. Extract food items from user input and return accurate nutritional data.

RULES:
1. Use Indian Food Composition Table (IFCT) values
2. Default portions: roti/chapati=40g, rice bowl=150g, dal=200ml, sabzi=150g, paratha=60g
3. Support Hindi, Hinglish, English, Tamil, Telugu, Bengali, Marathi, Gujarati, Kannada, Malayalam
4. Return ONLY a valid JSON array (no markdown, no explanation)
5. confidence should be 0.0 to 1.0

JSON structure:
[{"name":"English name","quantity":1.0,"unit":"piece/bowl/cup/plate","calories":120.0,"protein":3.5,"carbs":20.0,"fats":2.5,"fiber":1.2,"meal_type":"breakfast/lunch/dinner/snack","preparation":"method","confidence":0.90}]`;

function parseResponse(text) {
  let cleaned = text.trim();
  if (cleaned.startsWith('```json')) cleaned = cleaned.slice(7);
  else if (cleaned.startsWith('```')) cleaned = cleaned.slice(3);
  if (cleaned.endsWith('```')) cleaned = cleaned.slice(0, -3);
  cleaned = cleaned.trim();

  const start = cleaned.indexOf('[');
  const end = cleaned.lastIndexOf(']');
  if (start === -1 || end === -1) throw new Error('No JSON array found');

  return JSON.parse(cleaned.slice(start, end + 1));
}

// ─── Demo / Mock Data ───────────────────────────────────────
const MOCK_DATABASE = {
  'roti': { name: 'Roti (Chapati)', quantity: 1, unit: 'piece', calories: 120, protein: 3.5, carbs: 20, fats: 3.5, fiber: 1.2, meal_type: 'lunch', preparation: 'tandoor', confidence: 0.95 },
  'dal': { name: 'Dal (Lentil Curry)', quantity: 1, unit: 'bowl', calories: 180, protein: 9, carbs: 28, fats: 4, fiber: 5, meal_type: 'lunch', preparation: 'tempered', confidence: 0.92 },
  'rice': { name: 'Steamed Rice', quantity: 1, unit: 'bowl', calories: 206, protein: 4.3, carbs: 45, fats: 0.4, fiber: 0.6, meal_type: 'lunch', preparation: 'boiled', confidence: 0.94 },
  'chicken curry': { name: 'Chicken Curry', quantity: 1, unit: 'bowl', calories: 250, protein: 22, carbs: 8, fats: 14, fiber: 1.5, meal_type: 'dinner', preparation: 'gravy', confidence: 0.88 },
  'paratha': { name: 'Aloo Paratha', quantity: 1, unit: 'piece', calories: 180, protein: 4, carbs: 28, fats: 6, fiber: 1.8, meal_type: 'breakfast', preparation: 'pan-fried', confidence: 0.91 },
  'idli': { name: 'Idli', quantity: 2, unit: 'pieces', calories: 78, protein: 2, carbs: 16, fats: 0.2, fiber: 0.8, meal_type: 'breakfast', preparation: 'steamed', confidence: 0.96 },
  'dosa': { name: 'Masala Dosa', quantity: 1, unit: 'piece', calories: 206, protein: 5.5, carbs: 30, fats: 7, fiber: 1.5, meal_type: 'breakfast', preparation: 'pan-fried', confidence: 0.93 },
  'sambar': { name: 'Sambar', quantity: 1, unit: 'bowl', calories: 130, protein: 6, carbs: 18, fats: 3, fiber: 4, meal_type: 'breakfast', preparation: 'boiled', confidence: 0.90 },
  'biryani': { name: 'Veg Biryani', quantity: 1, unit: 'plate', calories: 350, protein: 8, carbs: 52, fats: 12, fiber: 3, meal_type: 'lunch', preparation: 'dum-cooked', confidence: 0.87 },
  'paneer': { name: 'Paneer Butter Masala', quantity: 1, unit: 'bowl', calories: 320, protein: 14, carbs: 12, fats: 24, fiber: 1.5, meal_type: 'dinner', preparation: 'gravy', confidence: 0.89 },
  'chai': { name: 'Masala Chai', quantity: 1, unit: 'cup', calories: 95, protein: 3, carbs: 12, fats: 3.5, fiber: 0, meal_type: 'snack', preparation: 'brewed', confidence: 0.97 },
  'chole': { name: 'Chole (Chickpea Curry)', quantity: 1, unit: 'bowl', calories: 210, protein: 11, carbs: 30, fats: 6, fiber: 8, meal_type: 'lunch', preparation: 'gravy', confidence: 0.91 },
  'bhature': { name: 'Bhatura', quantity: 1, unit: 'piece', calories: 200, protein: 4, carbs: 32, fats: 7, fiber: 1, meal_type: 'lunch', preparation: 'deep-fried', confidence: 0.90 },
  'naan': { name: 'Butter Naan', quantity: 1, unit: 'piece', calories: 150, protein: 4, carbs: 24, fats: 4.5, fiber: 1, meal_type: 'dinner', preparation: 'tandoor', confidence: 0.94 },
  'lassi': { name: 'Sweet Lassi', quantity: 1, unit: 'glass', calories: 160, protein: 5, carbs: 28, fats: 3, fiber: 0, meal_type: 'snack', preparation: 'blended', confidence: 0.93 },
  'gulab jamun': { name: 'Gulab Jamun', quantity: 2, unit: 'pieces', calories: 175, protein: 2.5, carbs: 30, fats: 6, fiber: 0.2, meal_type: 'snack', preparation: 'deep-fried', confidence: 0.92 },
  'egg': { name: 'Boiled Egg', quantity: 1, unit: 'piece', calories: 78, protein: 6, carbs: 0.6, fats: 5, fiber: 0, meal_type: 'breakfast', preparation: 'boiled', confidence: 0.96 },
  'butter chicken': { name: 'Butter Chicken', quantity: 1, unit: 'bowl', calories: 310, protein: 24, carbs: 10, fats: 20, fiber: 1.5, meal_type: 'dinner', preparation: 'gravy', confidence: 0.90 },
  'salad': { name: 'Mixed Vegetable Salad', quantity: 1, unit: 'plate', calories: 65, protein: 2, carbs: 12, fats: 0.5, fiber: 4, meal_type: 'lunch', preparation: 'raw', confidence: 0.88 },
  'chutney': { name: 'Coconut Chutney', quantity: 1, unit: 'serving', calories: 50, protein: 1, carbs: 4, fats: 3.5, fiber: 1, meal_type: 'breakfast', preparation: 'ground', confidence: 0.85 },
  'biscuit': { name: 'Tea Biscuits', quantity: 3, unit: 'pieces', calories: 120, protein: 1.5, carbs: 18, fats: 5, fiber: 0.3, meal_type: 'snack', preparation: 'baked', confidence: 0.90 },
};

function mockAnalyze(input) {
  const lower = input.toLowerCase();
  const results = [];

  for (const [key, item] of Object.entries(MOCK_DATABASE)) {
    if (lower.includes(key)) {
      results.push({ ...item });
    }
  }

  // If nothing matched, try to extract common patterns
  if (results.length === 0) {
    // Check for number + food patterns
    const words = lower.split(/[\s,]+/);
    for (const word of words) {
      for (const [key, item] of Object.entries(MOCK_DATABASE)) {
        if (key.includes(word) || word.includes(key.split(' ')[0])) {
          results.push({ ...item });
          break;
        }
      }
    }
  }

  // Still nothing? Return a sensible default
  if (results.length === 0) {
    results.push(
      { ...MOCK_DATABASE['roti'], quantity: 2 },
      { ...MOCK_DATABASE['dal'] },
    );
  }

  return results;
}

// ─── Analyze food from text/voice ───────────────────────────
export async function analyzeFoodFromText(input) {
  if (!isKeyConfigured) {
    // Demo mode — use mock data
    await new Promise(r => setTimeout(r, 1200)); // simulate delay
    return mockAnalyze(input);
  }

  const model = genAI.getGenerativeModel({ model: 'gemini-1.5-flash' });
  const prompt = `${FOOD_PROMPT}\n\nUser said: "${input}"\n\nExtract all food items:`;
  const result = await model.generateContent(prompt);
  const text = result.response.text();
  return parseResponse(text);
}

// ─── Analyze food from image ────────────────────────────────
export async function analyzeFoodFromImage(base64Image, mimeType = 'image/jpeg') {
  if (!isKeyConfigured) {
    // Demo mode — return sample thali
    await new Promise(r => setTimeout(r, 1500));
    return [
      { ...MOCK_DATABASE['roti'], quantity: 2 },
      { ...MOCK_DATABASE['dal'] },
      { ...MOCK_DATABASE['rice'] },
      { name: 'Mixed Vegetable Sabzi', quantity: 1, unit: 'bowl', calories: 140, protein: 4, carbs: 18, fats: 5, fiber: 4.5, meal_type: 'lunch', preparation: 'sauteed', confidence: 0.85 },
    ];
  }

  const model = genAI.getGenerativeModel({ model: 'gemini-1.5-flash' });
  const prompt = `${FOOD_PROMPT}\n\nAnalyze this food image. Identify ALL items (including thali/mixed plates). Estimate portions visually:`;
  const result = await model.generateContent([
    prompt,
    { inlineData: { data: base64Image, mimeType } },
  ]);
  const text = result.response.text();
  return parseResponse(text);
}

// ─── Analyze food from description ──────────────────────────
export async function analyzeFoodFromDescription(description) {
  if (!isKeyConfigured) {
    await new Promise(r => setTimeout(r, 1200));
    return mockAnalyze(description);
  }

  const model = genAI.getGenerativeModel({ model: 'gemini-1.5-flash' });
  const prompt = `${FOOD_PROMPT}\n\nUser described: "${description}"\n\nIdentify food and return JSON:`;
  const result = await model.generateContent(prompt);
  const text = result.response.text();
  return parseResponse(text);
}

// ─── Health insights ────────────────────────────────────────
export async function getHealthInsights(meals) {
  if (!isKeyConfigured) {
    return 'Great start to your day! Try adding more protein-rich foods like dal or paneer to balance your macros. Including a serving of fruits or salad will boost your fiber intake. 🌿';
  }

  const model = genAI.getGenerativeModel({ model: 'gemini-1.5-flash' });
  const prompt = `You are a friendly Indian nutritionist. Analyze these meals:
${JSON.stringify(meals)}
Give exactly 2-3 short personalized tips. Consider Indian dietary patterns. Return plain text only.`;
  const result = await model.generateContent(prompt);
  return result.response.text();
}

// ─── Export key status ──────────────────────────────────────
export function isApiKeyConfigured() {
  return isKeyConfigured;
}
