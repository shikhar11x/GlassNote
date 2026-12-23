import 'dart:math';

import 'package:material_ui/material_ui.dart';

const ink = Color(0xFF2E2A36);

/// Saved colour values stay the same, so old notes need no migration.
Color paperColor(int saved) => Color(switch (saved) {
  0xFF46306B => 0xFFE5D4F5, // lavender
  0xFF1F3F73 => 0xFFCBE4F9, // blue
  0xFF164E57 => 0xFFCDEFD9, // mint
  0xFF5A2A4A => 0xFFF9D3DC, // pink
  0xFF33353B => 0xFFF4EDDF, // cream
  _ => 0xFFFFEF9F, // yellow
});

class PaperPainter extends CustomPainter {
  const PaperPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.brown, 0.10)!],
        ).createShader(rect),
    );

    final random = Random(7); // same grain on every repaint
    final grain = Paint();
    for (var i = 0; i < size.width * size.height / 60; i++) {
      grain.color = (random.nextBool() ? Colors.white : Colors.brown)
          .withValues(alpha: 0.18);
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        0.6,
        grain,
      );
    }

    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, h - 18)
        ..lineTo(0, h)
        ..lineTo(18, h)
        ..close(),
      Paint()..color = Colors.black26,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h - 18)
        ..lineTo(18, h - 18)
        ..lineTo(18, h)
        ..close(),
      Paint()..color = Color.lerp(color, Colors.white, 0.45)!,
    );
  }

  @override
  bool shouldRepaint(PaperPainter old) => old.color != color;
}

class RuledPainter extends CustomPainter {
  RuledPainter(this.scroll, this.spacing) : super(repaint: scroll);
  final ScrollController scroll;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final offset = scroll.hasClients ? scroll.offset : 0.0;
    final line = Paint()..color = const Color(0x333A5A8C);
    for (var y = spacing - offset % spacing; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(RuledPainter old) => old.spacing != spacing;
}
