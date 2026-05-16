import 'package:flutter/material.dart';

// ── Replace these with your actual image asset paths or network URLs ────────
// To use local assets:
// 1. Add images to assets/ folder
// 2. Register in pubspec.yaml under flutter: assets:
// 3. Change isNetwork to false and use AssetImage or Image.asset

const _myImageUrl = 'assets/Jeno.jpg';
const _sisterImageUrl = 'assets/Jeni.jpg';
const _myName = 'Jeno';         // 👈 Replace
const _sisterName = "Jenii"; // 👈 Replace
const _relationshipStart = 'April 14, 2020'; // 👈 Replace

class UsPage extends StatelessWidget {
  const UsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3EF),
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: _buildHeader()),
        SliverToBoxAdapter(child: _buildProfiles()),
        SliverToBoxAdapter(child: _buildGuidelines()),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ]),
    );
  }

  Widget _buildHeader() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Column(children: [
          // Title
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFB5294E).withOpacity(0.08),
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: const Color(0xFFB5294E).withOpacity(0.2)),
            ),
            child: const Text('♡ Our Little Space ♡',
              style: TextStyle(fontFamily: 'Georgia', fontSize: 13, fontStyle: FontStyle.italic,
                color: Color(0xFFB5294E), fontWeight: FontWeight.w600, letterSpacing: 0.5)),
          ),
          const SizedBox(height: 16),
          const Text('About Us',
            style: TextStyle(fontFamily: 'Georgia', fontSize: 30, fontWeight: FontWeight.w700,
              color: Color(0xFF2D2D2D))),
          const SizedBox(height: 8),
          Text('This little bubble is ours — a private space\nfor all our favourite moments.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: const Color(0xFF2D2D2D).withOpacity(0.5), height: 1.6)),
          const SizedBox(height: 24),
          // Relationship milestones
          _MilestoneBanner(),
        ]),
      ),
    );
  }

  Widget _buildProfiles() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
      child: Row(children: [
        Expanded(child: _ProfileCard(
          name: _myName,
          role: 'The one who ♡',
          imageUrl: _myImageUrl,
          color: const Color.fromARGB(255, 92, 133, 169),
        )),
        const SizedBox(width: 16),
        Expanded(child: _ProfileCard(
          name: _sisterName,
          role: 'The best sister',
          imageUrl: _sisterImageUrl,
          color: Color.fromARGB(255, 135, 110, 168),
        )),
      ]),
    );
  }

  Widget _buildGuidelines() {
    const guidelines = [
      _Guideline(emoji: '💕', title: 'No deleting memories', body: 'Every moment we add here stays forever. This is our archive of love.'),
      _Guideline(emoji: '🔒', title: 'Private & just ours', body: 'This app is only for us. Keep the login safe and our bubble cosy.'),
      _Guideline(emoji: '📸', title: 'Add as many photos as you like', body: 'The more we add, the richer our scrapbook gets. No limits on love.'),
      _Guideline(emoji: '🎵', title: 'Quotes & lyrics welcome', body: 'Drop in lyrics, quotes, or little notes that remind you of us.'),
      _Guideline(emoji: '🌸', title: 'Keep it sweet', body: 'This is our safe space — fill it with joy, silliness, and sweetness.'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Our Guidelines',
          style: TextStyle(fontFamily: 'Georgia', fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF2D2D2D))),
        const SizedBox(height: 4),
        Text('Rules of our little bubble ♡',
          style: TextStyle(fontSize: 13, color: const Color(0xFF2D2D2D).withOpacity(0.45))),
        const SizedBox(height: 18),
        ...guidelines.map((g) => _GuidelineCard(guideline: g)).toList(),
      ]),
    );
  }
}

// ── Milestone banner ───────────────────────────────────────────────────────

class _MilestoneBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final start = DateTime(2020, 4, 14); // Adjust to match _relationshipStart
    final diff = now.difference(start);
    final days = diff.inDays;
    final months = (days / 30.44).floor();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color.fromARGB(255, 92, 133, 169), Color.fromARGB(255, 135, 110, 168)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: const Color(0xFFB5294E).withOpacity(0.15), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        _MiniStat(label: 'Days together', value: '$days'),
        _divider(),
        _MiniStat(label: 'Months', value: '$months'),
        _divider(),
        _MiniStat(label: 'Since', value: _relationshipStart.split(',')[0]),
      ]),
    );
  }

  Widget _divider() => Container(width: 1, height: 36, color: Colors.white.withOpacity(0.4));
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: const TextStyle(fontFamily: 'Georgia', fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
    const SizedBox(height: 2),
    Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.85))),
  ]);
}

// ── Profile card ───────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  final String name;
  final String role;
  final String imageUrl;
  final Color color;
  const _ProfileCard({required this.name, required this.role, required this.imageUrl, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(children: [
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 3),
            boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: ClipOval(child: imageUrl.startsWith('assets/')
            ? Image.asset(imageUrl, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: color.withOpacity(0.3),
                  child: Icon(Icons.person_rounded, size: 40, color: color)))
            : Image.network(imageUrl, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: color.withOpacity(0.3),
                  child: Icon(Icons.person_rounded, size: 40, color: color)))),
        ),
        const SizedBox(height: 12),
        Text(name, style: const TextStyle(fontFamily: 'Georgia', fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF2D2D2D))),
        const SizedBox(height: 4),
        Text(role, style: TextStyle(fontSize: 12, color: const Color(0xFF2D2D2D).withOpacity(0.5))),
        const SizedBox(height: 10),
        Container(
          width: 40, height: 4,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
      ]),
    );
  }
}

// ── Guideline card ─────────────────────────────────────────────────────────

class _Guideline {
  final String emoji;
  final String title;
  final String body;
  const _Guideline({required this.emoji, required this.title, required this.body});
}

class _GuidelineCard extends StatelessWidget {
  final _Guideline guideline;
  const _GuidelineCard({required this.guideline});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(guideline.emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(guideline.title,
            style: const TextStyle(fontFamily: 'Georgia', fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF2D2D2D))),
          const SizedBox(height: 4),
          Text(guideline.body,
            style: TextStyle(fontSize: 13, height: 1.5, color: const Color(0xFF2D2D2D).withOpacity(0.55))),
        ])),
      ]),
    );
  }
}