import 'package:material_ui/material_ui.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';

class ShahmeloLogoMark extends StatelessWidget {
  const ShahmeloLogoMark({super.key, this.size = 24, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MemoryFoldPainter(
          color: color,
          teal: colors.primary,
          tealSoft: colors.brandTealSoft,
          coral: colors.accentCoral,
        ),
      ),
    );
  }
}

class _MemoryFoldPainter extends CustomPainter {
  const _MemoryFoldPainter({
    required this.color, required this.teal, required this.tealSoft, required this.coral,
  });

  final Color? color;
  final Color teal, tealSoft, coral;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24;
    final sy = size.height / 24;
    final path = Path()
      ..moveTo(7 * sx, 3 * sy)
      ..cubicTo(12 * sx, 0.5 * sy, 19.5 * sx, 2 * sy, 19 * sx, 7 * sy)
      ..cubicTo(18.5 * sx, 10 * sy, 13 * sx, 11 * sy, 8 * sx, 12 * sy)
      ..cubicTo(13 * sx, 13 * sy, 20 * sx, 14 * sy, 19 * sx, 18.5 * sy)
      ..cubicTo(18 * sx, 23 * sy, 11 * sx, 23.5 * sy, 7 * sx, 21 * sy);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.1 * sx
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = color == null
          ? LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [teal, tealSoft, coral], stops: const [0, 0.52, 1],
            ).createShader(Offset.zero & size)
          : null
      ..color = color ?? Colors.white;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MemoryFoldPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.teal != teal ||
      oldDelegate.tealSoft != tealSoft || oldDelegate.coral != coral;
}
