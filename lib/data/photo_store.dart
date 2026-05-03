// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:path_provider/path_provider.dart';

// // ── Photo / Scrap item models ───────────────────────────────────────────────

// enum ScrapItemType { polaroid, quote, sticker }

// class PhotoItem {
//   final String id;
//   final ScrapItemType type;
//   final String? imagePath;
//   final bool isNetworkImage;
//   final String? caption;
//   final String? tag;
//   final String? songTitle;
//   final String? quoteText;
//   final String? quoteAttrib;
//   final String? stickerText;
//   final double rotation;
//   final bool alignRight;
//   final int likes;
//   final String category; // 'all','dates','selfies','cuddles'

//   PhotoItem({
//     required this.id,
//     required this.type,
//     this.imagePath,
//     this.isNetworkImage = false,
//     this.caption,
//     this.tag,
//     this.songTitle,
//     this.quoteText,
//     this.quoteAttrib,
//     this.stickerText,
//     this.rotation = 0,
//     this.alignRight = false,
//     this.likes = 0,
//     this.category = 'all',
//   });

//   Map<String, dynamic> toJson() => {
//         'id': id,
//         'type': type.name,
//         'imagePath': imagePath,
//         'isNetworkImage': isNetworkImage,
//         'caption': caption,
//         'tag': tag,
//         'songTitle': songTitle,
//         'quoteText': quoteText,
//         'quoteAttrib': quoteAttrib,
//         'stickerText': stickerText,
//         'rotation': rotation,
//         'alignRight': alignRight,
//         'likes': likes,
//         'category': category,
//       };

//   factory PhotoItem.fromJson(Map<String, dynamic> j) => PhotoItem(
//         id: j['id'] as String,
//         type: ScrapItemType.values.firstWhere((e) => e.name == j['type'],
//             orElse: () => ScrapItemType.polaroid),
//         imagePath: j['imagePath'] as String?,
//         isNetworkImage: j['isNetworkImage'] as bool? ?? false,
//         caption: j['caption'] as String?,
//         tag: j['tag'] as String?,
//         songTitle: j['songTitle'] as String?,
//         quoteText: j['quoteText'] as String?,
//         quoteAttrib: j['quoteAttrib'] as String?,
//         stickerText: j['stickerText'] as String?,
//         rotation: (j['rotation'] as num?)?.toDouble() ?? 0,
//         alignRight: j['alignRight'] as bool? ?? false,
//         likes: j['likes'] as int? ?? 0,
//         category: j['category'] as String? ?? 'all',
//       );

//   PhotoItem copyWith({int? likes}) => PhotoItem(
//         id: id,
//         type: type,
//         imagePath: imagePath,
//         isNetworkImage: isNetworkImage,
//         caption: caption,
//         tag: tag,
//         songTitle: songTitle,
//         quoteText: quoteText,
//         quoteAttrib: quoteAttrib,
//         stickerText: stickerText,
//         rotation: rotation,
//         alignRight: alignRight,
//         likes: likes ?? this.likes,
//         category: category,
//       );
// }

// // ── Singleton store with ChangeNotifier ────────────────────────────────────

// class PhotoStore extends ChangeNotifier {
//   PhotoStore._();
//   static final PhotoStore instance = PhotoStore._();

//   late final String _filePath;
//   final List<PhotoItem> _items = [];

//   List<PhotoItem> get items => List.unmodifiable(_items);

