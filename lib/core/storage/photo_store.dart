import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Где хранится фото профиля. Notifier знает только этот интерфейс.
abstract interface class PhotoStore {
  Future<Uint8List?> load();
  Future<void> save(XFile picked);
}