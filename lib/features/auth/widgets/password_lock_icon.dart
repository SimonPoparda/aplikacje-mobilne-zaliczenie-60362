import 'package:dsw60362/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class PasswordLockIcon extends StatelessWidget {
  const new({
    super.key,
    this.color = AppColors.primaryDark,
    this.size = 26,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _PasswordLockPainter(color: color),
    );
  }
}

class _PasswordLockPainter extends CustomPainter {
  const new({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.18,
        size.height * 0.42,
        size.width * 0.64,
        size.height * 0.50,
      ),
      Radius.circular(size.width * 0.10),
    );
    canvas.drawRRect(bodyRect, stroke);

    final shacklePath = Path()
      ..moveTo(size.width * 0.31, size.height * 0.42)
      ..lineTo(size.width * 0.31, size.height * 0.27)
      ..arcToPoint(
        Offset(size.width * 0.69, size.height * 0.27),
        radius: Radius.circular(size.width * 0.19),
      )
      ..lineTo(size.width * 0.69, size.height * 0.42);
    canvas.drawPath(shacklePath, stroke);

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final dotRadius = size.width * 0.048;
    final cy = size.height * 0.67;
    for (final factor in <double>[0.35, 0.50, 0.65]) {
      canvas.drawCircle(Offset(size.width * factor, cy), dotRadius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_PasswordLockPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
