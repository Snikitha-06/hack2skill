import 'package:uuid/uuid.dart';

class FoodItem {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final double fiber;
  final String mealType;
  final String preparation;
  final double confidence;
  final DateTime timestamp;

  FoodItem({
    String? id,
    required this.name,
    this.quantity = 1.0,
    this.unit = 'serving',
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    this.fiber = 0.0,
    this.mealType = 'snack',
    this.preparation = '',
    this.confidence = 0.85,
    DateTime? timestamp,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'] as String?,
      name: (json['name'] ?? 'Unknown') as String,
      quantity: _toDouble(json['quantity'] ?? 1),
      unit: (json['unit'] ?? 'serving') as String,
      calories: _toDouble(json['calories'] ?? 0),
      protein: _toDouble(json['protein'] ?? 0),
      carbs: _toDouble(json['carbs'] ?? 0),
      fats: _toDouble(json['fats'] ?? 0),
      fiber: _toDouble(json['fiber'] ?? 0),
      mealType: (json['meal_type'] ?? 'snack') as String,
      preparation: (json['preparation'] ?? '') as String,
      confidence: _toDouble(json['confidence'] ?? 0.85),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fats': fats,
        'fiber': fiber,
        'meal_type': mealType,
        'preparation': preparation,
        'confidence': confidence,
        'timestamp': timestamp.toIso8601String(),
      };

  static double _toDouble(dynamic value) {
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Get an emoji icon based on the food name
  String get icon {
    final lower = name.toLowerCase();
    if (lower.contains('roti') || lower.contains('chapati') || lower.contains('naan')) return '🫓';
    if (lower.contains('rice') || lower.contains('chawal') || lower.contains('biryani')) return '🍚';
    if (lower.contains('dal') || lower.contains('lentil') || lower.contains('sambar')) return '🥘';
    if (lower.contains('chicken') || lower.contains('murgh')) return '🍗';
    if (lower.contains('egg') || lower.contains('anda')) return '🥚';
    if (lower.contains('paneer')) return '🧀';
    if (lower.contains('dosa') || lower.contains('idli') || lower.contains('vada')) return '🥞';
    if (lower.contains('curry') || lower.contains('sabzi') || lower.contains('vegetable')) return '🥬';
    if (lower.contains('milk') || lower.contains('lassi') || lower.contains('chai') || lower.contains('tea')) return '🍵';
    if (lower.contains('fruit') || lower.contains('apple') || lower.contains('banana')) return '🍎';
    if (lower.contains('salad') || lower.contains('raita')) return '🥗';
    if (lower.contains('fish') || lower.contains('machhi')) return '🐟';
    if (lower.contains('paratha')) return '🫓';
    if (lower.contains('samosa') || lower.contains('pakora')) return '🥟';
    if (lower.contains('sweet') || lower.contains('halwa') || lower.contains('gulab')) return '🍮';
    if (lower.contains('curd') || lower.contains('yogurt') || lower.contains('dahi')) return '🥛';
    return '🍽️';
  }
}

/// Aggregated nutrition summary
class NutritionSummary {
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFats;
  final double totalFiber;

  const NutritionSummary({
    this.totalCalories = 0,
    this.totalProtein = 0,
    this.totalCarbs = 0,
    this.totalFats = 0,
    this.totalFiber = 0,
  });

  factory NutritionSummary.fromItems(List<FoodItem> items) {
    return NutritionSummary(
      totalCalories: items.fold(0.0, (sum, i) => sum + i.calories),
      totalProtein: items.fold(0.0, (sum, i) => sum + i.protein),
      totalCarbs: items.fold(0.0, (sum, i) => sum + i.carbs),
      totalFats: items.fold(0.0, (sum, i) => sum + i.fats),
      totalFiber: items.fold(0.0, (sum, i) => sum + i.fiber),
    );
  }
}
