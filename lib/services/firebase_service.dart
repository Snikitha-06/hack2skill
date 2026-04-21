import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_item.dart';

/// Service for persisting food diary entries
/// Falls back to local SharedPreferences when Firebase is not configured
class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─── Save food items to Firestore ─────────────────────────
  Future<void> saveFoodItems(List<FoodItem> items) async {
    try {
      final batch = _firestore.batch();
      for (final item in items) {
        final ref = _firestore.collection('food_diary').doc(item.id);
        batch.set(ref, item.toJson());
      }
      await batch.commit();
    } catch (e) {
      // Fallback: save locally
      await _saveLocally(items);
    }
  }

  // ─── Get today's food items from Firestore ────────────────
  Future<List<FoodItem>> getTodaysFoodItems() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final snapshot = await _firestore
          .collection('food_diary')
          .where('timestamp',
              isGreaterThanOrEqualTo: startOfDay.toIso8601String())
          .where('timestamp', isLessThan: endOfDay.toIso8601String())
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => FoodItem.fromJson(doc.data()))
          .toList();
    } catch (e) {
      // Fallback: load locally
      return _loadLocally();
    }
  }

  // ─── Delete a food item ───────────────────────────────────
  Future<void> deleteFoodItem(String id) async {
    try {
      await _firestore.collection('food_diary').doc(id).delete();
    } catch (e) {
      // silently fail
    }
  }

  // ─── Local Fallback with SharedPreferences ────────────────
  Future<void> _saveLocally(List<FoodItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList('food_diary') ?? [];
    for (final item in items) {
      existing.add(_foodItemToString(item));
    }
    await prefs.setStringList('food_diary', existing);
  }

  Future<List<FoodItem>> _loadLocally() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList('food_diary') ?? [];
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    final items = <FoodItem>[];
    for (final entry in entries) {
      try {
        final item = _foodItemFromString(entry);
        if (item.timestamp.isAfter(startOfDay)) {
          items.add(item);
        }
      } catch (_) {}
    }
    return items;
  }

  String _foodItemToString(FoodItem item) {
    return '${item.name}|${item.calories}|${item.protein}|${item.carbs}|${item.fats}|${item.fiber}|${item.quantity}|${item.unit}|${item.mealType}|${item.timestamp.toIso8601String()}';
  }

  FoodItem _foodItemFromString(String str) {
    final parts = str.split('|');
    return FoodItem(
      name: parts[0],
      calories: double.parse(parts[1]),
      protein: double.parse(parts[2]),
      carbs: double.parse(parts[3]),
      fats: double.parse(parts[4]),
      fiber: double.parse(parts[5]),
      quantity: double.parse(parts[6]),
      unit: parts[7],
      mealType: parts[8],
      timestamp: DateTime.parse(parts[9]),
    );
  }
}
