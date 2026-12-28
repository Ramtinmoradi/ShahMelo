import 'package:material_ui/material_ui.dart';
import 'package:melora/core/design_system/theme/melora_theme_extension.dart';

class MeloraLogoMark extends StatelessWidget {
  const MeloraLogoMark({
    super.key,
    this.size = 24,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? context.meloraColors.primary;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MeloraWaveformPainter(color: resolvedColor),
      ),
    );
  }
}

class _MeloraWaveformPainter extends CustomPainter {
  const _MeloraWaveformPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final sx = size.width / 24;
    final sy = size.height / 24;
    final radius = Radius.circular(1.25 * sx);

    final bars = <Rect>[
      Rect.fromLTWH(3 * sx, 9 * sy, 2.5 * sx, 6 * sy),
      Rect.fromLTWH(8 * sx, 5 * sy, 2.5 * sx, 14 * sy),
      Rect.fromLTWH(13 * sx, 3 * sy, 2.5 * sx, 18 * sy),
      Rect.fromLTWH(18 * sx, 7 * sy, 2.5 * sx, 10 * sy),
    ];

    for (final bar in bars) {
      canvas.drawRRect(RRect.fromRectAndRadius(bar, radius), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MeloraWaveformPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
