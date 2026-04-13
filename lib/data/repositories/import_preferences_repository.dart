import 'dart:convert';

import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImportPreferences {
  final String? location;
  final String? unit;
  final Map<String, String> itemLocationPresets;
  final Map<String, String> categoryLocationPresets;

  const ImportPreferences({
    this.location,
    this.unit,
    this.itemLocationPresets = const {},
    this.categoryLocationPresets = const {},
  });
}

class ImportPreferencesRepository {
  static const String _locationKey = 'import_pref_location';
  static const String _unitKey = 'import_pref_unit';
  static const String _itemLocationPresetsKey = 'import_pref_item_location_presets';
  static const String _categoryLocationPresetsKey =
      'import_pref_category_location_presets';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  ImportPreferences getPreferences() {
    return ImportPreferences(
      location: _readValidLocation(_locationKey),
      unit: _prefs.getString(_unitKey),
      itemLocationPresets: _readStringMap(_itemLocationPresetsKey),
      categoryLocationPresets: _readStringMap(_categoryLocationPresetsKey),
    );
  }

  Future<void> savePreferences({String? location, String? unit}) async {
    if (location != null && _isValidLocation(location)) {
      await _prefs.setString(_locationKey, location);
    }
    if (unit != null && unit.isNotEmpty) {
      await _prefs.setString(_unitKey, unit);
    }
  }

  String normalizeItemName(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  String resolvePreferredLocation({String? itemName, required String category}) {
    final prefs = getPreferences();
    final normalizedItemName = itemName == null ? '' : normalizeItemName(itemName);

    final itemPreset = prefs.itemLocationPresets[normalizedItemName];
    if (_isValidLocation(itemPreset)) {
      return itemPreset!;
    }

    final categoryPreset = prefs.categoryLocationPresets[category];
    if (_isValidLocation(categoryPreset)) {
      return categoryPreset!;
    }

    if (_isValidLocation(prefs.location)) {
      return prefs.location!;
    }

    return AppConstants.defaultLocationForCategory(category);
  }

  Future<void> saveItemLocationPreset(String itemName, String location) async {
    if (!_isValidLocation(location)) return;

    final normalizedName = normalizeItemName(itemName);
    if (normalizedName.isEmpty) return;

    final presets = _readStringMap(_itemLocationPresetsKey);
    presets[normalizedName] = location;
    await _writeStringMap(_itemLocationPresetsKey, presets);
  }

  Future<void> removeItemLocationPreset(String itemName) async {
    final normalizedName = normalizeItemName(itemName);
    if (normalizedName.isEmpty) return;

    final presets = _readStringMap(_itemLocationPresetsKey);
    presets.remove(normalizedName);
    await _writeStringMap(_itemLocationPresetsKey, presets);
  }

  Future<void> saveCategoryLocationPreset(String category, String location) async {
    if (!_isValidLocation(location) || category.isEmpty) return;

    final presets = _readStringMap(_categoryLocationPresetsKey);
    presets[category] = location;
    await _writeStringMap(_categoryLocationPresetsKey, presets);
  }

  Future<void> removeCategoryLocationPreset(String category) async {
    if (category.isEmpty) return;

    final presets = _readStringMap(_categoryLocationPresetsKey);
    presets.remove(category);
    await _writeStringMap(_categoryLocationPresetsKey, presets);
  }

  Map<String, String> _readStringMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};

      final result = <String, String>{};
      decoded.forEach((mapKey, value) {
        if (mapKey is! String || value is! String) return;
        if (key == _itemLocationPresetsKey) {
          final normalized = normalizeItemName(mapKey);
          if (normalized.isNotEmpty && _isValidLocation(value)) {
            result[normalized] = value;
          }
          return;
        }
        if (_isValidLocation(value)) {
          result[mapKey] = value;
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeStringMap(String key, Map<String, String> value) async {
    await _prefs.setString(key, jsonEncode(value));
  }

  String? _readValidLocation(String key) {
    final value = _prefs.getString(key);
    return _isValidLocation(value) ? value : null;
  }

  bool _isValidLocation(String? value) {
    return value != null && AppConstants.defaultLocations.contains(value);
  }
}
