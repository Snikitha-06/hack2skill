import 'dart:convert';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../config/api_keys.dart';
import '../models/food_item.dart';

class GeminiService {
  late final GenerativeModel _textModel;
  late final GenerativeModel _visionModel;

  GeminiService() {
    _textModel = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: ApiKeys.geminiApiKey,
      generationConfig: GenerationConfig(
        temperature: 0.3,
        maxOutputTokens: 2048,
      ),
    );
    _visionModel = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: ApiKeys.geminiApiKey,
      generationConfig: GenerationConfig(
        temperature: 0.3,
        maxOutputTokens: 2048,
      ),
    );
  }

  // ─── System Prompt for Food Extraction ────────────────────
  static const String _foodExtractionPrompt = '''
You are an expert Indian nutritionist AI. Your job is to extract food items from user input and return accurate nutritional data.

IMPORTANT RULES:
1. Use Indian Food Composition Table (IFCT) values for nutritional data
2. Default portions: roti/chapati=40g, rice bowl=150g, dal serving=200ml, sabzi=150g, paratha=60g
3. Support Hindi, Hinglish, English, Tamil, Telugu, Bengali, Marathi, Gujarati, Kannada, Malayalam
4. Always return a valid JSON array
5. Each item must have ALL fields below
6. Estimate meal_type from context or time of day
7. confidence should be between 0.0 and 1.0

Return ONLY a JSON array (no markdown, no explanation) with this structure:
[
  {
    "name": "Food name in English",
    "quantity": 1.0,
    "unit": "piece/bowl/cup/plate/ml/g",
    "calories": 120.0,
    "protein": 3.5,
    "carbs": 20.0,
    "fats": 2.5,
    "fiber": 1.2,
    "meal_type": "breakfast/lunch/dinner/snack",
    "preparation": "method if mentioned",
    "confidence": 0.90
  }
]
''';

  // ─── Analyze Food from Text / Voice ───────────────────────
  Future<List<FoodItem>> analyzeFoodFromText(String input) async {
    try {
      final prompt = '''$_foodExtractionPrompt

User said: "$input"

Extract all food items and return the JSON array:''';

      final content = [Content.text(prompt)];
      final response = await _textModel.generateContent(content);
      final text = response.text ?? '';
      return _parseFoodItems(text);
    } catch (e) {
      throw GeminiException('Failed to analyze food: $e');
    }
  }

  // ─── Analyze Food from Image ──────────────────────────────
  Future<List<FoodItem>> analyzeFoodFromImage(Uint8List imageBytes) async {
    try {
      final prompt = '''$_foodExtractionPrompt

Analyze this food image. Identify ALL food items visible (including items in a thali or mixed plate).
Estimate portions based on visual cues (plate size, relative portions).
Return the JSON array:''';

      final content = [
        Content.multi([
          TextPart(prompt),
          DataPart('image/jpeg', imageBytes),
        ])
      ];
      final response = await _visionModel.generateContent(content);
      final text = response.text ?? '';
      return _parseFoodItems(text);
    } catch (e) {
      throw GeminiException('Failed to analyze image: $e');
    }
  }

  // ─── Describe Mode ────────────────────────────────────────
  Future<List<FoodItem>> analyzeFoodFromDescription(String description) async {
    try {
      final prompt = '''$_foodExtractionPrompt

The user described their food as: "$description"

Identify what food this is, estimate portions, and return the JSON array:''';

      final content = [Content.text(prompt)];
      final response = await _textModel.generateContent(content);
      final text = response.text ?? '';
      return _parseFoodItems(text);
    } catch (e) {
      throw GeminiException('Failed to analyze description: $e');
    }
  }

  // ─── Health Insights ──────────────────────────────────────
  Future<String> getHealthInsights(List<FoodItem> todaysMeals) async {
    try {
      final mealsJson = todaysMeals.map((m) => m.toJson()).toList();
      final prompt = '''You are a friendly Indian nutritionist. Analyze these meals eaten today:

${jsonEncode(mealsJson)}

Give exactly 2-3 short, personalized tips in a friendly tone. Consider:
- Indian dietary patterns and common deficiencies
- Balance of macronutrients
- Suggestions for improvement

Return ONLY the tips as plain text (no JSON, no bullet points, just sentences separated by newlines).''';

      final content = [Content.text(prompt)];
      final response = await _textModel.generateContent(content);
      return response.text ?? 'Keep eating balanced meals! 🌿';
    } catch (e) {
      return 'Keep eating balanced meals! Try adding more vegetables and protein to your diet. 🌿';
    }
  }

  // ─── JSON Parser ──────────────────────────────────────────
  List<FoodItem> _parseFoodItems(String rawText) {
    try {
      // Strip markdown code fences if present
      String cleaned = rawText.trim();
      if (cleaned.startsWith('```json')) {
        cleaned = cleaned.substring(7);
      } else if (cleaned.startsWith('```')) {
        cleaned = cleaned.substring(3);
      }
      if (cleaned.endsWith('```')) {
        cleaned = cleaned.substring(0, cleaned.length - 3);
      }
      cleaned = cleaned.trim();

      // Find the JSON array in the response
      final startIdx = cleaned.indexOf('[');
      final endIdx = cleaned.lastIndexOf(']');
      if (startIdx == -1 || endIdx == -1 || endIdx <= startIdx) {
        throw const FormatException('No JSON array found in response');
      }

      final jsonStr = cleaned.substring(startIdx, endIdx + 1);
      final List<dynamic> parsed = jsonDecode(jsonStr);

      return parsed
          .map((item) => FoodItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw GeminiException('Failed to parse AI response: $e\nRaw: $rawText');
    }
  }
}

class GeminiException implements Exception {
  final String message;
  const GeminiException(this.message);

  @override
  String toString() => 'GeminiException: $message';
}
