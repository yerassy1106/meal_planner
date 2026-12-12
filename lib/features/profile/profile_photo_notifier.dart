import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meal_planner/core/storage/photo_store.dart';

class ProfilePhotoNotifier extends ChangeNotifier {
  ProfilePhotoNotifier(this._store);

  final PhotoStore _store;
  Uint8List? _bytes;

  Uint8List? get bytes => _bytes;

  Future<void> restore() async {
    try {
      _bytes = await _store.load();
    } on Exception catch (e) {
      log('photo: could not read the saved photo ($e)', name: 'photo');
    }
    notifyListeners();
  }

  /// false: фото не сохранилось (экран покажет сообщение).
  Future<bool> setPhoto(XFile picked) async {
    try {
      await _store.save(picked);
      _bytes = await picked.readAsBytes();
      notifyListeners();
      return true;
    } on Exception catch (e) {
      log('photo: could not save the photo ($e)', name: 'photo');
      return false;
    }
  }
}