#!/bin/bash

echo "🚀 Starting AcadSync Flutter App..."
echo ""

# Clean previous build
echo "🧹 Cleaning previous build..."
flutter clean

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Generate code
echo "🔨 Generating code files..."
dart run build_runner build --delete-conflicting-outputs

# Run the app
echo "📱 Running the app..."
flutter run

echo ""
echo "✅ App is running!"
