import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/food_item.dart';
import '../services/gemini_service.dart';
import '../services/firebase_service.dart';
import '../widgets/food_card.dart';
import '../widgets/nutrition_summary_card.dart';

class DescribeScreen extends StatefulWidget {
  const DescribeScreen({super.key});
  @override
  State<DescribeScreen> createState() => _DescribeScreenState();
}

class _DescribeScreenState extends State<DescribeScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final GeminiService _ai = GeminiService();
  final FirebaseService _fb = FirebaseService();

  bool _analyzing = false;
  bool _saved = false;
  List<FoodItem> _items = [];

  Future<void> _identify() async {
    if (_ctrl.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() { _analyzing = true; _items = []; _saved = false; });
    try {
      final items = await _ai.analyzeFoodFromDescription(_ctrl.text.trim());
      setState(() { _items = items; _analyzing = false; });
    } catch (e) {
      setState(() => _analyzing = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: AppTheme.error));
    }
  }

  Future<void> _save() async {
    await _fb.saveFoodItems(_items);
    setState(() => _saved = true);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Saved to diary!'), backgroundColor: AppTheme.primary));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Describe Mode'), backgroundColor: Colors.transparent, elevation: 0),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          // Info tip
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.08),
              borderRadius: AppTheme.cardRadius,
              border: Border.all(color: AppTheme.primary.withOpacity(0.2))),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.15), shape: BoxShape.circle),
                child: const Icon(Icons.lightbulb_outline_rounded, color: AppTheme.primary, size: 20)),
              const SizedBox(width: 12),
              Expanded(child: Text(
                'Describe your food in any language. AI will identify it and estimate nutrition.',
                style: AppTheme.body.copyWith(fontSize: 13, color: AppTheme.primaryDark))),
            ]),
          ),
          const SizedBox(height: 20),

          // Text input
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: AppTheme.cardRadius,
              boxShadow: AppTheme.cardShadow),
            child: TextField(
              controller: _ctrl,
              maxLines: 5,
              style: AppTheme.body.copyWith(fontSize: 15, height: 1.5),
              decoration: InputDecoration(
                hintText: 'e.g. "I had a plate of chole bhature with lassi and a gulab jamun"',
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: AppTheme.cardRadius, borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderRadius: AppTheme.cardRadius,
                  borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
                contentPadding: const EdgeInsets.all(16)),
            ),
          ),
          const SizedBox(height: 16),

          // Identify button
          SizedBox(width: double.infinity, height: 52, child: ElevatedButton.icon(
            onPressed: _analyzing ? null : _identify,
            icon: _analyzing
              ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Icon(Icons.auto_awesome_rounded),
            label: Text(_analyzing ? 'Identifying...' : 'Identify Food'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: AppTheme.buttonRadius)),
          )),

          // Examples
          if (_items.isEmpty && !_analyzing) ...[
            const SizedBox(height: 24),
            Text('Try these examples:', style: AppTheme.heading3.copyWith(fontSize: 15)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _chip('🫓 2 rotis with dal'),
              _chip('🍚 Veg biryani plate'),
              _chip('🥞 Masala dosa with chutney'),
              _chip('🍗 Butter chicken with naan'),
              _chip('🥗 Paneer salad'),
              _chip('🍵 Chai and biscuits'),
            ]),
          ],

          // Results
          if (_items.isNotEmpty) ...[
            const SizedBox(height: 24),
            NutritionSummaryCard(items: _items),
            const SizedBox(height: 16),
            Text('Identified Items', style: AppTheme.heading3),
            const SizedBox(height: 12),
            ..._items.map((i) => FoodCard(item: i)),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, height: 52, child: ElevatedButton.icon(
              onPressed: _saved ? null : _save,
              icon: Icon(_saved ? Icons.check_circle : Icons.save_rounded),
              label: Text(_saved ? 'Saved to Diary ✓' : 'Save to Diary'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _saved ? Colors.grey : AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: AppTheme.buttonRadius)),
            )),
          ],
        ],
      ),
    );
  }

  Widget _chip(String t) => GestureDetector(
    onTap: () => _ctrl.text = t.substring(2).trim(),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: AppTheme.chipRadius,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4)],
        border: Border.all(color: Colors.grey.withOpacity(0.15))),
      child: Text(t, style: AppTheme.body.copyWith(fontSize: 13)),
    ),
  );
}
