#!/usr/bin/env bash
# R10 / R38: prints nothing and exits 0 when the layers are respected.
cd "$(dirname "$0")/.." || exit 1

found="$(
  # package:http only in core/api and in *_repository.dart
  grep -rl "package:http" lib/ | grep -v -E '^lib/core/api/|_repository\.dart$'

  # Http... classes are named only by main.dart and by their own files
  grep -rlE "Http[A-Za-z]*Repository" lib/ | grep -v -E '^lib/main\.dart$|_repository\.dart$'

  # fromEnvironment lives only in lib/core/env.dart (R41)
  grep -rl "fromEnvironment" lib/ | grep -v -E '^lib/core/env\.dart$'

  # no print() and no empty catch block (R6, R38)
  grep -rnE '(^|[^a-zA-Z_])print\(' lib/
  grep -rnE 'catch \([a-z]+\) *\{ *\}' lib/
)"

if [ -n "$found" ]; then
  echo "$found"
  exit 1
fi
