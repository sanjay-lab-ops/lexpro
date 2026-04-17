import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'theme/app_theme.dart';
import 'providers/cases_provider.dart';
import 'providers/clients_provider.dart';
import 'providers/reminders_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const LexProApp());
}

class LexProApp extends StatelessWidget {
  const LexProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CasesProvider()..loadCases()),
        ChangeNotifierProvider(create: (_) => ClientsProvider()..loadClients()),
        ChangeNotifierProvider(create: (_) => RemindersProvider()..loadReminders()),
      ],
      child: MaterialApp(
        title: 'LexPro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const SplashScreen(),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, a, __) => const HomeScreen(),
            transitionsBuilder: (_, a, __, child) =>
                FadeTransition(opacity: a, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D1B2A), Color(0xFF1B3A5C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0D1B2A), Color(0xFF1B2A3B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: const Color(0xFFC9A84C),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFC9A84C).withOpacity(0.35),
                        blurRadius: 32,
                        spreadRadius: 4,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: CustomPaint(
                      size: const Size(72, 72),
                      painter: _ScalesPainter(),
                    ),
                  ),
                ).animate().scale(duration: 700.ms, curve: Curves.elasticOut),

                const SizedBox(height: 28),

                Text(
                  'LexPro',
                  style: GoogleFonts.poppins(
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),

                Text(
                  'Legal Practice Manager',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: AppColors.goldLight,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1,
                  ),
                ).animate().fadeIn(delay: 600.ms),

                const SizedBox(height: 12),

                Text(
                  'Raghvendra & Associates',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.white38,
                    fontWeight: FontWeight.w400,
                  ),
                ).animate().fadeIn(delay: 800.ms),

                const SizedBox(height: 80),

                SizedBox(
                  width: 40,
                  height: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: const LinearProgressIndicator(
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation(AppColors.gold),
                    ),
                  ),
                ).animate().fadeIn(delay: 1000.ms),

                const SizedBox(height: 20),

                Text(
                  'Justice with Precision',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white24,
                    fontStyle: FontStyle.italic,
                  ),
                ).animate().fadeIn(delay: 1200.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScalesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gold = const Color(0xFFC9A84C);
    final goldLight = const Color(0xFFE2C56E);
    final goldGlow = const Color(0xFFC9A84C);

    final cx = size.width / 2;
    final cy = size.height / 2;

    // --- Stroke paint ---
    final stroke = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // --- Fill paint ---
    final fill = Paint()..style = PaintingStyle.fill;

    // === BASE TRAPEZOID ===
    fill.color = goldLight;
    final basePath = Path()
      ..moveTo(cx - 14, cy + 30)
      ..lineTo(cx + 14, cy + 30)
      ..lineTo(cx + 10, cy + 35)
      ..lineTo(cx - 10, cy + 35)
      ..close();
    canvas.drawPath(basePath, fill);

    // === PILLAR ===
    fill.color = goldLight;
    final pillarRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + 8), width: 5, height: 56),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(pillarRect, fill);

    // === BEAM ===
    stroke
      ..color = goldLight
      ..strokeWidth = 3.5;
    canvas.drawLine(Offset(cx - 28, cy - 18), Offset(cx + 28, cy - 18), stroke);

    // === TOP PIVOT CIRCLE ===
    fill.color = goldGlow;
    canvas.drawCircle(Offset(cx, cy - 18), 5.5, fill);
    fill.color = const Color(0xFF0D1B2A); // dark center
    canvas.drawCircle(Offset(cx, cy - 18), 2.5, fill);

    // === LEFT CHAIN (3 links) ===
    stroke
      ..color = gold
      ..strokeWidth = 1.6;
    for (int i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(cx - 28, cy - 18 + (i * 5.5)),
        Offset(cx - 28, cy - 18 + (i * 5.5) + 4),
        stroke,
      );
    }

    // === RIGHT CHAIN (3 links) ===
    for (int i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(cx + 28, cy - 18 + (i * 5.5)),
        Offset(cx + 28, cy - 18 + (i * 5.5) + 4),
        stroke,
      );
    }

    // === LEFT PAN ===
    final leftPanY = cy + 2.0;
    final leftPanFill = Paint()
      ..style = PaintingStyle.fill
      ..shader = RadialGradient(
        colors: [goldLight.withOpacity(0.4), goldGlow.withOpacity(0.1)],
      ).createShader(Rect.fromCircle(center: Offset(cx - 28, leftPanY + 4), radius: 16));
    final leftPan = Path()
      ..moveTo(cx - 44, leftPanY)
      ..quadraticBezierTo(cx - 28, leftPanY + 14, cx - 12, leftPanY)
      ..close();
    canvas.drawPath(leftPan, leftPanFill);
    stroke
      ..color = goldLight
      ..strokeWidth = 2.2;
    final leftPanStroke = Path()
      ..moveTo(cx - 44, leftPanY)
      ..quadraticBezierTo(cx - 28, leftPanY + 14, cx - 12, leftPanY);
    canvas.drawPath(leftPanStroke, stroke);
    // pan rim dots
    fill.color = goldLight;
    canvas.drawCircle(Offset(cx - 44, leftPanY), 2.5, fill);
    canvas.drawCircle(Offset(cx - 12, leftPanY), 2.5, fill);

    // === RIGHT PAN ===
    final rightPanY = cy + 2.0;
    final rightPanFill = Paint()
      ..style = PaintingStyle.fill
      ..shader = RadialGradient(
        colors: [goldLight.withOpacity(0.4), goldGlow.withOpacity(0.1)],
      ).createShader(Rect.fromCircle(center: Offset(cx + 28, rightPanY + 4), radius: 16));
    final rightPan = Path()
      ..moveTo(cx + 12, rightPanY)
      ..quadraticBezierTo(cx + 28, rightPanY + 14, cx + 44, rightPanY)
      ..close();
    canvas.drawPath(rightPan, rightPanFill);
    final rightPanStroke = Path()
      ..moveTo(cx + 12, rightPanY)
      ..quadraticBezierTo(cx + 28, rightPanY + 14, cx + 44, rightPanY);
    canvas.drawPath(rightPanStroke, stroke);
    fill.color = goldLight;
    canvas.drawCircle(Offset(cx + 12, rightPanY), 2.5, fill);
    canvas.drawCircle(Offset(cx + 44, rightPanY), 2.5, fill);

    // === DECORATIVE STARS on beam ends ===
    _drawStar(canvas, Offset(cx - 28, cy - 18), 4.5, fill..color = goldLight);
    _drawStar(canvas, Offset(cx + 28, cy - 18), 4.5, fill..color = goldLight);
  }

  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final outerAngle = (i * 72 - 90) * 3.14159 / 180;
      final innerAngle = outerAngle + 36 * 3.14159 / 180;
      final outer = Offset(
        center.dx + r * math.cos(outerAngle),
        center.dy + r * math.sin(outerAngle),
      );
      final inner = Offset(
        center.dx + (r * 0.45) * math.cos(innerAngle),
        center.dy + (r * 0.45) * math.sin(innerAngle),
      );
      if (i == 0) {
        path.moveTo(outer.dx, outer.dy);
      } else {
        path.lineTo(outer.dx, outer.dy);
      }
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
