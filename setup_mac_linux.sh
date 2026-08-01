#!/bin/bash
echo "============================================"
echo "  Recipe Book App - Auto Setup"
echo "============================================"
echo ""

if ! command -v flutter &> /dev/null; then
    echo "[ERROR] Flutter SDK not found in PATH."
    echo "Please install Flutter first: https://docs.flutter.dev/get-started/install"
    echo "After installing, restart this script."
    exit 1
fi

echo "Flutter found. Generating Android/iOS project files..."
flutter create .

echo ""
echo "Installing dependencies..."
flutter pub get

echo ""
echo "============================================"
echo "  Setup complete!"
echo "============================================"
echo ""
echo "NEXT STEP: Open lib/config/api_config.dart"
echo "and paste your free Spoonacular API key"
echo "(get one at https://spoonacular.com/food-api/console#Dashboard)"
echo ""
echo "Then open this folder in Android Studio and press Run."
