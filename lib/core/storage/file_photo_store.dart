import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:meal_planner/core/storage/photo_store.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// image_picker отдаёт файл во временной папке (её может очистить система),
/// поэтому копируем в папку документов, а в prefs храним только путь.
class FilePhotoStore implements PhotoStore {
  FilePhotoStore(this._prefs);

  static const _key = 'profile_photo_path';
  static const _fileName = 'profile_photo.jpg';

  final SharedPreferences _prefs;

  @override
  Future<Uint8List?> load() async {
    final path = _prefs.getString(_key);
    if (path == null) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  @override
  Future<void> save(XFile picked) async {
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}${Platform.pathSeparator}$_fileName';
    await File(path).writeAsBytes(await picked.readAsBytes());
    await _prefs.setString(_key, path);
  }
}