import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/food_item.dart';

class FoodCard extends StatelessWidget {
  final FoodItem item;
  final VoidCallback? onDelete;

  const FoodCard({super.key, required this.item, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppTheme.cardRadius,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header Row ──
            Row(
              children: [
                // Food emoji
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(item.icon, style: const TextStyle(fontSize: 24)),
                  ),
                ),
                const SizedBox(width: 12),
                // Name + meta
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: AppTheme.heading3.copyWith(fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.quantity} ${item.unit} • ${item.mealType.toUpperCase()}',
                        style: AppTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                // Calories badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: AppTheme.warmGradient,
                    borderRadius: AppTheme.chipRadius,
                  ),
                  child: Text(
                    '${item.calories.toStringAsFixed(0)} kcal',
                    style: AppTheme.label.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (onDelete != null) ...[
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: onDelete,
                    child: Icon(Icons.close, size: 18, color: Colors.grey[400]),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            // ── Macro bars ──
            Row(
              children: [
                _MacroChip(
                  label: 'Protein',
                  value: '${item.protein.toStringAsFixed(1)}g',
                  color: AppTheme.proteinBlue,
                ),
                const SizedBox(width: 8),
                _MacroChip(
                  label: 'Carbs',
                  value: '${item.carbs.toStringAsFixed(1)}g',
                  color: AppTheme.carbsAmber,
                ),
                const SizedBox(width: 8),
                _MacroChip(
                  label: 'Fats',
                  value: '${item.fats.toStringAsFixed(1)}g',
                  color: AppTheme.fatsRed,
                ),
                const SizedBox(width: 8),
                _MacroChip(
                  label: 'Fiber',
                  value: '${item.fiber.toStringAsFixed(1)}g',
                  color: AppTheme.fiberGreen,
                ),
              ],
            ),
            // ── Confidence bar ──
            if (item.confidence > 0) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.auto_awesome, size: 14, color: Colors.amber[700]),
                  const SizedBox(width: 4),
                  Text(
                    'AI Confidence: ${(item.confidence * 100).toStringAsFixed(0)}%',
                    style: AppTheme.label.copyWith(color: Colors.amber[700]),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: item.confidence,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          item.confidence > 0.8
                              ? AppTheme.primary
                              : item.confidence > 0.6
                                  ? Colors.orange
                                  : AppTheme.error,
                        ),
                        minHeight: 4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MacroChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTheme.body.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTheme.label.copyWith(fontSize: 10, color: color.withOpacity(0.8)),
            ),
          ],
        ),
      ),
    );
  }
}
