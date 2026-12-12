#!/usr/bin/env bash
# Проверка слоёв. Запуск из корня проекта: bash tool/check_layers.sh
set -u
fail=0

report() {
  if [ -n "$2" ]; then
    echo "FAIL: $1"
    echo "$2"
    fail=1
  fi
}

report "package:http вне core/api и *_repository.dart" \
  "$(grep -rl 'package:http/' lib | grep -v '^lib/core/api/' | grep -v '_repository\.dart$')"

report "notifier знает про UI (BuildContext, Navigator, SnackBar, диалоги)" \
  "$(grep -rlE 'BuildContext|Navigator|ScaffoldMessenger|showDialog' lib --include='*_notifier.dart')"

report "print в lib" \
  "$(grep -rnE '^\s*print\(' lib)"

report "пустой catch" \
  "$(grep -rnE 'catch \([a-z]+\) \{\s*\}' lib)"

report "BackButton или leading: в lib" \
  "$(grep -rnE 'BackButton|leading: ' lib | grep -v 'ListTile' | grep -vE 'leading: (const )?(IconButton|Icon)\(' )"

if [ "$fail" -eq 0 ]; then echo "Layers OK"; fi
exit "$fail"