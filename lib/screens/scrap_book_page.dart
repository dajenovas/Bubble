import 'package:flutter/material.dart';
import 'package:bubble/data/photo_store.dart';
import 'package:bubble/screens/gallery_page.dart'; // reuse buildMemoryImage
import 'dart:math' as math;
import 'dart:async';
import 'package:image_picker/image_picker.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ScrapbookPage extends StatefulWidget {
  const ScrapbookPage({super.key});

  @override
  State<ScrapbookPage> createState() => _ScrapbookPageState();
}

class _ScrapbookPageState extends State<ScrapbookPage> {
  final _store = PhotoStore.instance;
  final _picker = ImagePicker();
  late Timer _refreshTimer;
  bool _isRefreshing = false;
  final _connectivity = Connectivity();

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreUpdate);
    
    // Auto-refresh every 5 seconds, but only on WiFi
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        _refreshOnWiFiOnly();
      }
    });
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreUpdate);
    _refreshTimer.cancel();
    super.dispose();
  }

  void _onStoreUpdate() => setState(() {});

  Future<void> _refreshOnWiFiOnly() async {
    if (!_isRefreshing && mounted) {
      try {
        final connectivityResult = await _connectivity.checkConnectivity();
        
        // Only refresh if connected to WiFi
        if (connectivityResult == ConnectivityResult.wifi) {
          _isRefreshing = true;
          await _store.refresh();
          _isRefreshing = false;

        }
      } catch (e) {

      }
    }
  }

  Future<void> _refreshData() async {
    if (!_isRefreshing && mounted) {
      _isRefreshing = true;
      await _store.refresh();
      _isRefreshing = false;
    }
  }

  Future<void> _addItem() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _AddSheet(),
    );
    if (!mounted || result == null) return;

    if (result == 'photo') {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null || !mounted) return;
      await _showCaptionDialog(file.path);
    } else if (result == 'quote') {
      await _showQuoteDialog();
    }
  }

  Future<void> _showCaptionDialog(String path) async {
    final captionCtrl = TextEditingController();
    String selectedCat = 'all';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, ss) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                backgroundColor: const Color(0xFFFFF9F7),
                title: const Text('Add a caption 💬',
                    style: TextStyle(
                        fontFamily: 'Georgia',
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF4A2E2E))),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: captionCtrl,
                      decoration: _fieldDecor('e.g. Best day ever 🌸')),
                  const SizedBox(height: 14),
                  const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Category',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: Color(0xFF4A2E2E)))),
                  const SizedBox(height: 8),
                  Wrap(
                      spacing: 8,
                      children: _store.categories.map((cat) {
                        final sel = selectedCat == cat;
                        return GestureDetector(
                          onTap: () => ss(() => selectedCat = cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: sel
                                  ? const Color(0xFFB5294E)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(
                                  color: sel
                                      ? const Color(0xFFB5294E)
                                      : const Color(0xFFCCC0BC)),
                            ),
                            child: Text(
                                cat[0].toUpperCase() + cat.substring(1),
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: sel
                                        ? Colors.white
                                        : const Color(0xFF5C4040))),
                          ),
                        );
                      }).toList()),
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Skip',
                          style: TextStyle(color: Color(0xFF9E8880)))),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB5294E),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Add',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              )),
    );

    final rng = math.Random();
    final rotations = [-0.08, -0.05, 0.04, 0.07, -0.03, 0.06];
    final alignmentChoice = rng.nextInt(3); // 0=left, 1=center, 2=right
    final bool alignRight = alignmentChoice == 2;
    final double rotation = alignmentChoice == 1 
        ? 0.0 
        : rotations[rng.nextInt(rotations.length)];
    
    await _store.addItem(PhotoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: ScrapItemType.polaroid,
      imagePath: path,
      isNetworkImage: false,
      caption:
          captionCtrl.text.trim().isEmpty ? null : captionCtrl.text.trim(),
      rotation: rotation,
      alignRight: alignRight,
      category: selectedCat,
    ));
  }

  Future<void> _showQuoteDialog() async {
    final songCtrl = TextEditingController();
    final quoteCtrl = TextEditingController();
    final attribCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFFFF9F7),
        title: const Text('Add a quote 🎵',
            style: TextStyle(
                fontFamily: 'Georgia',
                fontStyle: FontStyle.italic,
                color: Color(0xFF4A2E2E))),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: songCtrl,
              decoration: _fieldDecor('Song / title name')),
          const SizedBox(height: 10),
          TextField(
              controller: quoteCtrl,
              maxLines: 2,
              decoration: _fieldDecor('"Your lyric or quote…"')),
          const SizedBox(height: 10),
          TextField(
              controller: attribCtrl,
              decoration: _fieldDecor('- Attributed to')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel',
                  style: TextStyle(color: Color(0xFF9E8880)))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB5294E),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (quoteCtrl.text.trim().isEmpty) return;
    final rng = math.Random();
    final alignmentChoice = rng.nextInt(3); // 0=left, 1=center, 2=right
    final bool alignRight = alignmentChoice == 2;
    final double rotation = alignmentChoice == 1 
        ? 0.0 
        : [-0.04, 0.03, -0.02][rng.nextInt(3)];
    
    await _store.addItem(PhotoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: ScrapItemType.quote,
      songTitle: songCtrl.text.trim().isEmpty
          ? 'Our Song 🎵'
          : songCtrl.text.trim(),
      quoteText: '"${quoteCtrl.text.trim()}"',
      quoteAttrib: attribCtrl.text.trim().isEmpty
          ? null
          : '- ${attribCtrl.text.trim()}',
      rotation: rotation,
      alignRight: alignRight,
      category: 'all',
    ));
  }

  InputDecoration _fieldDecor(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
            color: const Color(0xFF9E8880).withOpacity(0.6), fontSize: 13),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0D0CC))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFB5294E))),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3EF),
      body: Column(children: [
        _TopBar(onAdd: _addItem),
        Expanded(
          child: _store.items.isEmpty
              ? const Center(
                  child: Text('No memories yet.\nTap + to add your first! 💕',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 16,
                          color: Color(0xFF9E8880),
                          height: 1.6)))
              : RefreshIndicator(
                  onRefresh: _refreshData,
                  color: const Color(0xFFB5294E),
                  backgroundColor: Colors.white,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(0, 16, 0, 32),
                    child: Column(
                        children: _store.items.reversed.toList().map((item) {
                      return _AnimatedEntry(child: _buildItemWidget(item));
                    }).toList()),
                  ),
                ),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        heroTag: 'scrapbook_fab',
        onPressed: _addItem,
        backgroundColor: const Color(0xFFB5294E),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildItemWidget(PhotoItem item) {
    final screenW = MediaQuery.of(context).size.width;
    switch (item.type) {
      case ScrapItemType.polaroid:
        return _PolaroidCard(item: item, screenW: screenW);
      case ScrapItemType.quote:
        return _QuoteCard(item: item, screenW: screenW);
      case ScrapItemType.sticker:
        return _StickerBadge(item: item, screenW: screenW);
    }
  }
}

