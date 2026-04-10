import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'package:expiro_project/theme/app_colors.dart';
import 'homeScreen.dart';

class StatsScreen extends StatefulWidget {
  final List<Item> items;
  const StatsScreen({super.key, required this.items});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> with TickerProviderStateMixin {
  late AnimationController _headerCtrl, _gridCtrl, _pieCtrl, _barsCtrl;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  late List<Animation<double>> _cardFades, _cardScales;
  late List<Animation<Offset>> _cardSlides;
  late Animation<double> _pieSweep, _pieFade, _barsProgress, _barsFade;

  @override
  void initState() {
    super.initState();
    _setup();
    _play();
  }

  void _setup() {
    _headerCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _headerFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut));
    _headerSlide = Tween<Offset>(begin: const Offset(0, -0.3), end: Offset.zero).animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOutCubic));

    _gridCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _cardFades = []; _cardScales = []; _cardSlides = [];
    for (int i = 0; i < 5; i++) {
      final s = i * 0.15, e = (s + 0.50).clamp(0.0, 1.0);
      _cardFades.add(Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _gridCtrl, curve: Interval(s, e, curve: Curves.easeOut))));
      _cardScales.add(Tween<double>(begin: 0.85, end: 1.0).animate(CurvedAnimation(parent: _gridCtrl, curve: Interval(s, e, curve: Curves.easeOutBack))));
      _cardSlides.add(Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(CurvedAnimation(parent: _gridCtrl, curve: Interval(s, e, curve: Curves.easeOutCubic))));
    }

    _pieCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _pieSweep = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _pieCtrl, curve: Curves.easeInOut));
    _pieFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _pieCtrl, curve: const Interval(0.0, 0.4, curve: Curves.easeOut)));

    _barsCtrl    = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _barsProgress = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _barsCtrl, curve: Curves.easeOutCubic));
    _barsFade    = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _barsCtrl, curve: const Interval(0.0, 0.4, curve: Curves.easeOut)));
  }

  Future<void> _play() async {
    await _headerCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 60));
    _gridCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 350));
    _pieCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _barsCtrl.forward();
  }

  @override
  void dispose() {
    _headerCtrl.dispose(); _gridCtrl.dispose(); _pieCtrl.dispose(); _barsCtrl.dispose();
    super.dispose();
  }

  int get _total   => widget.items.length;
  int get _expired => widget.items.where((e) => e.status == ItemStatus.expired).length;
  int get _soon    => widget.items.where((e) => e.status == ItemStatus.soon).length;
  int get _fresh   => widget.items.where((e) => e.status == ItemStatus.fresh).length;
  int get _cats    => ProductType.values.where((t) => widget.items.any((i) => i.type == t)).length;

  List<Map<String, dynamic>> get _catData => ProductType.values
      .where((t) => widget.items.any((i) => i.type == t))
      .map((t) {
    final catItems = widget.items.where((i) => i.type == t).toList();
    final e = catItems.where((i) => i.status == ItemStatus.expired).length;
    final s = catItems.where((i) => i.status == ItemStatus.soon).length;
    final List<Color> colors;
    if (e >= s && e > 0)   colors = [AppColors.red, AppColors.orange];
    else if (s > 0)        colors = [AppColors.orange, const Color(0xFFFFB300)];
    else                   colors = [AppColors.purple, AppColors.teal];
    return {'label': t.label, 'value': catItems.length, 'colors': colors};
  }).toList();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            FadeTransition(
              opacity: _headerFade,
              child: SlideTransition(
                position: _headerSlide,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Statistics', style: TextStyle(color: c.textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Track your inventory insights', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Grid
            _buildGrid(c),
            const SizedBox(height: 20),

            // Pie
            _buildPie(c),
            const SizedBox(height: 20),

            // Bars
            _buildBars(c),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(AppColors c) {
    final items = [
      {'icon': Icons.inventory_2_outlined,   'value': _total,   'label': 'Total Items',  'gradient': [AppColors.purple, const Color(0xFF9B94FF)]},
      {'icon': Icons.trending_up_rounded,    'value': _cats,    'label': 'Categories',   'gradient': [AppColors.teal ,   const Color(
          0xFF2CB1B1)]},
      {'icon': Icons.hourglass_bottom_rounded,'value': _soon,   'label': 'Expire Soon',  'gradient': [AppColors.orange, const Color(0xFFFF9A80)]},
      {'icon': Icons.timer_off_outlined,     'value': _expired, 'label': 'Expired',      'gradient': [AppColors.red,    const Color(0xFFEF6A68)]},
      {'icon': Icons.check_circle_outline,   'value': _fresh,   'label': 'Fresh Items',  'gradient': [AppColors.green,  const Color(0xFF6CC16F)]},
    ];

    return Column(
      children: [
        Row(children: [_card(c, items[0], 0), const SizedBox(width: 12), _card(c, items[1], 1)]),
        const SizedBox(height: 12),
        Row(children: [_card(c, items[2], 2), const SizedBox(width: 12), _card(c, items[3], 3)]),
        const SizedBox(height: 12),
        _card(c, items[4], 4, full: true),
      ],
    );
  }

  Widget _card(AppColors c, Map<String, dynamic> item, int i, {bool full = false}) {
    final grads = item['gradient'] as List<Color>;
    return Expanded(
      flex: full ? 0 : 1,
      child: SizedBox(
        width: full ? double.infinity : null,
        child: FadeTransition(
          opacity: _cardFades[i],
          child: SlideTransition(
            position: _cardSlides[i],
            child: ScaleTransition(
              scale: _cardScales[i],
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: grads),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: grads[0].withOpacity(0.30), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: Row(
                  mainAxisAlignment: full ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(item['icon'] as IconData, color: Colors.white.withOpacity(0.9), size: 22),
                        const SizedBox(height: 12),
                        AnimatedBuilder(
                          animation: _gridCtrl,
                          builder: (_, __) => Text(
                            '${(_cardFades[i].value * (item['value'] as int)).round()}',
                            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text('${item['label']}', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 10)),
                      ],
                    ),
                    if (full)
                      Icon(Icons.check_circle_outline, color: Colors.white.withOpacity(0.25), size: 48),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPie(AppColors c) {
    final total      = _expired + _soon + _fresh;
    final expiredPct = total == 0 ? 0.0 : _expired / total;
    final soonPct    = total == 0 ? 0.0 : _soon    / total;
    final freshPct   = total == 0 ? 0.0 : _fresh   / total;

    return FadeTransition(
      opacity: _pieFade,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: c.card, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border),
          boxShadow: [BoxShadow(color: c.shadow, blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status Distribution', style: TextStyle(color: c.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 24),
            Row(
              children: [
                SizedBox(
                  width: 130, height: 130,
                  child: AnimatedBuilder(
                    animation: _pieSweep,
                    builder: (_, __) => CustomPaint(
                      painter: _PiePainter(
                        expiredPct: expiredPct, soonPct: soonPct, freshPct: freshPct,
                        progress: _pieSweep.value, holeColor: c.card,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (expiredPct > 0) ...[_legend(c, AppColors.red,    'Expired',      expiredPct), const SizedBox(height: 10)],
                    if (soonPct > 0)    ...[_legend(c, AppColors.orange,  'Expire Soon',  soonPct),   const SizedBox(height: 10)],
                    if (freshPct > 0)    _legend(c, AppColors.green,   'Fresh',        freshPct),
                    if (total == 0) Text('No data', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legend(AppColors c, Color color, String label, double pct) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text('$label  ${(pct * 100).toStringAsFixed(0)}%', style: TextStyle(color: c.textSecondary, fontSize: 13)),
      ],
    );
  }

  Widget _buildBars(AppColors c) {
    final data = _catData;
    if (data.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
        child: Center(child: Text('No data yet', style: TextStyle(color: c.textSecondary, fontSize: 13))),
      );
    }

    final maxVal = data.map((e) => e['value'] as int).reduce((a, b) => a > b ? a : b);

    return FadeTransition(
      opacity: _barsFade,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: c.card, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border),
          boxShadow: [BoxShadow(color: c.shadow, blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Items by Category', style: TextStyle(color: c.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(4, (i) => Text('${((maxVal / 3) * (3 - i)).round()}',
                        style: TextStyle(color: c.textHint, fontSize: 10))),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _barsProgress,
                      builder: (_, __) => Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: data.map((item) {
                          final pct    = maxVal == 0 ? 0.0 : (item['value'] as int) / maxVal;
                          final animH  = 120 * pct * _barsProgress.value;
                          final colors = item['colors'] as List<Color>;
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (_barsProgress.value > 0.6)
                                Opacity(
                                  opacity: ((_barsProgress.value - 0.6) / 0.4).clamp(0.0, 1.0),
                                  child: Text('${item['value']}', style: TextStyle(color: c.textSecondary, fontSize: 10)),
                                )
                              else const SizedBox(height: 14),
                              const SizedBox(height: 4),
                              Container(
                                width: 36, height: animH,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: colors),
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                  boxShadow: [BoxShadow(color: colors[0].withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(item['label'], style: TextStyle(color: c.textSecondary, fontSize: 9)),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PiePainter extends CustomPainter {
  final double expiredPct, soonPct, freshPct, progress;
  final Color holeColor;

  _PiePainter({required this.expiredPct, required this.soonPct, required this.freshPct, required this.progress, required this.holeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect   = Rect.fromCircle(center: center, radius: radius);
    double angle = -math.pi / 2;

    for (final seg in [
      {'pct': expiredPct, 'color': AppColors.red},
      {'pct': soonPct,    'color': AppColors.orange},
      {'pct': freshPct,   'color': AppColors.green},
    ]) {
      final pct = seg['pct'] as double;
      if (pct <= 0) continue;
      final sweep = pct * 2 * math.pi * progress;
      canvas.drawArc(rect, angle, sweep, true, Paint()..color = seg['color'] as Color..style = PaintingStyle.fill);
      angle += sweep;
    }

    canvas.drawCircle(center, radius * 0.52, Paint()..color = holeColor);

    if (progress > 0.85) {
      final segs = [
        {'pct': expiredPct, 'label': 'Expired'},
        {'pct': soonPct,    'label': 'Soon'},
        {'pct': freshPct,   'label': 'Fresh'},
      ];
      final dom = segs.reduce((a, b) => (a['pct'] as double) > (b['pct'] as double) ? a : b);
      if ((dom['pct'] as double) > 0) {
        final tp = TextPainter(
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          text: TextSpan(children: [
            TextSpan(text: '${((dom['pct'] as double) * 100).toStringAsFixed(0)}%\n',
                style: const TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.bold)),
            TextSpan(text: dom['label'] as String, style: const TextStyle(color: Colors.black38, fontSize: 9)),
          ]),
        )..layout(maxWidth: radius);
        tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.progress != progress || old.expiredPct != expiredPct ||
          old.soonPct != soonPct   || old.freshPct != freshPct || old.holeColor != holeColor;
}