//   // ── Seed data (shown on first launch) ─────────────────────────────────────
//   static List<PhotoItem> get _seeds => [
//         PhotoItem(
//           id: 'seed_sticker1',
//           type: ScrapItemType.sticker,
//           stickerText: 'XO XO',
//           rotation: -0.08,
//           alignRight: true,
//           category: 'all',
//         ),
//         // Images 1-10: Dates & Special Moments
//         PhotoItem(
//           id: 'seed_asset_1',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/1.jpg',
//           isNetworkImage: false,
//           caption: 'Our first memory 💫',
//           rotation: -0.06,
//           alignRight: false,
//           likes: 15,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_2',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/2.jpg',
//           isNetworkImage: false,
//           caption: 'So much fun! 😄',
//           rotation: 0.07,
//           alignRight: true,
//           likes: 28,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_3',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/3.jpg',
//           isNetworkImage: false,
//           caption: 'Forever & always 💕',
//           rotation: -0.04,
//           alignRight: false,
//           likes: 89,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_4',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/4.jpg',
//           isNetworkImage: false,
//           caption: 'Perfect day with you 🌅',
//           rotation: 0.05,
//           alignRight: true,
//           likes: 42,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_5',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/5.jpg',
//           isNetworkImage: false,
//           caption: 'Sunset kisses 🌅💋',
//           rotation: -0.03,
//           alignRight: false,
//           likes: 67,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_6',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/6.jpg',
//           isNetworkImage: false,
//           caption: 'My favorite date 💑',
//           rotation: 0.06,
//           alignRight: true,
//           likes: 53,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_7',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/7.jpg',
//           isNetworkImage: false,
//           caption: 'Dancing under the stars ✨',
//           rotation: -0.05,
//           alignRight: false,
//           likes: 78,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_8',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/8.jpg',
//           isNetworkImage: false,
//           caption: 'You make me smile 😊',
//           rotation: 0.04,
//           alignRight: true,
//           likes: 91,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_9',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/9.jpg',
//           isNetworkImage: false,
//           caption: 'Best memories with you',
//           rotation: -0.07,
//           alignRight: false,
//           likes: 35,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_10',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/10.jpg',
//           isNetworkImage: false,
//           caption: 'Our love story 📖💕',
//           rotation: 0.03,
//           alignRight: true,
//           likes: 112,
//           category: 'dates',
//         ),
//         // Images 11-20: Selfies
//         PhotoItem(
//           id: 'seed_asset_11',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/11.jpg',
//           isNetworkImage: false,
//           caption: 'Just us 🤳',
//           rotation: -0.04,
//           alignRight: false,
//           likes: 46,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_12',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/12.jpg',
//           isNetworkImage: false,
//           caption: 'Cute couple goals 💑',
//           rotation: 0.06,
//           alignRight: true,
//           likes: 124,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_13',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/13.jpg',
//           isNetworkImage: false,
//           caption: 'Peace out! ✌️',
//           rotation: -0.05,
//           alignRight: false,
//           likes: 58,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_14',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/14.jpg',
//           isNetworkImage: false,
//           caption: 'Picture perfect 📸',
//           rotation: 0.04,
//           alignRight: true,
//           likes: 73,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_15',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/15.jpg',
//           isNetworkImage: false,
//           caption: 'Matching smiles 😁',
//           rotation: -0.06,
//           alignRight: false,
//           likes: 82,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_16',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/16.jpg',
//           isNetworkImage: false,
//           caption: 'So in love 💕',
//           rotation: 0.05,
//           alignRight: true,
//           likes: 96,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_17',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/17.jpg',
//           isNetworkImage: false,
//           caption: 'Me & my love 👫',
//           rotation: -0.03,
//           alignRight: false,
//           likes: 68,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_18',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/18.jpg',
//           isNetworkImage: false,
//           caption: 'Silly faces together 😜',
//           rotation: 0.07,
//           alignRight: true,
//           likes: 54,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_19',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/19.jpg',
//           isNetworkImage: false,
//           caption: 'Double kiss 💋',
//           rotation: -0.04,
//           alignRight: false,
//           likes: 87,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_20',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/20.jpg',
//           isNetworkImage: false,
//           caption: 'Can\'t stop smiling 😘',
//           rotation: 0.06,
//           alignRight: true,
//           likes: 105,
//           category: 'selfies',
//         ),
//         // Images 21-30: Cuddles & Cozy Moments
//         PhotoItem(
//           id: 'seed_asset_21',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/21.jpg',
//           isNetworkImage: false,
//           caption: 'Cuddle buddies 🧸',
//           rotation: -0.05,
//           alignRight: false,
//           likes: 71,
//           category: 'cuddles',
//         ),
//         PhotoItem(
//           id: 'seed_asset_22',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/22.jpg',
//           isNetworkImage: false,
//           caption: 'Cozy nights with you 🌙',
//           rotation: 0.04,
//           alignRight: true,
//           likes: 63,
//           category: 'cuddles',
//         ),
//         PhotoItem(
//           id: 'seed_asset_23',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/23.jpg',
//           isNetworkImage: false,
//           caption: 'Never let you go 🤗',
//           rotation: -0.06,
//           alignRight: false,
//           likes: 88,
//           category: 'cuddles',
//         ),
//         PhotoItem(
//           id: 'seed_asset_24',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/24.jpg',
//           isNetworkImage: false,
//           caption: 'Warm hugs 🤍',
//           rotation: 0.03,
//           alignRight: true,
//           likes: 79,
//           category: 'cuddles',
//         ),
//         PhotoItem(
//           id: 'seed_asset_25',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/25.jpg',
//           isNetworkImage: false,
//           caption: 'This is my favorite place 💗',
//           rotation: -0.04,
//           alignRight: false,
//           likes: 94,
//           category: 'cuddles',
//         ),
//         PhotoItem(
//           id: 'seed_asset_26',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/26.jpg',
//           isNetworkImage: false,
//           caption: 'Home is where you are ❤️',
//           rotation: 0.05,
//           alignRight: true,
//           likes: 102,
//           category: 'cuddles',
//         ),
//         PhotoItem(
//           id: 'seed_asset_27',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/27.jpg',
//           isNetworkImage: false,
//           caption: 'Snuggle time 😴💕',
//           rotation: -0.03,
//           alignRight: false,
//           likes: 56,
//           category: 'cuddles',
//         ),
//         PhotoItem(
//           id: 'seed_asset_28',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/28.jpg',
//           isNetworkImage: false,
//           caption: 'My safe place ☁️',
//           rotation: 0.06,
//           alignRight: true,
//           likes: 81,
//           category: 'cuddles',
//         ),
//         PhotoItem(
//           id: 'seed_asset_29',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/29.jpg',
//           isNetworkImage: false,
//           caption: 'Together is better 💑',
//           rotation: -0.05,
//           alignRight: false,
//           likes: 72,
//           category: 'cuddles',
//         ),
//         PhotoItem(
//           id: 'seed_asset_30',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/30.jpg',
//           isNetworkImage: false,
//           caption: 'Forever cuddles 💕✨',
//           rotation: 0.04,
//           alignRight: true,
//           likes: 114,
//           category: 'cuddles',
//         ),
//         // Images 31-43: Mix
//         PhotoItem(
//           id: 'seed_asset_31',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/31.jpg',
//           isNetworkImage: false,
//           caption: 'Adventure awaits 🗺️',
//           rotation: -0.04,
//           alignRight: false,
//           likes: 45,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_32',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/32.jpg',
//           isNetworkImage: false,
//           caption: 'Exploring together 🌍',
//           rotation: 0.05,
//           alignRight: true,
//           likes: 61,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_33',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/33.jpg',
//           isNetworkImage: false,
//           caption: 'Living our best life 🎉',
//           rotation: -0.06,
//           alignRight: false,
//           likes: 76,
//           category: 'all',
//         ),
//         PhotoItem(
//           id: 'seed_asset_34',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/34.jpg',
//           isNetworkImage: false,
//           caption: 'Love wins 💝',
//           rotation: 0.03,
//           alignRight: true,
//           likes: 99,
//           category: 'all',
//         ),
//         PhotoItem(
//           id: 'seed_asset_35',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/35.jpg',
//           isNetworkImage: false,
//           caption: 'You complete me ✨',
//           rotation: -0.05,
//           alignRight: false,
//           likes: 118,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_36',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/36.jpg',
//           isNetworkImage: false,
//           caption: 'Every moment with you 📷',
//           rotation: 0.04,
//           alignRight: true,
//           likes: 52,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_37',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/37.jpg',
//           isNetworkImage: false,
//           caption: 'Sunshine & you ☀️',
//           rotation: -0.03,
//           alignRight: false,
//           likes: 85,
//           category: 'dates',
//         ),
//         PhotoItem(
//           id: 'seed_asset_38',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/38.jpg',
//           isNetworkImage: false,
//           caption: 'My heart belongs to you ❤️',
//           rotation: 0.06,
//           alignRight: true,
//           likes: 106,
//           category: 'all',
//         ),
//         PhotoItem(
//           id: 'seed_asset_39',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/39.jpg',
//           isNetworkImage: false,
//           caption: 'Beautiful moments 🌸',
//           rotation: -0.04,
//           alignRight: false,
//           likes: 64,
//           category: 'cuddles',
//         ),
//         PhotoItem(
//           id: 'seed_asset_40',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/40.jpg',
//           isNetworkImage: false,
//           caption: 'Us against the world 💪',
//           rotation: 0.05,
//           alignRight: true,
//           likes: 89,
//           category: 'all',
//         ),
//         PhotoItem(
//           id: 'seed_asset_41',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/41.jpg',
//           isNetworkImage: false,
//           caption: 'Dream come true 🧚✨',
//           rotation: -0.06,
//           alignRight: false,
//           likes: 127,
//           category: 'selfies',
//         ),
//         PhotoItem(
//           id: 'seed_asset_42',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/42.jpg',
//           isNetworkImage: false,
//           caption: 'Happily ever after 👑',
//           rotation: 0.04,
//           alignRight: true,
//           likes: 98,
//           category: 'all',
//         ),
//         PhotoItem(
//           id: 'seed_asset_43',
//           type: ScrapItemType.polaroid,
//           imagePath: 'assets/images/43.jpg',
//           isNetworkImage: false,
//           caption: 'All of my love for you 💕',
//           rotation: -0.05,
//           alignRight: false,
//           likes: 137,
//           category: 'all',
//         ),
//         PhotoItem(
//           id: 'seed_q1',
//           type: ScrapItemType.quote,
//           songTitle: 'Our Song 🎵',
//           quoteText: '"I could stay awake just to hear you breathing…"',
//           quoteAttrib: '- Best night ever.',
//           rotation: -0.03,
//           alignRight: false,
//           likes: 0,
//           category: 'all',
//         ),
//       ];

