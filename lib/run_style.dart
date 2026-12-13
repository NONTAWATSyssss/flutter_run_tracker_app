import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

abstract final class RunStyle {
  static const ink = Color(0xFF11284B);
  static const blue = Color(0xFF2056C9);
  static const cyan = Color(0xFF65DEFF);
  static const cloud = Color(0xFFF4F7FB);
  static const slate = Color(0xFF506680);
  static const rule = Color(0xFFB5C4D5);
}

class TrackSurface extends StatelessWidget {
  const TrackSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF102443), Color(0xFF163866), Color(0xFF205486)],
        ),
      ),
      child: CustomPaint(painter: const _TrackPainter(), child: child),
    );
  }
}

class _TrackPainter extends CustomPainter {
  const _TrackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width * .5, size.height * .5);
    canvas.rotate(-.28);
    final span = math.max(size.width * .83, size.height * .76);
    final height = math.min(size.height * .70, span * .80);
    final gap = (size.shortestSide * .04).clamp(6.0, 18.0);
    final line = Paint()..style = PaintingStyle.stroke;
    final inner = Rect.fromCenter(
      center: Offset.zero,
      width: span,
      height: height,
    );
    for (var lane = 0; lane < 7; lane++) {
      final rect = inner.inflate(lane * gap);
      line
        ..strokeWidth = lane == 0 ? 1.8 : 1
        ..color = lane == 0 ? const Color(0x8859CBF4) : const Color(0x457AB8DC);
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
          line);
    }
    // เส้นแบ่งเลนบริเวณเส้นชัย
    line
      ..color = const Color(0x917BD8FA)
      ..strokeWidth = 2;
    final finishX = -span * .16;
    for (var lane = 0; lane < 6; lane++) {
      final y = inner.bottom + lane * gap;
      canvas.drawLine(
          Offset(finishX, y + 1), Offset(finishX, y + gap - 1), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrackPainter oldDelegate) => false;
}

class RunWordmark extends StatelessWidget {
  const RunWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Run Tracker',
      style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          fontStyle: FontStyle.italic,
          letterSpacing: -.7),
    );
  }
}

class RunPhoto extends StatelessWidget {
  const RunPhoto(this.url, {super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset('assets/images/logo.png', fit: BoxFit.contain);
    if (url.isEmpty) return fallback;
    if (url.startsWith('data:')) {
      return Image.memory(UriData.parse(url).contentAsBytes(),
          fit: BoxFit.cover, errorBuilder: (_, error, stack) => fallback);
    }
    return Image.network(url,
        fit: BoxFit.cover, errorBuilder: (_, error, stack) => fallback);
  }
}
