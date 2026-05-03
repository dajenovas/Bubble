import 'package:bubble/data/auth.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'login_page.dart';

class EnvelopePage extends StatefulWidget {
  const EnvelopePage({super.key});

  @override
  State<EnvelopePage> createState() => _EnvelopePageState();
}

class _EnvelopePageState extends State<EnvelopePage>
    with TickerProviderStateMixin {
  late AnimationController _flapController;
  late Animation<double> _flapAngle;
  late AnimationController _letterController;
  late Animation<double> _letterRise;
  late Animation<double> _letterFade;
  late AnimationController _sealController;
  late Animation<double> _sealScale;
  late Animation<double> _sealFade;
  late AnimationController _sheetController;
  late Animation<double> _sheetScale;
  late Animation<double> _sheetFade;

  bool _opened = false;
  bool _showSheet = false;

  static const List<Widget> _decorativeHeartsList = [
    Positioned(top: 40, left: 30, child: Icon(Icons.favorite, size: 22, color: Color.fromARGB(64, 232, 121, 154))),
    Positioned(top: 120, right: 20, child: Icon(Icons.favorite, size: 14, color: Color.fromARGB(46, 212, 165, 201))),
    Positioned(bottom: 80, left: 20, child: Icon(Icons.favorite, size: 18, color: Color.fromARGB(51, 232, 164, 181))),
    Positioned(bottom: 160, right: 35, child: Icon(Icons.favorite, size: 26, color: Color.fromARGB(38, 208, 202, 238))),
  ];

  @override
  void initState() {
    super.initState();
    _flapController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _flapAngle = Tween<double>(begin: 0.0, end: math.pi)
        .animate(CurvedAnimation(parent: _flapController, curve: Curves.easeInOut));

    _sealController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _sealScale = Tween<double>(begin: 1.0, end: 0.0)
        .animate(CurvedAnimation(parent: _sealController, curve: Curves.easeIn));
    _sealFade = Tween<double>(begin: 1.0, end: 0.0)
        .animate(CurvedAnimation(parent: _sealController, curve: Curves.easeIn));

    _letterController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _letterRise = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _letterController, curve: Curves.easeOutCubic));
    _letterFade = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _letterController, curve: Curves.easeOut));

    _sheetController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _sheetScale = Tween<double>(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _sheetController, curve: Curves.easeOutBack));
    _sheetFade = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _sheetController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _flapController.dispose();
    _sealController.dispose();
    _letterController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  Future<void> _openEnvelope() async {
    if (_opened) return;
    setState(() => _opened = true);
    await _sealController.forward();
    await _flapController.forward();
    await _letterController.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() => _showSheet = true);
    _sheetController.forward();
  }

  void _closeSheet() {
    _sheetController.reverse().then((_) => setState(() => _showSheet = false));
  }

  void _goToLogin() {
    Auth.completeFirstTime();
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => const LoginPage(),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Color(0xFFFDF6F4), Color(0xFFF2E8E5)],
          ),
        ),
        child: Stack(
          children: [
            // Decorative hearts
            ..._decorativeHearts(),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: _openEnvelope,
                      child: SizedBox(
                        width: 300,
                        height: 210,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _EnvelopeBody(),
                            // Letter peek
                            AnimatedBuilder(
                              animation: _letterRise,
                              builder: (_, __) => Positioned(
                                left: 30, right: 30, bottom: 20,
                                child: Transform.translate(
                                  offset: Offset(0, -_letterRise.value * 90),
                                  child: Opacity(opacity: _letterFade.value, child: _LetterPeek()),
                                ),
                              ),
                            ),
                            // Flap
                            AnimatedBuilder(
                              animation: _flapAngle,
                              builder: (_, __) => Positioned(
                                top: 0, left: 0, right: 0,
                                child: _EnvelopeFlap(angle: _flapAngle.value),
                              ),
                            ),
                            // Seal
                            AnimatedBuilder(
                              animation: _sealScale,
                              builder: (_, __) => Positioned(
                                top: 70, left: 0, right: 0,
                                child: Center(
                                  child: Transform.scale(
                                    scale: _sealScale.value,
                                    child: Opacity(
                                      opacity: _sealFade.value,
                                      child: _SealButton(onTap: _openEnvelope),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    AnimatedOpacity(
                      opacity: _opened ? 0.0 : 1.0,
                      duration: const Duration(milliseconds: 400),
                      child: const Text(
                        'Tap the envelope to reveal',
                        style: TextStyle(fontSize: 15, color: Color(0xFF9E8880), letterSpacing: 0.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Letter sheet overlay
            if (_showSheet)
              GestureDetector(
                onTap: _closeSheet,
                child: Container(
                  color: Colors.black.withOpacity(0.35),
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _sheetScale,
                      builder: (_, child) => Transform.scale(
                        scale: _sheetScale.value,
                        child: Opacity(opacity: _sheetFade.value, child: child),
                      ),
                      child: _FullLetterSheet(onClose: _closeSheet, onContinue: _goToLogin),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _decorativeHearts() => _decorativeHeartsList;
}

// ── Envelope components ────────────────────────────────────────────────────

class _EnvelopeBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size(300, 210), painter: _BodyPainter());
}

class _BodyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width; final h = size.height;
    final p = Paint()..style = PaintingStyle.fill;
    canvas.drawPath(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), const Radius.circular(8))),
        Paint()..color = Colors.black.withOpacity(0.08)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    p.color = const Color(0xFFEEE8E0);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), const Radius.circular(8)), p);
    p.color = const Color(0xFFE4DDD4);
    canvas.drawPath(Path()..moveTo(0,0)..lineTo(w/2,h/2+10)..lineTo(0,h)..close(), p);
    p.color = const Color(0xFFDDD6CD);
    canvas.drawPath(Path()..moveTo(w,0)..lineTo(w/2,h/2+10)..lineTo(w,h)..close(), p);
    p.color = const Color(0xFFE8E2DA);
    canvas.drawPath(Path()..moveTo(0,h)..lineTo(w/2,h/2+10)..lineTo(w,h)..close(), p);
  }
  @override bool shouldRepaint(_) => false;
}

class _EnvelopeFlap extends StatelessWidget {
  final double angle;
  const _EnvelopeFlap({required this.angle});
  @override
  Widget build(BuildContext context) => Transform(
    alignment: Alignment.topCenter,
    transform: Matrix4.identity()..setEntry(3,2,0.001)..rotateX(angle),
    child: ClipPath(
      clipper: _FlapClipper(),
      child: Container(width: 300, height: 160,
        color: angle > math.pi/2 ? const Color(0xFFD9D2C8) : const Color(0xFFE8E2DA)),
    ),
  );
}

class _FlapClipper extends CustomClipper<Path> {
  @override Path getClip(Size s) => Path()..moveTo(0,0)..lineTo(s.width/2,s.height)..lineTo(s.width,0)..close();
  @override bool shouldReclip(_) => false;
}

class _SealButton extends StatelessWidget {
  final VoidCallback onTap;
  const _SealButton({required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 64, height: 64,
      decoration: BoxDecoration(color: const Color(0xFFC97A7A), shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: const Color(0xFF8B3A3A).withOpacity(0.3), blurRadius: 12, offset: const Offset(0,4))]),
      child: const Center(child: Text('OPEN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 1.2))),
    ),
  );
}

class _LetterPeek extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    height: 100,
    decoration: BoxDecoration(color: const Color(0xFFFFFDF9), borderRadius: BorderRadius.circular(6),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0,-4))]),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _line(0.7), const SizedBox(height: 8), _line(0.5), const SizedBox(height: 8), _line(0.85),
      ]),
    ),
  );
  Widget _line(double w) => FractionallySizedBox(widthFactor: w,
    child: Container(height: 7, decoration: BoxDecoration(color: const Color(0xFFE0D8D0), borderRadius: BorderRadius.circular(4))));
}

