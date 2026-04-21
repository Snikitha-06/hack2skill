import { getFoodEmoji } from '../utils/constants';

export default function FoodCard({ item, onDelete }) {
  const emoji = getFoodEmoji(item.name);
  const confidence = item.confidence || 0.85;

  return (
    <div className="bg-white rounded-card shadow-card p-4 mb-3 animate-scale-in">
      {/* Header */}
      <div className="flex items-center gap-3">
        <div className="w-12 h-12 rounded-xl bg-primary-50 flex items-center justify-center text-2xl shrink-0">
          {emoji}
        </div>
        <div className="flex-1 min-w-0">
          <h4 className="font-semibold text-text-primary truncate">{item.name}</h4>
          <p className="text-xs text-text-secondary">
            {item.quantity} {item.unit} • {item.meal_type?.toUpperCase()}
          </p>
        </div>
        <span className="bg-gradient-to-r from-orange-400 to-orange-600 text-white text-xs font-semibold px-3 py-1.5 rounded-chip shrink-0">
          {Math.round(item.calories)} kcal
        </span>
        {onDelete && (
          <button onClick={onDelete} className="ml-1 text-gray-300 hover:text-red-400 transition-colors">
            ✕
          </button>
        )}
      </div>

      {/* Macros */}
      <div className="grid grid-cols-4 gap-2 mt-3">
        <MacroChip label="Protein" value={`${item.protein?.toFixed(1)}g`} color="bg-blue-50 text-protein-blue" />
        <MacroChip label="Carbs" value={`${item.carbs?.toFixed(1)}g`} color="bg-amber-50 text-carbs-amber" />
        <MacroChip label="Fats" value={`${item.fats?.toFixed(1)}g`} color="bg-red-50 text-fats-red" />
        <MacroChip label="Fiber" value={`${(item.fiber || 0).toFixed(1)}g`} color="bg-green-50 text-fiber-green" />
      </div>

      {/* Confidence */}
      {confidence > 0 && (
        <div className="flex items-center gap-2 mt-3">
          <span className="text-amber-600 text-xs">✨ AI Confidence: {Math.round(confidence * 100)}%</span>
          <div className="flex-1 h-1 bg-gray-100 rounded-full overflow-hidden">
            <div
              className={`h-full rounded-full transition-all duration-500 ${
                confidence > 0.8 ? 'bg-primary-500' : confidence > 0.6 ? 'bg-orange-400' : 'bg-red-400'
              }`}
              style={{ width: `${confidence * 100}%` }}
            />
          </div>
        </div>
      )}
    </div>
  );
}

function MacroChip({ label, value, color }) {
  return (
    <div className={`${color} rounded-lg py-2 text-center`}>
      <div className="font-bold text-xs">{value}</div>
      <div className="text-[10px] opacity-70">{label}</div>
    </div>
  );
}
