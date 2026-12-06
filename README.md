# Recipe Book App — Flutter

A Flutter recipe application with a feature-oriented structure and an HTTP client configured for recipe API integration. The package description references Spoonacular.

## Features and Architecture
- Dedicated configuration, model, screen, service, and widget directories
- HTTP networking for recipe data
- SharedPreferences dependency for local preferences
- URL launching support

## Technology
- Flutter and Dart
- Spoonacular API (verify current endpoint usage in source)
- HTTP
- SharedPreferences
- url_launcher

## Getting Started
```bash
git clone https://github.com/nurul-00/Recipe_Book_App.git
cd Recipe_Book_App
flutter pub get
flutter run
```

## API Configuration
Check `lib/config/` and `lib/services/` for the current API configuration. Do not commit API keys. If an API key was ever committed, revoke it with the provider and replace it using an untracked local configuration or secure backend.

## Quality Checks
```bash
flutter analyze
flutter test
```

## Status
Review API usage limits, attribution, and current endpoint behavior before release. No license is currently specified.
