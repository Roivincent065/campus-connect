#!/usr/bin/env bash
set -e

if [ ! -d "flutter" ]; then
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable
fi

export PATH="$PWD/flutter/bin:$PATH"

flutter --version
flutter config --enable-web
flutter pub get

if [ -n "${BASE_URL}" ]; then
  flutter build web --release --dart-define="BASE_URL=${BASE_URL}"
else
  flutter build web --release
fi
