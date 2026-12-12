import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meal_planner/features/profile/profile_photo_notifier.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class ProfileAvatar extends StatefulWidget {
  const ProfileAvatar({super.key});

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  bool _busy = false;

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _onTap() async {
    if (_busy) return;
    setState(() => _busy = true);
    await _takePhoto();
    if (mounted) setState(() => _busy = false);
  }

  /// true: камеру можно открывать. switch проверяет все статусы.
  Future<bool> _askCamera() async {
    // В браузере разрешение спрашивает сам браузер.
    if (kIsWeb) return true;
    final status = await Permission.camera.request();
    if (!mounted) return false;
    switch (status) {
      case PermissionStatus.granted ||
            PermissionStatus.limited ||
            PermissionStatus.provisional:
        return true;
      case PermissionStatus.denied:
        _showMessage('Camera access is needed to take a photo');
        return false;
      case PermissionStatus.restricted:
        _showMessage('Camera is blocked on this device');
        return false;
      case PermissionStatus.permanentlyDenied:
        await _offerSettings();
        return false;
    }
  }

  Future<void> _offerSettings() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera access is off'),
        content: const Text(
          'Allow camera access in Settings to take a profile photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) await openAppSettings();
  }

  Future<void> _takePhoto() async {
    if (!await _askCamera() || !mounted) return;
    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        imageQuality: 85,
      );
    } on PlatformException catch (e) {
      log('photo: camera failed ($e)', name: 'photo');
      _showMessage('Could not open the camera');
      return;
    }
    // null: пользователь закрыл камеру без снимка.
    if (picked == null || !mounted) return;
    final saved = await context.read<ProfilePhotoNotifier>().setPhoto(picked);
    if (!saved) _showMessage('Could not save the photo');
  }

  @override
  Widget build(BuildContext context) {
    final bytes = context.watch<ProfilePhotoNotifier>().bytes;
    final Widget? child = _busy
        ? const CircularProgressIndicator()
        : bytes == null
            ? const Icon(Icons.add_a_photo, size: 40)
            : null;
    return Center(
      child: Tooltip(
        message: 'Change photo',
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: _busy ? null : _onTap,
          child: CircleAvatar(
            radius: 48,
            backgroundImage: bytes == null ? null : MemoryImage(bytes),
            child: child,
          ),
        ),
      ),
    );
  }
}