//   Future<void> init() async {
//     final dir = await getApplicationDocumentsDirectory();
//     _filePath = '${dir.path}/photos.json';
//     await _load();
//   }

//   Future<void> _load() async {
//     final file = File(_filePath);
//     if (await file.exists()) {
//       try {
//         final raw = await file.readAsString();
//         final list = jsonDecode(raw) as List<dynamic>;
//         final items = list.map((e) => PhotoItem.fromJson(e as Map<String, dynamic>)).toList();
        
//         // Validate loaded items - if any have invalid/network images, reload from seeds
//         final hasValidImages = items.every((item) {
//           if (item.imagePath == null) return item.type != ScrapItemType.polaroid;
//           // Only accept items with assets/ paths or user-uploaded files
//           return !item.isNetworkImage;
//         });
        
//         if (hasValidImages) {
//           _items.addAll(items);
//           return;
//         }
//       } catch (_) {}
//     }
//     // First launch or invalid cache — use seeds
//     _items.addAll(_seeds);
//     await _save();
//   }

//   Future<void> _save() async {
//     final file = File(_filePath);
//     await file.writeAsString(jsonEncode(_items.map((e) => e.toJson()).toList()));
//   }

//   Future<void> addItem(PhotoItem item) async {
//     _items.add(item);
//     await _save();
//     notifyListeners();
//   }