class _FullLetterSheet extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback onContinue;
  const _FullLetterSheet({required this.onClose, required this.onContinue});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () {},
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
      decoration: BoxDecoration(color: const Color(0xFFFFFDF8), borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 40, offset: const Offset(0,16))]),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 32, height: 32,
            decoration: const BoxDecoration(color: Color(0xFFF4C2C2), shape: BoxShape.circle),
            child: const Icon(Icons.favorite, size: 16, color: Color(0xFF8B3A3A))),
          const SizedBox(width: 12),
          const Text('A note for you', style: TextStyle(fontFamily: 'Georgia', fontSize: 13, color: Color(0xFF9E8880), fontStyle: FontStyle.italic)),
          const Spacer(),
          GestureDetector(onTap: onClose, child: Icon(Icons.close, size: 20, color: const Color(0xFF9E8880).withOpacity(0.6))),
        ]),
        const SizedBox(height: 20),
        _divider(),
        const SizedBox(height: 20),
        const Text('This is for my Ammu… ', style: TextStyle(fontFamily: 'Georgia', fontSize: 22, fontWeight: FontWeight.w700, fontStyle: FontStyle.italic, color: Color(0xFF4A2E2E))),
        const SizedBox(height: 16),
        const Text('I can’t fully express it, but you are my whole world and the one I always keep first in my life; no matter how much we fight, in the end it’s only you I need, and I never want to see you sad—thank you for always handling me with so much care. ',
            style: TextStyle(fontSize: 15, height: 1.75, color: Color(0xFF5C4040))),
        const SizedBox(height: 14),
        const Text('What I truly want is to keep making memories with you, to spend more time together, and to hold on to every moment we share because they mean everything to me. That’s why I created this little gallery just for us to keep our memories safe forever—and if you want access, just hug me and say “I love you” three times. 💛',
            style: TextStyle(fontSize: 15, height: 1.75, color: Color(0xFF5C4040))),
        const SizedBox(height: 14),
        const Text('Always and forever,', style: TextStyle(fontFamily: 'Georgia', fontSize: 15, fontStyle: FontStyle.italic, color: Color(0xFF9E8880))),
        const SizedBox(height: 4),
        const Text('Your little brother, Jeno ♡', style: TextStyle(fontFamily: 'Georgia', fontSize: 20, fontWeight: FontWeight.w700, fontStyle: FontStyle.italic, color: Color(0xFFB5294E))),
        const SizedBox(height: 24),
        _divider(),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity, height: 54,
          child: ElevatedButton(
            onPressed: onContinue,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB5294E), elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50))),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('CONTINUE', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.8, color: Colors.white)),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
            ]),
          ),
        ),
      ]),
    ),
  );

  Widget _divider() => Container(height: 1,
    decoration: const BoxDecoration(gradient: LinearGradient(
      colors: [Colors.transparent, Color(0xFFE0D0CC), Colors.transparent])));
}