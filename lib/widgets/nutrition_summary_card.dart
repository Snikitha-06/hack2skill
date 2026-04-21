import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/food_item.dart';

class NutritionSummaryCard extends StatelessWidget {
  final List<FoodItem> items;
  final double calorieGoal;

  const NutritionSummaryCard({
    super.key,
    required this.items,
    this.calorieGoal = 2000,
  });

  @override
  Widget build(BuildContext context) {
    final summary = NutritionSummary.fromItems(items);
    final progress = (summary.totalCalories / calorieGoal).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: AppTheme.cardRadius,
        boxShadow: AppTheme.elevatedShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '🔥 Today\'s Intake',
                  style: AppTheme.heading3.copyWith(color: Colors.white),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: AppTheme.chipRadius,
                  ),
                  child: Text(
                    '${items.length} items',
                    style: AppTheme.label.copyWith(color: Colors.white70),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Calorie progress
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  summary.totalCalories.toStringAsFixed(0),
                  style: AppTheme.heading1.copyWith(
                    color: Colors.white,
                    fontSize: 36,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '/ ${calorieGoal.toStringAsFixed(0)} kcal',
                    style: AppTheme.subtitle.copyWith(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white.withOpacity(0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${(progress * 100).toStringAsFixed(0)}% of daily goal',
              style: AppTheme.label.copyWith(color: Colors.white60),
            ),
            const SizedBox(height: 16),
            // Macro row
            Row(
              children: [
                _MacroStat(
                  icon: '🥩',
                  label: 'Protein',
                  value: '${summary.totalProtein.toStringAsFixed(1)}g',
                ),
                _MacroStat(
                  icon: '🌾',
                  label: 'Carbs',
                  value: '${summary.totalCarbs.toStringAsFixed(1)}g',
                ),
                _MacroStat(
                  icon: '🧈',
                  label: 'Fats',
                  value: '${summary.totalFats.toStringAsFixed(1)}g',
                ),
                _MacroStat(
                  icon: '🥦',
                  label: 'Fiber',
                  value: '${summary.totalFiber.toStringAsFixed(1)}g',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroStat extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _MacroStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.body.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          Text(
            label,
            style: AppTheme.label.copyWith(color: Colors.white60, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
