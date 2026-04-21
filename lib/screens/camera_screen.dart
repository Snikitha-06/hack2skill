import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../config/app_theme.dart';
import '../models/food_item.dart';
import '../services/gemini_service.dart';
import '../services/firebase_service.dart';
import '../widgets/food_card.dart';
import '../widgets/nutrition_summary_card.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});
  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  final GeminiService _ai = GeminiService();
  final FirebaseService _fb = FirebaseService();

  File? _image;
  bool _analyzing = false;
  bool _saved = false;
  List<FoodItem> _items = [];

  Future<void> _pick(ImageSource src) async {
    final xf = await _picker.pickImage(source: src, maxWidth: 1024, imageQuality: 85);
    if (xf == null) return;
    setState(() { _image = File(xf.path); _items = []; _saved = false; });
    _analyze();
  }

  Future<void> _analyze() async {
    if (_image == null) return;
    setState(() => _analyzing = true);
    try {
      final bytes = await _image!.readAsBytes();
      final items = await _ai.analyzeFoodFromImage(bytes);
      setState(() { _items = items; _analyzing = false; });
    } catch (e) {
      setState(() => _analyzing = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Analysis failed: $e'), backgroundColor: AppTheme.error));
    }
  }

  Future<void> _save() async {
    await _fb.saveFoodItems(_items);
    setState(() => _saved = true);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Saved to diary!'), backgroundColor: AppTheme.primary));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Snap & Know'), backgroundColor: Colors.transparent, elevation: 0),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          // Image preview
          Container(
            height: 250, width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: AppTheme.cardRadius,
              boxShadow: AppTheme.cardShadow,
              image: _image != null ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover) : null,
            ),
            child: _image == null
              ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.restaurant_menu_rounded, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 12),
                  Text('Take or select a food photo', style: AppTheme.bodySmall),
                ])
              : null,
          ),
          const SizedBox(height: 16),

          // Camera + Gallery buttons
          Row(children: [
            Expanded(child: SizedBox(height: 50, child: ElevatedButton.icon(
              onPressed: () => _pick(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_rounded),
              label: const Text('Camera'),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: AppTheme.buttonRadius)),
            ))),
            const SizedBox(width: 12),
            Expanded(child: SizedBox(height: 50, child: ElevatedButton.icon(
              onPressed: () => _pick(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_rounded),
              label: const Text('Gallery'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white, foregroundColor: AppTheme.primary,
                side: const BorderSide(color: AppTheme.primary, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: AppTheme.buttonRadius)),
            ))),
          ]),

          // Loader
          if (_analyzing) ...[
            const SizedBox(height: 32),
            Center(child: Column(children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle,
                  boxShadow: AppTheme.cardShadow),
                child: const CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 3)),
              const SizedBox(height: 16),
              Text('🧠 Analyzing your food...', style: AppTheme.body),
              Text('Detecting items and estimating nutrition', style: AppTheme.bodySmall),
            ])),
          ],

          // Tips when empty
          if (_image == null && _items.isEmpty) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.05),
                borderRadius: AppTheme.cardRadius,
                border: Border.all(color: Colors.blue.withOpacity(0.15))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('📸 Tips for best results:', style: AppTheme.heading3.copyWith(fontSize: 15)),
                const SizedBox(height: 10),
                _tip('Good lighting helps AI detect food better'),
                _tip('Include the full plate in the frame'),
                _tip('Works great with thalis and mixed plates'),
                _tip('AI estimates portions from visual size'),
              ]),
            ),
          ],

          // Results
          if (_items.isNotEmpty) ...[
            const SizedBox(height: 24),
            NutritionSummaryCard(items: _items),
            const SizedBox(height: 16),
            Text('Detected Items', style: AppTheme.heading3),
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

  Widget _tip(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('• ', style: AppTheme.body.copyWith(color: Colors.blue)),
      Expanded(child: Text(t, style: AppTheme.body.copyWith(color: AppTheme.textSecondary, fontSize: 13))),
    ]),
  );
}
