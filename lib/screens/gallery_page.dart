import 'package:flutter/material.dart';
import 'package:bubble/data/photo_store.dart';
import 'dart:io';
import 'dart:async';
import 'package:image_picker/image_picker.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:math' as math;

// ── Helper: renders asset / local file / network URL ──────────────────────

Widget buildMemoryImage(String? url, {BoxFit fit = BoxFit.cover, double? width, double? height}) {
  debugPrint('🖼️ buildMemoryImage called with: $url');
  
  if (url == null) {
    debugPrint('⚠️ URL is null');
    return Container(
      color: const Color(0xFFEEE8E0),
      child: const Icon(Icons.image_outlined, color: Color(0xFFB5294E)),
    );
  }
  if (url.startsWith('http')) {
    debugPrint('🌐 Loading network image: $url');
    return Image.network(
      url,
      fit: fit,
      width: width,
      height: height,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : Container(
              color: const Color(0xFFEEE8E0),
              child: const Center(
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Color(0xFFB5294E)),
              ),
            ),
      errorBuilder: (_, __, ___) {
        debugPrint('❌ Failed to load network image: $url');
        return Container(
          color: const Color(0xFFEEE8E0),
          child: const Icon(Icons.broken_image_outlined, color: Color(0xFFB5294E)),
        );
      },
    );
  }
  if (url.startsWith('assets/')) {
    debugPrint('📦 Loading asset image: $url');
    return Image.asset(url, fit: fit, width: width, height: height,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFFEEE8E0),
          child: const Icon(Icons.image_outlined, color: Color(0xFFB5294E)),
        ));
  }
  debugPrint('💾 Loading local file: $url');
  return Image.file(File(url), fit: fit, width: width, height: height,
      errorBuilder: (_, __, ___) => Container(
        color: const Color(0xFFEEE8E0),
        child: const Icon(Icons.image_outlined, color: Color(0xFFB5294E)),
      ));
}

// ── Page ──────────────────────────────────────────────────────────────────

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final _store = PhotoStore.instance;
  String _selectedCat = 'all';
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
          debugPrint('📶 WiFi auto-refresh completed');
        }
      } catch (e) {
        debugPrint('Connectivity check error: $e');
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

  Future<void> _showPhotoOverlay(PhotoItem photo) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => _PhotoOverlay(photo: photo, store: _store),
      transitionBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
    );
  }

  List<PhotoItem> get _filtered {
    final photosOnly =
        _store.items.where((p) => p.type == ScrapItemType.polaroid).toList();
    if (_selectedCat == 'all') return photosOnly;
    return photosOnly.where((p) => p.category == _selectedCat).toList();
  }

  Future<void> _addPhoto() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null || !mounted) return;
    await _showAddDialog(file.path);
  }

  Future<void> _showAddDialog(String path) async {
    final captionCtrl = TextEditingController();
    String selectedCat = 'all';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, ss) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                backgroundColor: const Color(0xFFFFF9F7),
                title: const Text('Add photo 📸',
                    style: TextStyle(
                        fontFamily: 'Georgia',
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF4A2E2E))),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  // Preview (always local at this stage)
                  ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(File(path),
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover)),
                  const SizedBox(height: 14),
                  TextField(
                      controller: captionCtrl,
                      decoration: InputDecoration(
                        hintText: 'Caption (optional)',
                        hintStyle: TextStyle(
                            color: const Color(0xFF9E8880).withOpacity(0.6),
                            fontSize: 13),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFFE0D0CC))),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFFB5294E))),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                      )),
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
                      runSpacing: 6,
                      children:
                          ['all', 'dates', 'selfies', 'cuddles'].map((cat) {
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
                      child: const Text('Cancel',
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
    await _store.addItem(PhotoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: ScrapItemType.polaroid,
      imagePath: path,
      isNetworkImage: false,
      caption:
          captionCtrl.text.trim().isEmpty ? null : captionCtrl.text.trim(),
      rotation: rotations[rng.nextInt(rotations.length)],
      alignRight: rng.nextBool(),
      category: selectedCat,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F3),
      body: SafeArea(
        child: Column(children: [
          _AppBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshData,
              color: const Color(0xFFB5294E),
              backgroundColor: Colors.white,
              child: CustomScrollView(slivers: [
                SliverToBoxAdapter(child: _Header()),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _ChipDelegate(
                    selected: _selectedCat,
                    onSelect: (c) => setState(() => _selectedCat = c),
                  ),
                ),
                if (_filtered.isEmpty)
                  SliverFillRemaining(
                      child: Center(
                          child: Text('No photos here yet.\nTap 📷 to add one!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 16,
                                  color: const Color(0xFF9E8880),
                                height: 1.6))))
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1),
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _PhotoCard(
                        photo: _filtered[i],
                        onLike: () =>
                            _store.incrementLike(_filtered[i].id),
                        onTap: () => _showPhotoOverlay(_filtered[i]),
                      ),
                      childCount: _filtered.length,
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'gallery_fab',
        onPressed: _addPhoto,
        backgroundColor: const Color(0xFFB5294E),
        child: const Icon(Icons.camera_alt_rounded, color: Colors.white),
      ),
    );
  }
}

// ── App bar ────────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(children: [
          const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFE8D5D5),
              backgroundImage:
                  NetworkImage('https://picsum.photos/seed/avatar1/80/80')),
          const Spacer(),
          const Text('Our Little Bubble',
              style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFFB5294E))),
          const Spacer(),
          const Icon(Icons.favorite, color: Color(0xFFB5294E), size: 22),
        ]),
      );
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
        child: Column(children: [
          const Text('All Our Photos',
              style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D2D2D))),
          const SizedBox(height: 6),
          Text('Every silly, sweet, and cringy moment.',
              style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xFF2D2D2D).withOpacity(0.5))),
          const SizedBox(height: 4),
        ]),
      );
}

