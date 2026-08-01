# Recipe Book App (Flutter + Spoonacular API)

A Flutter recipe app with 3 screens matching the design:
- **Home** — categories, popular recipes, recipes of the week
- **Details** — ingredients, description, watch video button
- **Saved Recipes** — Untried / Made it tabs, swipe to remove

## ⚠️ Important — Platform folders not included

This zip only contains the **lib/** source code + pubspec.yaml (the actual
app logic). It does **not** include the `android/`, `ios/`, `web/` etc.
platform folders, because those are auto-generated and machine-specific.
You must generate them yourself — it's one command, done below.

## Setup Steps for Android Studio (EASIEST WAY)

### 1. Install Flutter SDK (skip if already installed)
https://docs.flutter.dev/get-started/install
Also install the **Flutter** and **Dart** plugins inside Android Studio
(Settings → Plugins → search "Flutter" → Install → restart).

### 2. Extract this zip anywhere (e.g. Downloads)

### 3. Run the setup script — this is the one-click fix
This generates the missing `android/` project files (Gradle, manifest,
etc.) that Android Studio needs, and installs all dependencies.

- **Windows:** double-click `setup_windows.bat`
- **Mac/Linux:** open Terminal in the folder and run `./setup_mac_linux.sh`

Wait until it prints "Setup complete!". If it says Flutter isn't found,
install Flutter first (step 1) and make sure it's added to PATH, then
run the script again.

### 4. Add your free Spoonacular API key
Get one at: https://spoonacular.com/food-api/console#Dashboard (free,
150 requests/day). Open `lib/config/api_config.dart` and replace:
```dart
static const String apiKey = 'YOUR_SPOONACULAR_API_KEY_HERE';
```
with your real key.

### 5. Open the folder in Android Studio
File → Open → select the `recipe_book_app` folder → wait for Gradle
sync to finish (bottom status bar).

### 6. Run
Pick a device/emulator from the dropdown at the top, then click the
green ▶ Run button.

> If Gradle sync still fails after running the setup script, run
> `flutter doctor` in Android Studio's Terminal tab (bottom) and fix
> anything it flags — usually a missing Android SDK license
> (`flutter doctor --android-licenses`) or SDK path mismatch.

---

## Bangla Instructions (সংক্ষেপে)

1. Flutter SDK ইনস্টল করুন, Android Studio-তে Flutter/Dart plugin ইনস্টল করুন।
2. Zip extract করুন।
3. **Windows:** `setup_windows.bat` ফাইলে ডাবল ক্লিক করুন।
   **Mac/Linux:** টার্মিনালে গিয়ে `./setup_mac_linux.sh` চালান।
   এটা automatic android ফোল্ডার বানিয়ে dependency install করে দেবে।
4. `lib/config/api_config.dart` ফাইলে spoonacular.com থেকে নেওয়া আপনার API key বসান।
5. Android Studio-তে File → Open দিয়ে `recipe_book_app` ফোল্ডার খুলুন, Gradle sync শেষ হওয়া পর্যন্ত অপেক্ষা করুন।
6. উপরে ডিভাইস সিলেক্ট করে সবুজ Run বাটনে ক্লিক করুন।

যদি setup script-এ "Flutter not found" আসে, তার মানে Flutter SDK ইনস্টল করা নাই বা PATH-এ যোগ করা নাই — আগে সেটা ঠিক করুন।

---

## Project structure
```
lib/
  main.dart                  -> app entry, bottom nav
  config/api_config.dart     -> YOUR API KEY GOES HERE
  models/recipe.dart         -> Recipe & Ingredient models
  services/api_service.dart  -> Spoonacular API calls
  services/saved_recipes_service.dart -> local bookmark storage
  screens/home_screen.dart
  screens/details_screen.dart
  screens/saved_screen.dart
  widgets/recipe_card.dart
  widgets/category_chip.dart
```

## Notes
- "Rating" and "Calories" are derived from Spoonacular's `spoonacularScore`
  and nutrition data — the API doesn't return a 5-star rating directly.
- Saved/bookmarked recipes persist on-device using `shared_preferences`
  (no backend/login needed).
- "Watch Videos" opens the recipe's original source URL in the browser
  (Spoonacular doesn't provide native video files).
- If you hit a 402 error, you've likely exceeded the free daily quota
  (150 points/day) — wait until reset or upgrade your plan.
