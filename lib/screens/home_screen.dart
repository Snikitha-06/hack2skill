import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_theme.dart';
import '../models/food_item.dart';
import '../services/firebase_service.dart';
import '../services/gemini_service.dart';
import '../widgets/nutrition_summary_card.dart';
import 'voice_log_screen.dart';
import 'camera_screen.dart';
import 'describe_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final FirebaseService _fb = FirebaseService();
  final GeminiService _ai = GeminiService();
  List<FoodItem> _items = [];
  String _tip = '';
  bool _loadingTip = false;
  late AnimationController _fadeCtrl;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..forward();
    _load();
  }

  @override
  void dispose() { _fadeCtrl.dispose(); super.dispose(); }

  Future<void> _load() async {
    try {
      final i = await _fb.getTodaysFoodItems();
      setState(() => _items = i);
      if (i.isNotEmpty) _fetchTip();
    } catch (_) {}
  }

  Future<void> _fetchTip() async {
    setState(() => _loadingTip = true);
    try {
      final t = await _ai.getHealthInsights(_items);
      setState(() { _tip = t; _loadingTip = false; });
    } catch (_) { setState(() => _loadingTip = false); }
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _nav(Widget s) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => s));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut),
          child: RefreshIndicator(
            color: AppTheme.primary,
            onRefresh: _load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              children: [
                _header(),
                const SizedBox(height: 24),
                NutritionSummaryCard(items: _items),
                const SizedBox(height: 24),
                _actions(),
                if (_tip.isNotEmpty || _loadingTip) ...[const SizedBox(height: 24), _tipCard()],
                if (_items.isNotEmpty) ...[const SizedBox(height: 24), _recentMeals()],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() => Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${_greeting()} 👋', style: AppTheme.subtitle.copyWith(fontSize: 14)),
      const SizedBox(height: 4),
      Text('NutriSense AI', style: AppTheme.heading1.copyWith(fontSize: 26,
        foreground: Paint()..shader = AppTheme.primaryGradient.createShader(const Rect.fromLTWH(0,0,200,40)))),
    ])),
    Container(width: 48, height: 48, decoration: BoxDecoration(
      gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(14),
      boxShadow: [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0,4))],
    ), child: const Icon(Icons.person, color: Colors.white, size: 26)),
  ]);

  Widget _actions() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Log Your Meal', style: AppTheme.heading3),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: _ACard(icon: Icons.mic_rounded, title: 'Voice Log', sub: 'Speak your meal',
        grad: AppTheme.primaryGradient, onTap: () => _nav(const VoiceLogScreen()))),
      const SizedBox(width: 12),
      Expanded(child: _ACard(icon: Icons.camera_alt_rounded, title: 'Snap & Know', sub: 'Take a photo',
        grad: AppTheme.blueGradient, onTap: () => _nav(const CameraScreen()))),
    ]),
    const SizedBox(height: 12),
    _AWide(icon: Icons.edit_note_rounded, title: 'Describe Mode',
      sub: 'Type what you ate and let AI identify it',
      grad: AppTheme.purpleGradient, onTap: () => _nav(const DescribeScreen())),
  ]);

  Widget _tipCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: AppTheme.cardRadius,
      boxShadow: AppTheme.cardShadow, border: Border.all(color: AppTheme.primary.withOpacity(0.15))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.tips_and_updates_rounded, color: AppTheme.primary, size: 20)),
        const SizedBox(width: 10),
        Text('AI Health Insight', style: AppTheme.heading3.copyWith(fontSize: 15)),
      ]),
      const SizedBox(height: 12),
      if (_loadingTip) const Center(child: Padding(padding: EdgeInsets.all(8),
        child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary))))
      else Text(_tip, style: AppTheme.body.copyWith(height: 1.5)),
    ]),
  );

  Widget _recentMeals() {
    final r = _items.take(3).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Recent Meals', style: AppTheme.heading3),
        Text('${_items.length} items today', style: AppTheme.bodySmall),
      ]),
      const SizedBox(height: 12),
      ...r.map((i) => _MealTile(item: i)),
    ]);
  }
}

class _ACard extends StatelessWidget {
  final IconData icon; final String title, sub; final LinearGradient grad; final VoidCallback onTap;
  const _ACard({required this.icon, required this.title, required this.sub, required this.grad, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap, child: Container(
    height: 140, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(gradient: grad, borderRadius: AppTheme.cardRadius,
      boxShadow: [BoxShadow(color: grad.colors.first.withOpacity(0.35), blurRadius: 16, offset: const Offset(0,6))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: Colors.white, size: 24)),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        Text(sub, style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70)),
      ]),
    ]),
  ));
}

class _AWide extends StatelessWidget {
  final IconData icon; final String title, sub; final LinearGradient grad; final VoidCallback onTap;
  const _AWide({required this.icon, required this.title, required this.sub, required this.grad, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap, child: Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(gradient: grad, borderRadius: AppTheme.cardRadius,
      boxShadow: [BoxShadow(color: grad.colors.first.withOpacity(0.35), blurRadius: 16, offset: const Offset(0,6))]),
    child: Row(children: [
      Container(width: 48, height: 48, decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(14)),
        child: Icon(icon, color: Colors.white, size: 26)),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        Text(sub, style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70)),
      ])),
      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 18),
    ]),
  ));
}

class _MealTile extends StatelessWidget {
  final FoodItem item;
  const _MealTile({required this.item});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0,2))]),
    child: Row(children: [
      Text(item.icon, style: const TextStyle(fontSize: 28)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item.name, style: AppTheme.body.copyWith(fontWeight: FontWeight.w600)),
        Text('${item.quantity} ${item.unit} • ${item.protein.toStringAsFixed(0)}g protein', style: AppTheme.bodySmall),
      ])),
      Text('${item.calories.toStringAsFixed(0)}', style: AppTheme.heading3.copyWith(color: AppTheme.calorieOrange, fontSize: 18)),
      Text(' kcal', style: AppTheme.label),
    ]),
  );
}
