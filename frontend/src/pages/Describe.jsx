import { useState } from 'react';
import { Sparkles, Save, CheckCircle } from 'lucide-react';
import PageHeader from '../components/PageHeader';
import FoodCard from '../components/FoodCard';
import NutritionSummary from '../components/NutritionSummary';
import { analyzeFoodFromDescription } from '../services/geminiService';

const EXAMPLES = [
  '🫓 2 rotis with dal',
  '🍚 Veg biryani plate',
  '🥞 Masala dosa with chutney',
  '🍗 Butter chicken with naan',
  '🥗 Paneer salad',
  '🍵 Chai and biscuits',
  '🫘 Chole bhature',
  '🥚 Egg curry with rice',
];

export default function Describe() {
  const [text, setText] = useState('');
  const [analyzing, setAnalyzing] = useState(false);
  const [items, setItems] = useState([]);
  const [saved, setSaved] = useState(false);
  const [error, setError] = useState('');

  const identify = async () => {
    if (!text.trim()) return;
    setAnalyzing(true);
    setItems([]);
    setSaved(false);
    setError('');
    try {
      const result = await analyzeFoodFromDescription(text.trim());
      setItems(result);
    } catch (err) {
      setError('Could not identify food. Please try again or rephrase your description.');
    }
    setAnalyzing(false);
  };

  const saveToDiary = () => {
    const existing = JSON.parse(localStorage.getItem('nutrisense_diary') || '[]');
    const timestamped = items.map(i => ({ ...i, timestamp: new Date().toISOString() }));
    localStorage.setItem('nutrisense_diary', JSON.stringify([...existing, ...timestamped]));
    setSaved(true);
  };

  return (
    <div className="min-h-screen bg-surface pb-10">
      <div className="max-w-lg mx-auto px-5 pt-6 animate-fade-in">
        <PageHeader title="Describe Mode" />

        {/* Info tip */}
        <div className="bg-primary-50/60 border border-primary-100 rounded-card p-4 flex items-start gap-3 mb-5">
          <div className="w-9 h-9 bg-primary-100 rounded-full flex items-center justify-center shrink-0 mt-0.5">
            <Sparkles size={16} className="text-primary-600" />
          </div>
          <p className="text-primary-800 text-sm leading-relaxed">
            Describe your food in any language. AI will identify it and estimate nutrition.
          </p>
        </div>

        {/* Text input */}
        <div className="bg-white rounded-card shadow-card overflow-hidden mb-4">
          <textarea
            value={text}
            onChange={(e) => setText(e.target.value)}
            rows={5}
            placeholder='e.g. "I had a plate of chole bhature with lassi and a gulab jamun"'
            className="w-full p-4 text-sm font-poppins text-text-primary placeholder:text-gray-300 resize-none focus:outline-none focus:ring-2 focus:ring-primary-500 rounded-card"
          />
        </div>

        {/* Identify button */}
        <button
          onClick={identify}
          disabled={analyzing || !text.trim()}
          className={`w-full py-3.5 rounded-btn font-semibold text-sm flex items-center justify-center gap-2 transition-all ${
            analyzing || !text.trim()
              ? 'bg-gray-200 text-gray-400 cursor-not-allowed'
              : 'gradient-primary text-white hover:opacity-90 shadow-elevated'
          }`}
        >
          {analyzing ? (
            <>
              <div className="w-5 h-5 border-2 border-white/30 border-t-white rounded-full animate-spin" />
              Identifying...
            </>
          ) : (
            <><Sparkles size={18} /> Identify Food</>
          )}
        </button>

        {/* Error message */}
        {error && (
          <div className="mt-3 bg-red-50 border border-red-200 rounded-btn p-3 text-red-700 text-sm animate-scale-in">
            ⚠️ {error}
          </div>
        )}

        {/* Example chips */}
        {items.length === 0 && !analyzing && (
          <div className="mt-6 animate-slide-up">
            <h3 className="font-semibold text-sm mb-3">Try these examples:</h3>
            <div className="flex flex-wrap gap-2">
              {EXAMPLES.map((ex) => (
                <button
                  key={ex}
                  onClick={() => setText(ex.slice(2).trim())}
                  className="bg-white border border-gray-100 shadow-sm rounded-chip px-3.5 py-2 text-sm text-text-primary hover:bg-primary-50 hover:border-primary-200 transition-colors"
                >
                  {ex}
                </button>
              ))}
            </div>
          </div>
        )}

        {/* Results */}
        {items.length > 0 && (
          <div className="mt-6 animate-slide-up">
            <NutritionSummary items={items} />
            <h3 className="font-semibold text-lg mt-5 mb-3">Identified Items</h3>
            {items.map((item, i) => <FoodCard key={i} item={item} />)}
            <button
              onClick={saveToDiary}
              disabled={saved}
              className={`w-full py-3.5 rounded-btn font-semibold text-sm flex items-center justify-center gap-2 mt-4 transition-all ${
                saved ? 'bg-gray-300 text-white cursor-not-allowed' : 'gradient-primary text-white hover:opacity-90 shadow-elevated'
              }`}
            >
              {saved ? <><CheckCircle size={18} /> Saved to Diary ✓</> : <><Save size={18} /> Save to Diary</>}
            </button>
          </div>
        )}
      </div>
    </div>
  );
}
