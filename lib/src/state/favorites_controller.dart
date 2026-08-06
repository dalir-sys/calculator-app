import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks which tools the user has marked as favorites (customizable shortcuts
/// shown at the top of the home screen).
class FavoritesController extends ChangeNotifier {
  FavoritesController(this._prefs);

  final SharedPreferences _prefs;
  static const _kKey = 'favorites.tools';

  final Set<String> _ids = {};

  Set<String> get ids => Set.unmodifiable(_ids);
  bool isFavorite(String id) => _ids.contains(id);

  void load() {
    final list = _prefs.getStringList(_kKey);
    if (list != null) {
      _ids
        ..clear()
        ..addAll(list);
      notifyListeners();
    }
  }

  Future<void> toggle(String id) async {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
    await _prefs.setStringList(_kKey, _ids.toList());
  }
}
