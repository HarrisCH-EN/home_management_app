import 'package:shared_preferences/shared_preferences.dart';

class ImportPreferences {
  final String? location;
  final String? unit;

  const ImportPreferences({this.location, this.unit});
}

class ImportPreferencesRepository {
  static const String _locationKey = 'import_pref_location';
  static const String _unitKey = 'import_pref_unit';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  ImportPreferences getPreferences() {
    return ImportPreferences(
      location: _prefs.getString(_locationKey),
      unit: _prefs.getString(_unitKey),
    );
  }

  Future<void> savePreferences({String? location, String? unit}) async {
    if (location != null && location.isNotEmpty) {
      await _prefs.setString(_locationKey, location);
    }
    if (unit != null && unit.isNotEmpty) {
      await _prefs.setString(_unitKey, unit);
    }
  }
}