//   Future<void> incrementLike(String id) async {
//     final idx = _items.indexWhere((e) => e.id == id);
//     if (idx == -1) return;
//     _items[idx] = _items[idx].copyWith(likes: _items[idx].likes + 1);
//     await _save();
//     notifyListeners();
//   }
// }

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum ScrapItemType { polaroid, quote, sticker }

class PhotoItem {
  final String id;
  final ScrapItemType type;
  final String? imagePath;    // local path (before upload)
  final String? imageUrl;     // remote URL (after upload)
  final bool isNetworkImage;
  final String? caption;
  final String? tag;
  final String? songTitle;
  final String? quoteText;
  final String? quoteAttrib;
  final String? stickerText;
  final double rotation;
  final bool alignRight;
  final int likes;
  final String category;

  PhotoItem({
    required this.id,
    required this.type,
    this.imagePath,
    this.imageUrl,
    this.isNetworkImage = false,
    this.caption,
    this.tag,
    this.songTitle,
    this.quoteText,
    this.quoteAttrib,
    this.stickerText,
    this.rotation = 0,
    this.alignRight = false,
    this.likes = 0,
    this.category = 'all',
  });

  // What URL to actually display
  String? get displayUrl => imageUrl ?? imagePath;

  factory PhotoItem.fromSupabase(Map<String, dynamic> j) => PhotoItem(
    id: j['id'] as String,
    type: ScrapItemType.values.firstWhere(
      (e) => e.name == j['type'], orElse: () => ScrapItemType.polaroid),
    imageUrl: j['image_url'] as String?,
    isNetworkImage: j['image_url'] != null,
    caption: j['caption'] as String?,
    tag: j['tag'] as String?,
    songTitle: j['song_title'] as String?,
    quoteText: j['quote_text'] as String?,
    quoteAttrib: j['quote_attrib'] as String?,
    stickerText: j['sticker_text'] as String?,
    rotation: (j['rotation'] as num?)?.toDouble() ?? 0,
    alignRight: j['align_right'] as bool? ?? false,
    likes: j['likes'] as int? ?? 0,
    category: j['category'] as String? ?? 'all',
  );

