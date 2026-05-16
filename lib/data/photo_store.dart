import 'dart:io';
import 'package:flutter/material.dart';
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
  final List<String> _categories = ['all', 'dates', 'selfies', 'cuddles'];

  List<PhotoItem> get items => List.unmodifiable(_items);
  List<String> get categories => List.unmodifiable(_categories);

  Future<void> init() async {
    await _loadCategories();
    await _load();
  }

  Future<void> _loadCategories() async {
    try {
      final data = await _client
          .from('categories')
          .select('name')
          .order('created_at', ascending: true);
      
      _categories.clear();
      _categories.add('all');
      for (var item in data) {
        _categories.add(item['name'] as String);
      }

      notifyListeners();
    } catch (e) {

      _categories.clear();
      _categories.addAll(['all', 'dates', 'selfies', 'cuddles']);
      notifyListeners();
    }
  }

  Future<void> addCategory(String categoryName) async {
    final normalizedName = categoryName.toLowerCase().trim();
    if (_categories.contains(normalizedName) || normalizedName.isEmpty) {

      return;
    }

    try {
      await _client.from('categories').insert({
        'name': normalizedName,
        'created_at': DateTime.now().toIso8601String(),
      });
      _categories.add(normalizedName);

      notifyListeners();
    } catch (e) {

    }
  }

  Future<void> deleteCategory(String categoryName) async {
    if (categoryName == 'all' || !_categories.contains(categoryName)) {
      return;
    }
    try {
      await _client
          .from('categories')
          .delete()
          .eq('name', categoryName);
      _categories.remove(categoryName);

      notifyListeners();
    } catch (e) {

    }
  }

  Future<void> _load() async {
    try {
      final data = await _client
          .from('memories')
          .select()
          .order('created_at', ascending: true);
      

      _items.clear();
      for (var item in data) {

        _items.add(PhotoItem.fromSupabase(item));
      }
      notifyListeners();
    } catch (e) {

    }
  }

  // Upload image to Supabase Storage and return public URL
  Future<String?> uploadImage(String localPath) async {
    try {
      final file = File(localPath);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      

      await _client.storage.from('photos').upload(
        fileName,
        file,
        fileOptions: const FileOptions(contentType: 'image/jpeg'),
      );

      final url = _client.storage.from('photos').getPublicUrl(fileName);

      return url;
    } catch (e) {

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


      await _client.from('memories').insert(finalItem.toSupabase());
      _items.add(finalItem);

      notifyListeners();
    } catch (e) {

    }
  }

  Future<void> refresh() async => _load();
}