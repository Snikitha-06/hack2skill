import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Mic, Camera, PenLine, Sparkles, User, ChevronRight, Info } from 'lucide-react';
import NutritionSummary from '../components/NutritionSummary';
import { getFoodEmoji } from '../utils/constants';
import { isApiKeyConfigured } from '../services/geminiService';

export default function Home() {
  const navigate = useNavigate();
  const [todaysItems] = useState(() => {
    try {
      const saved = JSON.parse(localStorage.getItem('nutrisense_diary') || '[]');
      const today = new Date().toDateString();
      return saved.filter(i => new Date(i.timestamp).toDateString() === today);
    } catch { return []; }
  });

  const hour = new Date().getHours();
  const greeting = hour < 12 ? 'Good Morning' : hour < 17 ? 'Good Afternoon' : 'Good Evening';
  const demoMode = !isApiKeyConfigured();

  return (
    <div className="min-h-screen bg-surface pb-10 animate-fade-in">
      <div className="max-w-lg mx-auto px-5 pt-6">

        {/* ── Header ── */}
        <div className="flex items-center justify-between mb-6">
          <div>
            <p className="text-text-secondary text-sm font-medium">{greeting} 👋</p>
            <h1 className="text-2xl font-bold bg-gradient-to-r from-primary-500 to-primary-800 bg-clip-text text-transparent">
              NutriSense AI
            </h1>
          </div>
          <div className="w-12 h-12 gradient-primary rounded-2xl shadow-elevated flex items-center justify-center">
            <User size={24} className="text-white" />
          </div>
        </div>

        {/* ── Demo Mode Banner ── */}
        {demoMode && (
          <div className="bg-amber-50 border border-amber-200 rounded-card p-3 mb-4 flex items-start gap-3 animate-slide-up">
            <Info size={18} className="text-amber-500 mt-0.5 shrink-0" />
            <div>
              <p className="text-amber-800 text-xs font-semibold">Demo Mode Active</p>
              <p className="text-amber-700 text-xs">Using mock data. Add your Gemini API key in <code className="bg-amber-100 px-1 rounded text-[10px]">src/utils/constants.js</code> for real AI analysis.</p>
            </div>
          </div>
        )}

        {/* ── Nutrition Summary ── */}
        <NutritionSummary items={todaysItems} />

        {/* ── Action Cards ── */}
        <div className="mt-6">
          <h2 className="text-lg font-semibold text-text-primary mb-3">Log Your Meal</h2>
          <div className="grid grid-cols-2 gap-3">
            <ActionCard
              icon={<Mic size={24} />}
              title="Voice Log"
              subtitle="Speak your meal"
              gradient="gradient-primary"
              shadowColor="shadow-[0_6px_16px_rgba(76,175,80,0.35)]"
              onClick={() => navigate('/voice')}
            />
            <ActionCard
              icon={<Camera size={24} />}
              title="Snap & Know"
              subtitle="Take a photo"
              gradient="gradient-blue"
              shadowColor="shadow-[0_6px_16px_rgba(33,150,243,0.35)]"
              onClick={() => navigate('/camera')}
            />
          </div>
          <button
            onClick={() => navigate('/describe')}
            className="w-full mt-3 gradient-purple rounded-card shadow-[0_6px_16px_rgba(171,71,188,0.35)] p-4 flex items-center gap-4 text-left hover:scale-[0.98] active:scale-95 transition-transform"
          >
            <div className="w-12 h-12 bg-white/20 rounded-2xl flex items-center justify-center">
              <PenLine size={24} className="text-white" />
            </div>
            <div className="flex-1">
              <h3 className="text-white font-semibold">Describe Mode</h3>
              <p className="text-white/70 text-xs">Type what you ate and let AI identify it</p>
            </div>
            <ChevronRight size={18} className="text-white/70" />
          </button>
        </div>

        {/* ── Health Tip ── */}
        {todaysItems.length > 0 && (
          <div className="mt-6 bg-white rounded-card shadow-card p-4 border border-primary-100 animate-slide-up">
            <div className="flex items-center gap-2 mb-3">
              <div className="w-8 h-8 bg-primary-50 rounded-lg flex items-center justify-center">
                <Sparkles size={16} className="text-primary-500" />
              </div>
              <h3 className="font-semibold text-sm">AI Health Insight</h3>
            </div>
            <p className="text-text-secondary text-sm leading-relaxed">
              Keep eating balanced meals! Try adding more vegetables and protein to your diet. 🌿
            </p>
          </div>
        )}

        {/* ── Recent Meals ── */}
        {todaysItems.length > 0 && (
          <div className="mt-6 animate-slide-up">
            <div className="flex items-center justify-between mb-3">
              <h2 className="text-lg font-semibold">Recent Meals</h2>
              <span className="text-text-secondary text-xs">{todaysItems.length} items today</span>
            </div>
            {todaysItems.slice(0, 3).map((item, i) => (
              <div key={i} className="bg-white rounded-xl shadow-card p-3 mb-2 flex items-center gap-3">
                <span className="text-2xl">{getFoodEmoji(item.name)}</span>
                <div className="flex-1 min-w-0">
                  <p className="font-semibold text-sm truncate">{item.name}</p>
                  <p className="text-text-secondary text-xs">{item.quantity} {item.unit} • {item.protein?.toFixed(0)}g protein</p>
                </div>
                <div className="text-right shrink-0">
                  <span className="text-calorie-orange font-semibold text-lg">{Math.round(item.calories)}</span>
                  <span className="text-text-secondary text-xs ml-0.5">kcal</span>
                </div>
              </div>
            ))}
          </div>
        )}

      </div>
    </div>
  );
}

function ActionCard({ icon, title, subtitle, gradient, shadowColor, onClick }) {
  return (
    <button
      onClick={onClick}
      className={`${gradient} ${shadowColor} rounded-card p-4 h-36 flex flex-col justify-between text-left w-full hover:scale-[0.97] active:scale-95 transition-transform`}
    >
      <div className="w-10 h-10 bg-white/20 rounded-xl flex items-center justify-center text-white">
        {icon}
      </div>
      <div>
        <h3 className="text-white font-semibold">{title}</h3>
        <p className="text-white/70 text-[11px]">{subtitle}</p>
      </div>
    </button>
  );
}