// ── Top bar ────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final VoidCallback onAdd;
  const _TopBar({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(children: [
          const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFE8D5D5),
              backgroundImage:
                  AssetImage('assets/icon.png')),
          const Spacer(),
          const Text('Love Scrapbook',
              style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFFB5294E))),
          const Spacer(),
          GestureDetector(
              onTap: onAdd,
              child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                      color: Color(0xFFF4C2C2), shape: BoxShape.circle),
                  child: const Icon(Icons.add,
                      color: Color(0xFFB5294E), size: 20))),
        ]),
      ),
    );
  }
}

// ── Animated entry ─────────────────────────────────────────────────────────

class _AnimatedEntry extends StatefulWidget {
  final Widget child;
  const _AnimatedEntry({required this.child});
  @override
  State<_AnimatedEntry> createState() => _AnimatedEntryState();
}

class _AnimatedEntryState extends State<_AnimatedEntry>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _slide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child));
}

// ── Add bottom sheet ───────────────────────────────────────────────────────

class _AddSheet extends StatelessWidget {
  const _AddSheet();
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      decoration: BoxDecoration(
          color: const Color(0xFFFFF9F7),
          borderRadius: BorderRadius.circular(24)),
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: const Color(0xFFE0D0CC),
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        const Text('Add to our scrapbook',
            style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic,
                color: Color(0xFF4A2E2E))),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(
              child: _SheetOption(
                  icon: Icons.photo_library_rounded,
                  label: 'Photo',
                  subtitle: 'Add a memory',
                  color: const Color(0xFFB5294E),
                  onTap: () => Navigator.pop(context, 'photo'))),
          const SizedBox(width: 14),
          Expanded(
              child: _SheetOption(
                  icon: Icons.music_note_rounded,
                  label: 'Quote',
                  subtitle: 'A lyric or note',
                  color: const Color(0xFF7A4A9A),
                  onTap: () => Navigator.pop(context, 'quote'))),
        ]),
      ]),
    );
  }
}

class _SheetOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _SheetOption(
      {required this.icon,
      required this.label,
      required this.subtitle,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.2))),
          child: Column(children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 10),
            Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: color, fontSize: 15)),
            const SizedBox(height: 4),
            Text(subtitle,
                style:
                    TextStyle(fontSize: 11, color: color.withOpacity(0.6))),
          ]),
        ),
      );
}

