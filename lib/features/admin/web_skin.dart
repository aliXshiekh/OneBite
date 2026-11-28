import 'package:flutter/material.dart';

import '../../core/widgets/common.dart';

/// Visual language of the web panel. Everything is derived from the
/// restaurant's brand color, so a green or black restaurant looks as
/// polished as an orange one.
class Skin {
  Skin._();

  /// Lighter companion of [c] used for the second stop of gradients.
  static Color lift(Color c, [double amount = 0.28]) =>
      Color.lerp(c, Colors.white, amount)!;

  static LinearGradient gradient(Color c) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lift(c, 0.22), c],
  );

  /// Very light wash of the brand color (page tint / hero cards).
  static Color wash(Color c, Brightness b, [double t = 0.12]) =>
      b == Brightness.dark
      ? Color.lerp(const Color(0xFF14161B), c, t * 0.6)!
      : Color.lerp(Colors.white, c, t)!;

  static String _u(String id) =>
      'https://images.unsplash.com/photo-$id?auto=format&fit=crop&w=600&q=75';

  /// Food photos (Unsplash, free licence) that suit a restaurant: main + two accents.
  static List<String> photosFor(String name) {
    final n = name.toLowerCase();
    if (RegExp(r'pizza|dera|desi|karahi|bbq|grill').hasMatch(n)) {
      return [
        _u('1513104890138-7c749659a591'),
        _u('1565299624946-b28f40a0ae38'),
        _u('1555939594-58d7cb561ad1'),
      ];
    }
    if (RegExp(r'cafe|coffee|sweet|cake|bake|dessert|ice').hasMatch(n)) {
      return [
        _u('1551024601-bec78aea704b'),
        _u('1495474472287-4d71bcdd2085'),
        _u('1573080496219-bb080dd4f877'),
      ];
    }
    return [
      _u('1568901346375-23c9450c58cd'),
      _u('1573080496219-bb080dd4f877'),
      _u('1550547660-d9450f859349'),
    ];
  }
}

/// Soft brand-tinted page background with floating glows.
class WebBackdrop extends StatelessWidget {
  const WebBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme.primary;
    final dark = t.brightness == Brightness.dark;
    Widget glow(double size, Color color) => IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [const Color(0xFF101216), Skin.wash(c, Brightness.dark, 0.2)]
              : [Colors.white, Skin.wash(c, Brightness.light, 0.14)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -260,
            right: 120,
            child: glow(780, c.withValues(alpha: dark ? 0.08 : 0.11)),
          ),
          Positioned(
            top: -160,
            right: -120,
            child: glow(520, c.withValues(alpha: dark ? 0.14 : 0.18)),
          ),
          Positioned(
            top: 260,
            left: -220,
            child: glow(520, c.withValues(alpha: dark ? 0.06 : 0.09)),
          ),
          Positioned(
            bottom: -200,
            left: -140,
            child: glow(560, c.withValues(alpha: dark ? 0.10 : 0.12)),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// White card with a soft shadow, used for panels on the tinted background.
BoxDecoration softCard(BuildContext context, {double radius = 22}) {
  final t = Theme.of(context);
  final dark = t.brightness == Brightness.dark;
  return BoxDecoration(
    color: dark ? const Color(0xFF1A1D23) : Colors.white,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(
        color: (dark ? Colors.black : t.colorScheme.primary).withValues(
          alpha: dark ? 0.3 : 0.08,
        ),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ],
  );
}

/// Pill button filled with a brand gradient.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.height = 52,
    this.expand = true,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.primary;
    final on = ThemeData.estimateBrightnessForColor(c) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final enabled = onPressed != null && !busy;
    return Opacity(
      opacity: onPressed == null ? 0.55 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: Skin.gradient(c),
          borderRadius: BorderRadius.circular(height),
          boxShadow: [
            BoxShadow(
              color: c.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(height),
            onTap: enabled ? onPressed : null,
            child: Container(
              height: height,
              width: expand ? double.infinity : null,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              alignment: Alignment.center,
              child: busy
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: on,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 19, color: on),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: TextStyle(
                            color: on,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Food photo collage: one large round photo with two smaller floating ones.
class FoodArt extends StatelessWidget {
  const FoodArt({
    super.key,
    required this.name,
    this.size = 220,
    this.angle = 0,
  });
  final String name;
  final double size;
  final double angle;

  Widget _disc(String url, double d, {double ring = 5}) => Container(
    width: d,
    height: d,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.18),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    padding: EdgeInsets.all(ring),
    child: ClipOval(child: NetImage(url)),
  );

  @override
  Widget build(BuildContext context) {
    final p = Skin.photosFor(name);
    return IgnorePointer(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: size * 0.12,
              top: size * 0.04,
              child: _disc(p[0], size * 0.78, ring: 6),
            ),
            Positioned(
              right: -size * 0.04,
              bottom: size * 0.12,
              child: Transform.rotate(
                angle: 0.5,
                child: _Garnish(size * 0.22, tomato: true),
              ),
            ),
            Positioned(
              left: size * 0.02,
              top: size * 0.24,
              child: Transform.rotate(angle: -0.7, child: _Garnish(size * 0.2)),
            ),
            Positioned(
              right: size * 0.1,
              top: -size * 0.04,
              child: Transform.rotate(angle: 0.9, child: _Garnish(size * 0.16)),
            ),
            Positioned(
              right: size * 0.3,
              bottom: -size * 0.03,
              child: Transform.rotate(
                angle: -0.3,
                child: _Garnish(size * 0.15, tomato: true),
              ),
            ),
            Positioned(
              left: 0,
              bottom: size * 0.02,
              child: _disc(p[1], size * 0.34, ring: 4),
            ),
            Positioned(
              right: 0,
              top: size * 0.0,
              child: _disc(p[2], size * 0.26, ring: 3),
            ),
          ],
        ),
      ),
    );
  }
}

class _Garnish extends StatelessWidget {
  const _Garnish(this.d, {this.tomato = false});
  final double d;
  final bool tomato;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(d, d),
    painter: tomato ? _TomatoPainter() : _LeafPainter(),
  );
}

