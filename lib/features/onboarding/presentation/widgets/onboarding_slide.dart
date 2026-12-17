import 'package:material_ui/material_ui.dart';

import 'package:flow_academic/core/theme/app_colors.dart';

class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({
    super.key,
    required this.indice,
    required this.titulo,
    required this.descripcion,
  });

  final int indice;
  final String titulo;
  final String descripcion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),

      child: Column(
        children: [
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(
              maxWidth: 340,
            ),

            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(24),
            ),

            child: AspectRatio(
              aspectRatio: 1.2,

              child: CustomPaint(
                painter: _OnboardingPainter(indice),
              ),
            ),
          ),

          const SizedBox(height: 40),

          Text(
            'ORDEN EN MOVIMIENTO',
            textAlign: TextAlign.center,
            style: tema.labelSmall?.copyWith(
              color: AppColors.deepSage,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            titulo,
            textAlign: TextAlign.center,
            style: tema.headlineMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            descripcion,
            textAlign: TextAlign.center,
            style: tema.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPainter extends CustomPainter {
  const _OnboardingPainter(this.indice);

  final int indice;

  void _rectangulo(
      Canvas canvas,
      double x,
      double y,
      double ancho,
      double alto,
      Color color,
      ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, ancho, alto),
        const Radius.circular(8),
      ),
      Paint()..color = color,
    );
  }

  void _linea(
      Canvas canvas,
      double x1,
      double y1,
      double x2,
      double y2,
      Color color,
      ) {
    canvas.drawLine(
      Offset(x1, y1),
      Offset(x2, y2),
      Paint()
        ..color = color
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    final escala = size.shortestSide / 200;

    canvas.translate(
      (size.width - 200 * escala) / 2,
      (size.height - 200 * escala) / 2,
    );

    canvas.scale(escala);

    switch (indice) {
      case 0:
        _orden(canvas);
        break;

      case 1:
        _prioridades(canvas);
        break;

      case 2:
        _recursos(canvas);
        break;
    }

    canvas.restore();
  }

  void _orden(Canvas canvas) {
    const colores = [
      AppColors.border,
      Color(0xFFAAB6A4),
      AppColors.sage,
    ];

    for (var i = 0; i < 3; i++) {
      final x = 34.0 + i * 14;
      final y = 30.0 + i * 34;

      _rectangulo(
        canvas,
        x,
        y,
        104,
        64,
        colores[i],
      );

      final color = i == 2
          ? AppColors.white
          : AppColors.deepSage;

      _linea(canvas, x + 14, y + 18, x + 54, y + 18, color);

      _linea(canvas, x + 14, y + 30, x + 78, y + 30, color);
    }
  }

  void _prioridades(Canvas canvas) {
    for (var i = 0; i < 3; i++) {
      final y = 30.0 + i * 50;

      _rectangulo(
        canvas,
        24,
        y,
        152,
        40,
        i == 0
            ? AppColors.sage
            : AppColors.softSage,
      );

      final color = i == 0
          ? AppColors.white
          : AppColors.sage;

      canvas.drawCircle(
        Offset(44, y + 20),
        7,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      _linea(
        canvas,
        62,
        y + 15,
        150.0 - i * 12,
        y + 15,
        color,
      );

      _linea(
        canvas,
        62,
        y + 25,
        118.0 - i * 8,
        y + 25,
        color,
      );
    }
  }

  void _recursos(Canvas canvas) {
    _rectangulo(
      canvas,
      22, 32, 72, 136,
      AppColors.sage,
    );

    _rectangulo(
      canvas,
      104, 32, 74, 63,
      const Color(0xFFAAB6A4),
    );

    _rectangulo(
      canvas,
      104, 105, 74, 63,
      AppColors.border,
    );

    for (var i = 0; i < 4; i++) {
      final y = 52.0 + i * 14;

      _linea(
        canvas,
        36, y, 80, y,
        AppColors.white,
      );
    }

    final triangulo = Path()
      ..moveTo(132, 47)
      ..lineTo(132, 80)
      ..lineTo(154, 63)
      ..close();

    canvas.drawPath(
      triangulo,
      Paint()..color = AppColors.white,
    );

    _linea(canvas, 132, 125, 120, 136, AppColors.deepSage);
    _linea(canvas, 120, 136, 132, 147, AppColors.deepSage);

    _linea(canvas, 150, 125, 162, 136, AppColors.deepSage);
    _linea(canvas, 162, 136, 150, 147, AppColors.deepSage);
  }

  @override
  bool shouldRepaint(
      covariant _OnboardingPainter oldDelegate,
      ) {
    return oldDelegate.indice != indice;
  }
}