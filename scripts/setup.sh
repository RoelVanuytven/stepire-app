#!/usr/bin/env bash
# Eerste installatie: controleert Flutter en haalt de pakketten op.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter --version
flutter pub get

echo "Klaar. Start de app met: flutter run"
