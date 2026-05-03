import 'package:flutter/material.dart';
import 'package:bubble/data/auth.dart';
import 'home_shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  String _pinInput = '';
  String? _pinError;
  String? _generalError;

  late AnimationController _cardController;
  late AnimationController _contentController;
  late Animation<Offset> _cardSlide;
  late Animation<double> _cardFade;
  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;

  static const List<String> digits = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0'];
  
  static const List<Widget> _decorativeHeartsList = [
    Positioned(top: 40, left: 30, child: Icon(Icons.favorite, size: 22, color: Color.fromARGB(64, 232, 121, 154))),
    Positioned(top: 120, right: 20, child: Icon(Icons.favorite, size: 14, color: Color.fromARGB(46, 212, 165, 201))),
    Positioned(bottom: 80, left: 20, child: Icon(Icons.favorite, size: 18, color: Color.fromARGB(51, 232, 164, 181))),
    Positioned(bottom: 160, right: 35, child: Icon(Icons.favorite, size: 26, color: Color.fromARGB(38, 208, 202, 238))),
  ];

  @override
  void initState() {
    super.initState();
    _cardController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOutCubic));
    _cardFade = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOut));

    _contentController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _contentFade = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _contentController, curve: Curves.easeOut));
    _contentSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _contentController, curve: Curves.easeOut));

    _cardController.forward();
    Future.delayed(const Duration(milliseconds: 300), () { if (mounted) _contentController.forward(); });
  }

  @override
  void dispose() {
    _cardController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  bool _validate() {
    String? err;
    if (_pinInput.length != 4) err = 'Please enter a 4-digit PIN';
    setState(() { _pinError = err; _generalError = null; });
    return err == null;
  }

  Future<void> _handleLogin() async {
    if (!_validate()) return;
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    final valid = Auth.validatePin(_pinInput);
    if (valid) {
      // ── Save session so the envelope/login is never shown again ────────────
      await Auth.saveSession();

      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => const HomeShell(),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      ));
    } else {
      setState(() {
        _generalError = 'Incorrect PIN. Try again ♡';
      });
    }
  }

  void _addDigit(String digit) {
    if (_pinInput.length < 4) {
      setState(() {
        _pinInput += digit;
        _pinError = null;
        _generalError = null;
      });
      if (_pinInput.length == 4) {
        Future.delayed(const Duration(milliseconds: 300), _handleLogin);
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFFFDE8E8), Color(0xFFF9F0F0), Color(0xFFEDE8F5)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(children: [
            _decorativeHearts(),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
                child: SlideTransition(
                  position: _cardSlide,
                  child: FadeTransition(opacity: _cardFade, child: _buildCard()),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _decorativeHearts() => Stack(children: _decorativeHeartsList);

  Widget _buildCard() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 400),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: const Color(0xFFB5294E).withOpacity(0.08), blurRadius: 40, offset: const Offset(0, 16)),
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 4)),
        ],
      ),
      child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
        // Tape
        Positioned(top: -8, right: 60,
          child: Transform.rotate(angle: -0.05,
            child: Container(width: 52, height: 22,
              decoration: BoxDecoration(color: const Color(0xFFD0CAEE).withOpacity(0.75), borderRadius: BorderRadius.circular(4))))),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 52, 28, 36),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 8),
            FadeTransition(opacity: _contentFade, child: SlideTransition(position: _contentSlide,
              child: const Text('Our Little\nBubble', textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Georgia', fontSize: 38, fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic, color: Color(0xFF7A1E3A), height: 1.15, letterSpacing: -0.5)))),
            const SizedBox(height: 10),
            FadeTransition(opacity: _contentFade, child: SlideTransition(position: _contentSlide,
              child: Text('Enter your 4-digit PIN to unlock\nour safe space.', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: const Color(0xFF2D2D2D).withOpacity(0.55), height: 1.55)))),
            const SizedBox(height: 28),
            // PIN Display
            FadeTransition(opacity: _contentFade, child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pinInput.length ? const Color(0xFFB5294E) : const Color(0xFFF0F0F0),
                    border: Border.all(
                      color: i < _pinInput.length ? const Color(0xFFB5294E) : const Color(0xFFE0E0E0),
                      width: 2,
                    ),
                  ),
                  child: i < _pinInput.length
                      ? const Center(child: Text('•', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600)))
                      : null,
                ),
              )),
            )),
            const SizedBox(height: 8),
            if (_pinError != null)
              Padding(padding: const EdgeInsets.only(top: 8),
                child: Text(_pinError!, style: const TextStyle(fontSize: 12, color: Color(0xFFB5294E), fontWeight: FontWeight.w500))),
            // General error
            if (_generalError != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(color: const Color(0xFFB5294E).withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                child: Text(_generalError!, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: Color(0xFFB5294E), fontWeight: FontWeight.w500)),
              ),
            ],
            const SizedBox(height: 24),
            // PIN Pad
            FadeTransition(opacity: _contentFade, child: _buildPinPad()),
          ]),
        ),
        // Heart badge
        Positioned(top: -28, child: Container(width: 60, height: 60,
          decoration: BoxDecoration(color: const Color(0xFFF4A7B9), shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: const Color(0xFFB5294E).withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6))]),
          child: const Icon(Icons.favorite, color: Color(0xFF6B1A2E), size: 28))),
      ]),
    );
  }

  Widget _buildPinPad() {
    return Column(
      children: [
        for (int row = 0; row < 4; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (int col = 0; col < 3; col++)
                  if (row * 3 + col < digits.length)
                    _buildPinButton(digits[row * 3 + col])
                  else
                    const SizedBox(width: 60, height: 60),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPinButton(String digit) {
    if (digit.isEmpty) {
      // Backspace button
      return RepaintBoundary(
        child: GestureDetector(
          onTap: _pinInput.isNotEmpty ? () {
            setState(() {
              _pinInput = _pinInput.substring(0, _pinInput.length - 1);
              _pinError = null;
            });
          } : null,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _pinInput.isEmpty ? const Color(0xFFF5F5F5) : const Color(0xFFFFEBEE),
              border: Border.all(
                color: _pinInput.isEmpty ? const Color(0xFFE5E5E5) : const Color(0xFFEFC2CC),
                width: 1.5,
              ),
            ),
            child: Icon(Icons.backspace_outlined, size: 20, color: _pinInput.isEmpty ? const Color(0xFFCCCCCC) : const Color(0xFFB5294E)),
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: GestureDetector(
        onTap: () => _addDigit(digit),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFF9F9F9),
            border: Border.all(color: const Color(0xFFE8E8E8), width: 1.5),
          ),
          child: Center(
            child: Text(digit, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xFF2D2D2D))),
          ),
        ),
      ),
    );
  }
}