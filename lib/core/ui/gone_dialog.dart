import 'package:flutter/material.dart';

/// 404: запись удалили (например, на другом устройстве). Закрыть диалог
/// можно только кнопкой, после неё экран сам уходит назад.
Future<void> showGoneDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text('This entry is gone'),
      content: const Text('It was deleted, maybe on another device.'),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Go back'),
        ),
      ],
    ),
  );
}