// ── Chip header ────────────────────────────────────────────────────────────

class _ChipDelegate extends SliverPersistentHeaderDelegate {
  final String selected;
  final void Function(String) onSelect;
  _ChipDelegate({required this.selected, required this.onSelect});

  @override
  double get minExtent => 56;
  @override
  double get maxExtent => 56;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: const Color(0xFFFAF5F3),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: ['all', 'dates', 'selfies', 'cuddles'].map((cat) {
            final isSelected = cat == selected;
            final label = cat[0].toUpperCase() + cat.substring(1);
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => onSelect(cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFB5294E)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                        color: isSelected
                            ? const Color(0xFFB5294E)
                            : const Color(0xFFCCC0BC),
                        width: 1.2),
                  ),
                  child: Text(label,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF5C4040))),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_ChipDelegate old) => old.selected != selected;
}

// ── Photo card ─────────────────────────────────────────────────────────────

class _PhotoCard extends StatelessWidget {
  final PhotoItem photo;
  final VoidCallback onLike;
  final VoidCallback onTap;
  const _PhotoCard(
      {required this.photo, required this.onLike, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(fit: StackFit.expand, children: [
            // ── Image (asset / local file / network URL) ──────────────────
            buildMemoryImage(photo.displayUrl),

            // Gradient overlay
            Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 48,
                child: DecoratedBox(
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                      Colors.black.withOpacity(0.35),
                      Colors.transparent
                    ])))),

            // Tag
            if (photo.tag != null)
              Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: const Color(0xFFB5294E),
                          borderRadius: BorderRadius.circular(6)),
                      child: Text(photo.tag!,
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)))),
          ]),
        ),
      );
}

// ── Photo overlay modal ────────────────────────────────────────────────────

class _PhotoOverlay extends StatefulWidget {
  final PhotoItem photo;
  final PhotoStore store;
  const _PhotoOverlay({required this.photo, required this.store});

  @override
  State<_PhotoOverlay> createState() => _PhotoOverlayState();
}

class _PhotoOverlayState extends State<_PhotoOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Scaffold(
        backgroundColor: Colors.black87,
        body: SlideTransition(
          position: Tween<Offset>(
                  begin: const Offset(0, 1), end: Offset.zero)
              .animate(CurvedAnimation(
                  parent: _anim, curve: Curves.easeOutCubic)),
          child: Column(children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 16),
                child: Row(children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 22),
                    ),
                  ),
                  const Spacer(),
                  const Text('Our Memory',
                      style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontStyle: FontStyle.italic)),
                  const Spacer(),
                  const SizedBox(width: 40),
                ]),
              ),
            ),
            // ── Full image ─────────────────────────────────────────────────
            Expanded(
              flex: 2,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: buildMemoryImage(widget.photo.displayUrl),
                  ),
                ),
              ),
            ),
            // Details section
            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(0, 20, 0, 0),
                decoration: const BoxDecoration(
                  color: Color(0xFFFAF5F3),
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  child: Column(children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0D0CC),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.photo.caption != null) ...[
                              const Text('The Moment',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                      color: Color(0xFF9E8880))),
                              const SizedBox(height: 8),
                              Text(widget.photo.caption!,
                                  style: const TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2D2D2D),
                                      height: 1.4)),
                              const SizedBox(height: 20),
                            ],
                            Container(
                                height: 1,
                                color: const Color(0xFFE0D0CC)),
                            const SizedBox(height: 16),
                            Row(children: [
                              GestureDetector(
                                onTap: () {
                                  setState(
                                      () => _isLiked = !_isLiked);
                                  if (_isLiked) {
                                    widget.store.incrementLike(
                                        widget.photo.id);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _isLiked
                                        ? const Color(0xFFB5294E)
                                        : Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(50),
                                    border: Border.all(
                                        color: const Color(0xFFB5294E),
                                        width: 1.5),
                                  ),
                                  child: Row(children: [
                                    Icon(
                                        _isLiked
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: _isLiked
                                            ? Colors.white
                                            : const Color(0xFFB5294E),
                                        size: 18),
                                    const SizedBox(width: 8),
                                    Text('${widget.photo.likes}',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: _isLiked
                                                ? Colors.white
                                                : const Color(
                                                    0xFFB5294E),
                                            fontSize: 14)),
                                  ]),
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFB5294E)
                                      .withOpacity(0.1),
                                  borderRadius:
                                      BorderRadius.circular(50),
                                  border: Border.all(
                                      color: const Color(0xFFB5294E)
                                          .withOpacity(0.3)),
                                ),
                                child: Text(
                                    '${widget.photo.category[0].toUpperCase()}${widget.photo.category.substring(1)}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFB5294E))),
                              ),
                            ]),
                            const SizedBox(height: 24),
                          ]),
                    ),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}