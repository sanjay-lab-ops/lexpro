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
                // ── Emblem circle ──
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0D1B2A),
                    border: Border.all(color: const Color(0xFFC9A84C), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFC9A84C).withOpacity(0.35),
                        blurRadius: 36,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                  child: Center(
                    child: CustomPaint(
                      size: const Size(96, 96),
                      painter: _LadyJusticePainter(),
                    ),
                  ),
                ).animate().scale(duration: 800.ms, curve: Curves.elasticOut),

                const SizedBox(height: 14),

                // ── R & A monogram ──
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 28, height: 1.2, color: const Color(0xFFC9A84C)),
                    const SizedBox(width: 10),
                    Text(
                      'R  &  A',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFE2C56E),
                        letterSpacing: 5,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(width: 28, height: 1.2, color: const Color(0xFFC9A84C)),
                  ],
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),

                const SizedBox(height: 22),

                Text(
                  'LexPro',
                  style: GoogleFonts.poppins(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ).animate().fadeIn(delay: 650.ms).slideY(begin: 0.2),

                Text(
                  'Legal Practice Manager',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    color: AppColors.goldLight,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1,
                  ),
                ).animate().fadeIn(delay: 800.ms),

                const SizedBox(height: 10),

                Text(
                  'Raghvendra & Associates',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white38,
                    fontWeight: FontWeight.w400,
                  ),
                ).animate().fadeIn(delay: 950.ms),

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

/// Lady Justice emblem painter — gold engraving style on dark background.
/// Figure holds scales (left, raised) and sword (right, lowered).
/// Drawn for a 96×96 canvas centred in a 140×140 circle.
class _LadyJusticePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const gold = Color(0xFFC9A84C);
    const goldLight = Color(0xFFE2C56E);
    const dark = Color(0xFF0D1B2A);

    final cx = size.width / 2;

    final sp = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = goldLight
      ..strokeWidth = 1.8;

    final fp = Paint()..style = PaintingStyle.fill..color = goldLight;
    final dp = Paint()..style = PaintingStyle.fill..color = dark;

    // ── CROWN (5 points) ──
    final crown = Path()
      ..moveTo(cx - 13, 17)
      ..lineTo(cx - 11, 7)    // spike L
      ..lineTo(cx - 6, 13)
      ..lineTo(cx - 3, 5)     // spike LC
      ..lineTo(cx,     1)     // spike C (tallest)
      ..lineTo(cx + 3, 5)     // spike RC
      ..lineTo(cx + 6, 13)
      ..lineTo(cx + 11, 7)    // spike R
      ..lineTo(cx + 13, 17)
      ..close();
    fp.color = gold;
    canvas.drawPath(crown, fp);

    // Crown band
    fp.color = goldLight;
    canvas.drawRect(Rect.fromLTWH(cx - 13, 16, 26, 3.5), fp);

    // ── HEAD ──
    fp.color = goldLight;
    canvas.drawCircle(Offset(cx, 27), 8.5, fp);

    // Blindfold band
    dp.color = dark;
    canvas.drawRect(Rect.fromLTWH(cx - 9, 24.5, 18, 3), dp);

    // Hair flowing right (3 curved lines)
    sp.color = gold;
    sp.strokeWidth = 1.6;
    for (int i = 0; i < 3; i++) {
      final yOff = 23.0 + i * 3;
      final curve = Path()
        ..moveTo(cx + 7, yOff)
        ..quadraticBezierTo(cx + 16, yOff + 6, cx + 14, yOff + 18);
      canvas.drawPath(curve, sp);
    }

    // ── ROBE / BODY ──
    fp.color = gold;
    final body = Path()
      ..moveTo(cx - 6, 36)   // neck L
      ..lineTo(cx - 19, 46)  // L shoulder
      ..lineTo(cx - 22, 84)  // hem L
      ..lineTo(cx + 22, 84)  // hem R
      ..lineTo(cx + 19, 46)  // R shoulder
      ..lineTo(cx + 6, 36)   // neck R
      ..close();
    canvas.drawPath(body, fp);

    // Robe fold lines (dark)
    sp.color = dark;
    sp.strokeWidth = 1.1;
    canvas.drawLine(Offset(cx, 38), Offset(cx - 2, 82), sp);
    canvas.drawLine(Offset(cx - 11, 48), Offset(cx - 14, 82), sp);
    canvas.drawLine(Offset(cx + 10, 48), Offset(cx + 13, 82), sp);

    // ── LEFT ARM raised (holding scales) ──
    sp.color = goldLight;
    sp.strokeWidth = 3.2;
    canvas.drawLine(Offset(cx - 19, 46), Offset(cx - 33, 36), sp); // upper arm
    canvas.drawLine(Offset(cx - 33, 36), Offset(cx - 30, 23), sp); // forearm

    // Scales held in left hand
    sp.strokeWidth = 1.6;
    canvas.drawLine(Offset(cx - 30, 23), Offset(cx - 30, 18), sp); // rod up
    sp.strokeWidth = 2.0;
    canvas.drawLine(Offset(cx - 39, 18), Offset(cx - 21, 18), sp); // beam
    fp.color = goldLight;
    canvas.drawCircle(Offset(cx - 30, 16), 2, fp); // pivot gem

    // Left pan chain + bowl
    sp.strokeWidth = 1.3;
    canvas.drawLine(Offset(cx - 39, 18), Offset(cx - 39, 22), sp);
    canvas.drawLine(Offset(cx - 21, 18), Offset(cx - 21, 22), sp);
    final lBowl = Path()
      ..moveTo(cx - 44, 22)
      ..quadraticBezierTo(cx - 39, 28, cx - 34, 22);
    canvas.drawPath(lBowl, sp);
    final rBowl = Path()
      ..moveTo(cx - 26, 22)
      ..quadraticBezierTo(cx - 21, 28, cx - 16, 22);
    canvas.drawPath(rBowl, sp);

    // ── RIGHT ARM lowered (sword) ──
    sp.color = goldLight;
    sp.strokeWidth = 3.2;
    canvas.drawLine(Offset(cx + 19, 46), Offset(cx + 32, 57), sp); // upper arm

    // Sword grip
    fp.color = goldLight;
    canvas.drawCircle(Offset(cx + 32, 57), 3.5, fp); // pommel
    sp.strokeWidth = 2.2;
    canvas.drawLine(Offset(cx + 32, 60), Offset(cx + 32, 84), sp); // blade
    // Crossguard
    sp.strokeWidth = 2.0;
    canvas.drawLine(Offset(cx + 26, 64), Offset(cx + 38, 64), sp);
    // Blade tip
    final sTip = Path()
      ..moveTo(cx + 29.5, 81)
      ..lineTo(cx + 32, 87)
      ..lineTo(cx + 34.5, 81)
      ..close();
    fp.color = goldLight;
    canvas.drawPath(sTip, fp);

    // ── BASE PEDESTAL ──
    fp.color = gold;
    final ped = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, 88), width: 34, height: 5),
      const Radius.circular(2),
    );
    canvas.drawRRect(ped, fp);
    final pedBase = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, 92), width: 42, height: 4),
      const Radius.circular(2),
    );
    canvas.drawRRect(pedBase, fp);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
