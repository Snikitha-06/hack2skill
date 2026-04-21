export default function NutritionSummary({ items, calorieGoal = 2000 }) {
  const totals = items.reduce(
    (acc, item) => ({
      calories: acc.calories + (item.calories || 0),
      protein: acc.protein + (item.protein || 0),
      carbs: acc.carbs + (item.carbs || 0),
      fats: acc.fats + (item.fats || 0),
      fiber: acc.fiber + (item.fiber || 0),
    }),
    { calories: 0, protein: 0, carbs: 0, fats: 0, fiber: 0 }
  );

  const progress = Math.min(totals.calories / calorieGoal, 1);

  return (
    <div className="gradient-primary rounded-card shadow-elevated p-5 text-white animate-fade-in">
      {/* Header */}
      <div className="flex items-center justify-between mb-4">
        <h3 className="font-semibold text-lg">🔥 Today's Intake</h3>
        <span className="bg-white/20 text-white/70 text-xs px-3 py-1 rounded-chip">
          {items.length} items
        </span>
      </div>

      {/* Calories */}
      <div className="flex items-end gap-1 mb-3">
        <span className="text-4xl font-bold leading-none">{Math.round(totals.calories)}</span>
        <span className="text-white/70 text-sm pb-1">/ {calorieGoal} kcal</span>
      </div>

      {/* Progress bar */}
      <div className="h-2 bg-white/20 rounded-full overflow-hidden mb-1">
        <div
          className="h-full bg-white rounded-full transition-all duration-700 ease-out"
          style={{ width: `${progress * 100}%` }}
        />
      </div>
      <p className="text-white/60 text-xs">{Math.round(progress * 100)}% of daily goal</p>

      {/* Macro row */}
      <div className="grid grid-cols-4 gap-3 mt-4">
        <MacroStat icon="🥩" label="Protein" value={`${totals.protein.toFixed(1)}g`} />
        <MacroStat icon="🌾" label="Carbs" value={`${totals.carbs.toFixed(1)}g`} />
        <MacroStat icon="🧈" label="Fats" value={`${totals.fats.toFixed(1)}g`} />
        <MacroStat icon="🥦" label="Fiber" value={`${totals.fiber.toFixed(1)}g`} />
      </div>
    </div>
  );
}

function MacroStat({ icon, label, value }) {
  return (
    <div className="text-center">
      <div className="text-lg">{icon}</div>
      <div className="font-bold text-sm mt-1">{value}</div>
      <div className="text-[10px] text-white/60">{label}</div>
    </div>
  );
}
