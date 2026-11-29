// Pantallas de bienvenida: splash (01) y presentación de la app (18).

import 'package:flutter/material.dart';

import '../theme.dart';

/// Foto de portada exportada desde Figma (ruta con un auto y una moto).
const splashImage = 'assets/images/splash.webp';

/// 01 · Splash: foto de ruta al atardecer, título y botón "Comenzar".
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onStart, required this.onLogin});

  /// "Comenzar": muestra la presentación de la app.
  final VoidCallback onStart;

  /// "Ya tengo una cuenta": va directo al inicio de sesión.
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Si la foto no está, se dibuja el paisaje con código.
          Image.asset(
            splashImage,
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            errorBuilder: (_, _, _) => const CustomPaint(painter: RoadScenePainter()),
          ),
          // Degradados para que el texto y los botones se lean sobre la foto.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00FFFFFF), Color(0x00000000), Color(0xB3000000)],
                stops: [0.0, 0.62, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 0, 26, 18),
              child: Column(
                children: [
                  const Spacer(flex: 5),
                  const Text(
                    '¿Auto o moto?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF243F82),
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      shadows: [Shadow(color: Color(0x66FFFFFF), blurRadius: 12)],
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Descubrí cuánto cuesta realmente tu viaje',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF1D2B3F),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      shadows: [Shadow(color: Color(0x99FFFFFF), blurRadius: 10)],
                    ),
                  ),
                  const Spacer(flex: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFE8EEF7),
                      foregroundColor: AppColors.ink,
                    ),
                    onPressed: onStart,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Text('Comenzar'), SizedBox(width: 8), Icon(Icons.arrow_forward_rounded, size: 18)],
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: onLogin,
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: const Text('Ya tengo una cuenta', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paisaje dibujado con código: cielo, sol, montañas y ruta.
class RoadScenePainter extends CustomPainter {
  const RoadScenePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF78B7E8), Color(0xFFFFD6A1), Color(0xFFFFA96C)],
        ).createShader(rect),
    );
    canvas.drawCircle(Offset(size.width * .76, size.height * .42), 42, Paint()..color = const Color(0xFFFFE6A9));

    Path mountain(List<double> ys) {
      final p = Path()..moveTo(0, size.height * ys[0]);
      for (var i = 1; i < ys.length; i++) {
        p.lineTo(size.width * (i / (ys.length - 1)), size.height * ys[i]);
      }
      return p
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
    }

    canvas.drawPath(mountain([.66, .37, .58, .30, .62, .48]), Paint()..color = const Color(0xFF607F9A));
    canvas.drawPath(mountain([.72, .52, .73, .48, .70]), Paint()..color = const Color(0xFF344F65));

    final road = Path()
      ..moveTo(size.width * .43, size.height * .66)
      ..lineTo(size.width * .57, size.height * .66)
      ..lineTo(size.width * 1.08, size.height)
      ..lineTo(size.width * -.08, size.height)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF293746));

    final lane = Paint()
      ..color = const Color(0xFFEAF2F8)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final y = size.height * (.72 + i * .09);
      final half = (y - size.height * .66) * .06;
      canvas.drawLine(Offset(size.width * .5, y - half * 2), Offset(size.width * .5, y + half * 2), lane);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 18 · Presentación: tres páginas que explican la propuesta.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int page = 0;

  static const pages = [
    (
      Icons.local_gas_station_rounded,
      'La nafta es solo una parte',
      'Cada kilómetro también gasta aceite, cubiertas, frenos y service. Ese desgaste se paga meses después y nadie lo asocia al viaje.',
      AppColors.orange,
    ),
    (
      Icons.calculate_rounded,
      'Calculamos el costo real',
      'Cargás tus vehículos una vez y la app suma combustible + desgaste por km. Cada viaje pasa a ser un número verificable.',
      AppColors.blue,
    ),
    (
      Icons.insights_rounded,
      'Decidí con datos',
      'Compará auto y moto antes de salir, con el clima del momento, y mirá cuánto ahorrás mes a mes.',
      AppColors.green,
    ),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void next() {
    if (page == pages.length - 1) {
      widget.onDone();
    } else {
      controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: widget.onDone, child: const Text('Saltar')),
            ),
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => page = i),
                itemBuilder: (context, i) {
                  final p = pages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 190,
                          height: 190,
                          decoration: BoxDecoration(color: p.$4.withValues(alpha: .1), shape: BoxShape.circle),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (i == 2) ...[
                                const Icon(Icons.directions_car_filled_rounded, size: 58, color: AppColors.blue),
                                const SizedBox(width: 6),
                                const Icon(Icons.two_wheeler_rounded, size: 58, color: AppColors.orange),
                              ] else
                                Icon(p.$1, size: 84, color: p.$4),
                            ],
                          ),
                        ),
                        const SizedBox(height: 36),
                        Text(p.$2,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy, letterSpacing: -.5)),
                        const SizedBox(height: 12),
                        Text(p.$3,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.muted, fontSize: 15, height: 1.45)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == page ? AppColors.blue : AppColors.line,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
              child: FilledButton(
                onPressed: next,
                child: Text(page == pages.length - 1 ? 'Empezar' : 'Siguiente'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
