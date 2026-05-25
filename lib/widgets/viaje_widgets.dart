import 'package:flutter/material.dart';

import '../config/theme.dart';

class MapaViajeWidget extends StatelessWidget {
  const MapaViajeWidget({
    super.key,
    required this.origen,
    required this.destino,
  });

  final String origen;
  final String destino;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: const Color(0xFFF0F2F5),
            child: CustomPaint(painter: _MapGridPainter()),
          ),
          Positioned(
            left: 16,
            top: 60,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('AV. PRINCIPAL', style: TextStyle(fontSize: 9, color: AppTheme.textSecondary, letterSpacing: 1)),
                SizedBox(height: 24),
                Text('JR. COMERCIO', style: TextStyle(fontSize: 9, color: AppTheme.textSecondary, letterSpacing: 1)),
                SizedBox(height: 24),
                Text('AV. INDUSTRIAL', style: TextStyle(fontSize: 9, color: AppTheme.textSecondary, letterSpacing: 1)),
              ],
            ),
          ),
          CustomPaint(
            painter: _RoutePainter(),
            size: Size.infinite,
          ),
          Positioned(
            left: 48,
            bottom: 80,
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: AppTheme.successGreen,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  origen.split(',').first,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Positioned(
            right: 40,
            top: 100,
            child: Text(
              destino.split(' ').first,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.errorRed),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 0,
            child: Center(
              child: Text('🚛', style: TextStyle(fontSize: 28)),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 6),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 8, color: AppTheme.successGreen),
                  SizedBox(width: 6),
                  Text('GPS activo', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.15)
      ..strokeWidth = 1;
    for (var i = 0.0; i < size.width; i += 32) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (var i = 0.0; i < size.height; i += 32) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.15, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.35,
        size.width * 0.78,
        size.height * 0.28,
      );

    final paint = Paint()
      ..color = AppTheme.primaryBlue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);

    final dashPaint = Paint()
      ..color = AppTheme.primaryBlue.withValues(alpha: 0.4)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (var i = 0.0; i < 1.0; i += 0.08) {
      final t = i;
      final x = _bezierPoint(size.width * 0.15, size.width * 0.45, size.width * 0.78, t);
      final y = _bezierPoint(size.height * 0.75, size.height * 0.35, size.height * 0.28, t);
      canvas.drawCircle(Offset(x, y), 2, dashPaint..style = PaintingStyle.fill);
    }
  }

  double _bezierPoint(double p0, double p1, double p2, double t) {
    return (1 - t) * (1 - t) * p0 + 2 * (1 - t) * t * p1 + t * t * p2;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
