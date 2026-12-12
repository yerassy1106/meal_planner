import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:meal_planner/core/storage/photo_store.dart';

/// Фото в памяти: для web (там нет папки документов) и для тестов.
class MemoryPhotoStore implements PhotoStore {
  Uint8List? _bytes;

  @override
  Future<Uint8List?> load() async => _bytes;

  @override
  Future<void> save(XFile picked) async {
    _bytes = await picked.readAsBytes();
  }
}