class _TomatoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2;
    canvas.drawCircle(
      c + Offset(0, r * 0.08),
      r,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFF6B5A), Color(0xFFD62F26)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r * 0.78,
      Paint()..color = const Color(0xFFFFB3A6).withValues(alpha: 0.55),
    );
    for (var i = 0; i < 5; i++) {
      final a = i * 1.2566;
      final seed = c + Offset.fromDirection(a, r * 0.46);
      canvas.drawOval(
        Rect.fromCenter(center: seed, width: r * 0.28, height: r * 0.4),
        Paint()..color = const Color(0xFFFFE6A8),
      );
    }
  }

  @override
  bool shouldRepaint(_TomatoPainter o) => false;
}

class _LeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final path = Path()
      ..moveTo(w * 0.05, h * 0.95)
      ..cubicTo(w * 0.0, h * 0.4, w * 0.45, h * 0.0, w * 0.98, h * 0.05)
      ..cubicTo(w * 1.0, h * 0.55, w * 0.6, h * 1.0, w * 0.05, h * 0.95)
      ..close();
    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.35), 3, false);
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF6FCB4A), Color(0xFF2E8B2E)],
        ).createShader(Offset.zero & s),
    );
    canvas.drawLine(
      Offset(w * 0.08, h * 0.92),
      Offset(w * 0.92, h * 0.08),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(_LeafPainter o) => false;
}

/// The Niwala mark: a serving cloche, drawn in [color].
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size), painter: _ClochePainter(color));
}

class _ClochePainter extends CustomPainter {
  _ClochePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Skin.lift(color, 0.3), color],
      ).createShader(Offset.zero & s);
    final dome = Path()
      ..moveTo(w * 0.12, h * 0.68)
      ..arcToPoint(
        Offset(w * 0.88, h * 0.68),
        radius: Radius.circular(w * 0.38),
        clockwise: true,
      )
      ..close();
    canvas.drawPath(dome, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.72, w * 0.92, h * 0.1),
        Radius.circular(h * 0.05),
      ),
      paint,
    );
    canvas.drawCircle(Offset(w * 0.5, h * 0.2), w * 0.06, paint);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.485, h * 0.24, w * 0.03, h * 0.08),
      paint,
    );
    canvas.drawArc(
      Rect.fromLTWH(w * 0.22, h * 0.36, w * 0.5, w * 0.5),
      3.5,
      0.9,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ClochePainter o) => o.color != color;
}

/// Big flowing brand-coloured wave for the bottom-left corner.
class WaveCorner extends StatelessWidget {
  const WaveCorner({
    super.key,
    required this.color,
    this.width = 520,
    this.height = 220,
  });
  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(size: Size(width, height), painter: _WavePainter(color)),
  );
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.c);
  final Color c;

  @override
  void paint(Canvas canvas, Size s) {
    Path wave(double top, double ctl) => Path()
      ..moveTo(0, s.height * top)
      ..cubicTo(
        s.width * 0.25,
        s.height * (top - ctl),
        s.width * 0.5,
        s.height * (top + ctl),
        s.width,
        s.height,
      )
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(
      wave(0.35, 0.2),
      Paint()..color = c.withValues(alpha: 0.18),
    );
    canvas.drawPath(
      wave(0.6, 0.18),
      Paint()
        ..shader = LinearGradient(
          colors: [Skin.lift(c, 0.2), c],
        ).createShader(Offset.zero & s),
    );
  }

  @override
  bool shouldRepaint(_WavePainter o) => o.c != c;
}

/// Smooth decorative trend line with a soft fill.
class Spark extends StatelessWidget {
  const Spark({super.key, required this.values, required this.color, this.width = 96, this.height = 40});
  final List<double> values;
  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _SparkPainter(values, color),
    size: Size(width, height),
  );
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.v, this.color);
  final List<double> v;
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    var data = v;
    if (data.length < 2 || data.every((e) => e == data.first))
      data = const [3, 4, 3.5, 5, 4.5, 6, 7];
    final lo = data.reduce((a, b) => a < b ? a : b);
    final hi = data.reduce((a, b) => a > b ? a : b);
    final span = (hi - lo) == 0 ? 1 : hi - lo;
    final pts = [
      for (var i = 0; i < data.length; i++)
        Offset(
          s.width * i / (data.length - 1),
          s.height - 4 - (s.height - 10) * (data[i] - lo) / span,
        ),
    ];
    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final mid = (pts[i - 1].dx + pts[i].dx) / 2;
      line.cubicTo(mid, pts[i - 1].dy, mid, pts[i].dy, pts[i].dx, pts[i].dy);
    }
    final fill = Path.from(line)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & s),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter o) => o.v != v || o.color != color;
}