// ── Polaroid card ──────────────────────────────────────────────────────────

class _PolaroidCard extends StatelessWidget {
  final PhotoItem item;
  final double screenW;
  const _PolaroidCard({required this.item, required this.screenW});

  @override
  Widget build(BuildContext context) {
    final cardW = screenW * 0.52;
    
    // Determine alignment based on rotation and alignRight
    AlignmentGeometry align;
    EdgeInsets margin;
    
    if (item.alignRight) {
      align = Alignment.centerRight;
      margin = EdgeInsets.only(
          right: 12, left: screenW * 0.1, top: 8, bottom: 8);
    } else if (item.rotation.abs() > 0.05) {
      // If there's significant rotation, align left
      align = Alignment.centerLeft;
      margin = EdgeInsets.only(
          left: 12, right: screenW * 0.1, top: 8, bottom: 8);
    } else {
      // Center alignment for minimal rotation
      align = Alignment.center;
      margin = EdgeInsets.symmetric(horizontal: 12, vertical: 8);
    }

    return Align(
      alignment: align,
      child: Padding(
        padding: margin,
        child: Transform.rotate(
          angle: item.rotation,
          child: Container(
            width: cardW,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.13),
                      blurRadius: 14,
                      offset: const Offset(2, 6))
                ]),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Stack(children: [
                // ── Image ─────────────────────────────────────────────────
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(4)),
                  child: buildMemoryImage(
                    item.displayUrl,
                    width: cardW,
                    height: cardW * 0.75,
                  ),
                ),
                // Tape
                Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                        child: Container(
                            width: 48,
                            height: 14,
                            decoration: BoxDecoration(
                                color: const Color(0xFFF4B8C8).withOpacity(0.65),
                                borderRadius: BorderRadius.circular(2))))),
                // Tag
                if (item.tag != null)
                  Positioned(
                      top: 20,
                      left: 8,
                      child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                              color: const Color(0xFFB5294E),
                              borderRadius: BorderRadius.circular(6)),
                          child: Text(item.tag!,
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)))),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                child: Text(item.caption ?? '',
                    style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2D2D2D))),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Quote card ─────────────────────────────────────────────────────────────

class _QuoteCard extends StatelessWidget {
  final PhotoItem item;
  final double screenW;
  const _QuoteCard({required this.item, required this.screenW});

  @override
  Widget build(BuildContext context) {
    final cardW = screenW * 0.62;
    final align =
        item.alignRight ? Alignment.centerRight : Alignment.centerLeft;
    final margin = item.alignRight
        ? const EdgeInsets.only(right: 20, left: 40, top: 12, bottom: 12)
        : const EdgeInsets.only(left: 20, right: 40, top: 12, bottom: 12);

    return Align(
      alignment: align,
      child: Padding(
        padding: margin,
        child: Transform.rotate(
          angle: item.rotation,
          child: Container(
            width: cardW,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
                color: const Color(0xFFE8E0F0),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(2, 4))
                ]),
            child: Stack(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.songTitle ?? 'Our Song 🎵',
                    style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF4A3A6A))),
                const SizedBox(height: 8),
                Text(item.quoteText ?? '',
                    style: const TextStyle(
                        fontSize: 13, height: 1.5, color: Color(0xFF5A4A7A))),
                if (item.quoteAttrib != null) ...[
                  const SizedBox(height: 6),
                  Text(item.quoteAttrib!,
                      style: TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: const Color(0xFF5A4A7A).withOpacity(0.7))),
                ],
              ]),
              const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(Icons.favorite,
                      color: Color(0xFFB5294E), size: 18)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Sticker badge ──────────────────────────────────────────────────────────

class _StickerBadge extends StatelessWidget {
  final PhotoItem item;
  final double screenW;
  const _StickerBadge({required this.item, required this.screenW});

  @override
  Widget build(BuildContext context) {
    final align =
        item.alignRight ? Alignment.centerRight : Alignment.centerLeft;
    final margin = item.alignRight
        ? const EdgeInsets.only(right: 24, top: 8, bottom: 4)
        : const EdgeInsets.only(left: 24, top: 8, bottom: 4);

    return Align(
      alignment: align,
      child: Padding(
        padding: margin,
        child: Transform.rotate(
          angle: item.rotation,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
                color: const Color(0xFFF4B8C8),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(1, 3))
                ]),
            child: Text(item.stickerText ?? '',
                style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF8B3A3A),
                    letterSpacing: 1.5)),
          ),
        ),
      ),
    );
  }
}