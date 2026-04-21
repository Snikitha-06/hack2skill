import 'package:flutter/material.dart';
import 'dart:math';
import '../config/app_theme.dart';
import '../models/food_item.dart';
import '../services/gemini_service.dart';
import '../services/voice_service.dart';
import '../services/firebase_service.dart';
import '../widgets/food_card.dart';
import '../widgets/nutrition_summary_card.dart';

class VoiceLogScreen extends StatefulWidget {
  const VoiceLogScreen({super.key});
  @override
  State<VoiceLogScreen> createState() => _VoiceLogScreenState();
}

class _VoiceLogScreenState extends State<VoiceLogScreen> with TickerProviderStateMixin {
  final VoiceService _voice = VoiceService();
  final GeminiService _ai = GeminiService();
  final FirebaseService _fb = FirebaseService();

  VoiceLanguage _lang = VoiceLanguage.supported.first;
  String _transcript = '';
  bool _listening = false;
  bool _analyzing = false;
  bool _saved = false;
  List<FoodItem> _items = [];

  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _voice.initialize();
  }

  @override
  void dispose() { _pulseCtrl.dispose(); _voice.dispose(); super.dispose(); }

  Future<void> _toggleListen() async {
    if (_listening) {
      await _voice.stopListening();
      _pulseCtrl.stop();
      _pulseCtrl.reset();
      setState(() => _listening = false);
      if (_transcript.isNotEmpty) _analyze();
    } else {
      setState(() { _listening = true; _transcript = ''; _items = []; _saved = false; });
      _pulseCtrl.repeat(reverse: true);
      await _voice.startListening(
        localeId: _lang.code,
        onResult: (text, isFinal) {
          setState(() => _transcript = text);
          if (isFinal) {
            _pulseCtrl.stop(); _pulseCtrl.reset();
            setState(() => _listening = false);
            _analyze();
          }
        },
      );
    }
  }

  Future<void> _analyze() async {
    if (_transcript.isEmpty) return;
    setState(() => _analyzing = true);
    try {
      final items = await _ai.analyzeFoodFromText(_transcript);
      setState(() { _items = items; _analyzing = false; });
    } catch (e) {
      setState(() => _analyzing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analysis failed: $e'), backgroundColor: AppTheme.error));
      }
    }
  }

  Future<void> _save() async {
    await _fb.saveFoodItems(_items);
    setState(() => _saved = true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('✅ Saved to diary!'), backgroundColor: AppTheme.primary));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Voice Log'), backgroundColor: Colors.transparent, elevation: 0),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          // Language picker
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(color: Colors.white, borderRadius: AppTheme.buttonRadius,
              boxShadow: AppTheme.cardShadow),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<VoiceLanguage>(
                value: _lang, isExpanded: true,
                icon: const Icon(Icons.language_rounded, color: AppTheme.primary),
                items: VoiceLanguage.supported.map((l) => DropdownMenuItem(
                  value: l, child: Text('${l.nativeName}  (${l.name})', style: AppTheme.body))).toList(),
                onChanged: (v) => setState(() => _lang = v!),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Mic button
          Center(child: GestureDetector(
            onTap: _toggleListen,
            child: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, child) => Transform.scale(
                scale: _listening ? _pulseAnim.value : 1.0,
                child: Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _listening ? AppTheme.error : AppTheme.primary,
                    boxShadow: [BoxShadow(
                      color: (_listening ? AppTheme.error : AppTheme.primary).withOpacity(0.4),
                      blurRadius: 24, spreadRadius: _listening ? 8 : 0)],
                  ),
                  child: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded,
                    color: Colors.white, size: 36),
                ),
              ),
            ),
          )),
          const SizedBox(height: 8),
          Center(child: Text(_listening ? 'Listening... Tap to stop' : 'Tap to speak',
            style: AppTheme.bodySmall)),
          const SizedBox(height: 20),

          // Transcript
          if (_transcript.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: AppTheme.cardRadius,
                boxShadow: AppTheme.cardShadow),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.record_voice_over_rounded, color: AppTheme.primary, size: 18),
                  const SizedBox(width: 8),
                  Text('You said:', style: AppTheme.label.copyWith(color: AppTheme.primary)),
                ]),
                const SizedBox(height: 8),
                Text('"$_transcript"', style: AppTheme.body.copyWith(
                  fontStyle: FontStyle.italic, fontSize: 15, height: 1.5)),
              ]),
            ),

          // Example prompts
          if (_transcript.isEmpty && _items.isEmpty && !_listening) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.05),
                borderRadius: AppTheme.cardRadius,
                border: Border.all(color: AppTheme.primary.withOpacity(0.15)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('💡 Try saying:', style: AppTheme.heading3.copyWith(fontSize: 15)),
                const SizedBox(height: 10),
                _example('"I had 2 rotis and dal for lunch"'),
                _example('"Maine subah paratha aur chai liya"'),
                _example('"Breakfast me idli sambar khaya"'),
                _example('"I ate a bowl of rice with chicken curry"'),
              ]),
            ),
          ],

          // Loader
          if (_analyzing) ...[
            const SizedBox(height: 32),
            const Center(child: Column(children: [
              CircularProgressIndicator(color: AppTheme.primary),
              SizedBox(height: 12),
              Text('🧠 AI is analyzing your meal...'),
            ])),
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
            // Save button
            SizedBox(width: double.infinity, height: 52,
              child: ElevatedButton.icon(
                onPressed: _saved ? null : _save,
                icon: Icon(_saved ? Icons.check_circle : Icons.save_rounded),
                label: Text(_saved ? 'Saved to Diary ✓' : 'Save to Diary'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _saved ? Colors.grey : AppTheme.primary,
                  shape: RoundedRectangleBorder(borderRadius: AppTheme.buttonRadius)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _example(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(t, style: AppTheme.body.copyWith(color: AppTheme.textSecondary, fontSize: 13)),
  );
}
