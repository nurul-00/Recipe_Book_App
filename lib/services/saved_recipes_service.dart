import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe.dart';

/// Handles saving/bookmarking recipes locally on-device with
/// shared_preferences. status is either 'untried' or 'made_it'.
class SavedRecipesService {
  static const _key = 'saved_recipes_v1';

  static Future<List<Map<String, dynamic>>> _readAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final List decoded = jsonDecode(raw);
    return decoded.cast<Map<String, dynamic>>();
  }

  static Future<void> _writeAll(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(items));
  }

  static Future<List<Map<String, dynamic>>> getByStatus(String status) async {
    final all = await _readAll();
    return all.where((e) => e['status'] == status).toList();
  }

  static Future<bool> isSaved(int id) async {
    final all = await _readAll();
    return all.any((e) => e['id'] == id);
  }

  static Future<void> saveRecipe(Recipe recipe,
      {String status = 'untried'}) async {
    final all = await _readAll();
    all.removeWhere((e) => e['id'] == recipe.id);
    all.insert(0, recipe.toLocalJson(status: status));
    await _writeAll(all);
  }

  static Future<void> removeRecipe(int id) async {
    final all = await _readAll();
    all.removeWhere((e) => e['id'] == id);
    await _writeAll(all);
  }

  static Future<void> toggleSaved(Recipe recipe) async {
    if (await isSaved(recipe.id)) {
      await removeRecipe(recipe.id);
    } else {
      await saveRecipe(recipe);
    }
  }

  static Future<void> markStatus(int id, String status) async {
    final all = await _readAll();
    final idx = all.indexWhere((e) => e['id'] == id);
    if (idx != -1) {
      all[idx]['status'] = status;
      await _writeAll(all);
    }
  }
}