  Map<String, dynamic> toSupabase() => {
    'id': id,
    'type': type.name,
    'image_url': imageUrl,
    'caption': caption,
    'tag': tag,
    'song_title': songTitle,
    'quote_text': quoteText,
    'quote_attrib': quoteAttrib,
    'sticker_text': stickerText,
    'rotation': rotation,
    'align_right': alignRight,
    'likes': likes,
    'category': category,
  };

  PhotoItem copyWith({int? likes, String? imageUrl}) => PhotoItem(
    id: id, type: type,
    imagePath: imagePath,
    imageUrl: imageUrl ?? this.imageUrl,
    isNetworkImage: imageUrl != null ? true : this.isNetworkImage,
    caption: caption, tag: tag,
    songTitle: songTitle, quoteText: quoteText, quoteAttrib: quoteAttrib,
    stickerText: stickerText, rotation: rotation, alignRight: alignRight,
    likes: likes ?? this.likes, category: category,
  );
}

class PhotoStore extends ChangeNotifier {
  PhotoStore._();
  static final PhotoStore instance = PhotoStore._();

  final _client = Supabase.instance.client;
  final List<PhotoItem> _items = [];

  List<PhotoItem> get items => List.unmodifiable(_items);

  Future<void> init() async {
    await _load();
  }

  Future<void> _load() async {
    try {
      final data = await _client
          .from('memories')
          .select()
          .order('created_at', ascending: true);
      
      debugPrint('✅ Loaded ${(data as List).length} items from memories table');
      _items.clear();
      for (var item in data) {
        debugPrint('📸 Image URL: ${item['image_url']}');
        _items.add(PhotoItem.fromSupabase(item));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Load error: $e');
    }
  }

  // Upload image to Supabase Storage and return public URL
  Future<String?> uploadImage(String localPath) async {
    try {
      final file = File(localPath);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      debugPrint('📤 Uploading image: $fileName');
      await _client.storage.from('photos').upload(
        fileName,
        file,
        fileOptions: const FileOptions(contentType: 'image/jpeg'),
      );

      final url = _client.storage.from('photos').getPublicUrl(fileName);
      debugPrint('✅ Upload successful. URL: $url');
      return url;
    } catch (e) {
      debugPrint('❌ Upload error: $e');
      return null;
    }
  }

  Future<void> addItem(PhotoItem item) async {
    try {
      PhotoItem finalItem = item;

      // If there's a local image path, upload it first
      if (item.imagePath != null && !item.isNetworkImage) {
        final url = await uploadImage(item.imagePath!);
        if (url != null) {
          finalItem = item.copyWith(imageUrl: url);
        }
      }

      debugPrint('💾 Saving to database: ${finalItem.toSupabase()}');
      await _client.from('memories').insert(finalItem.toSupabase());
      _items.add(finalItem);
      debugPrint('✅ Item added successfully');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Add error: $e');
    }
  }

  Future<void> incrementLike(String id) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final newLikes = _items[idx].likes + 1;
    try {
      await _client.from('memories').update({'likes': newLikes}).eq('id', id);
      _items[idx] = _items[idx].copyWith(likes: newLikes);
      notifyListeners();
    } catch (e) {
      debugPrint('Like error: $e');
    }
  }

  // Call this to refresh data from server
  Future<void> refresh() async => _load();
}