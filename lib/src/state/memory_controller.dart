import 'package:flutter/foundation.dart';

import 'secure_vault.dart';

/// Classic calculator memory register (MC / MR / M+ / M-), persisted through
/// the [SecureVault] to demonstrate secure local storage.
class MemoryController extends ChangeNotifier {
  MemoryController(this._vault);

  final SecureVault _vault;
  static const _key = 'memory.register';

  double _value = 0;
  double get value => _value;
  bool get hasValue => _value != 0;

  Future<void> load() async {
    final raw = await _vault.read(_key);
    if (raw != null) {
      _value = double.tryParse(raw) ?? 0;
      notifyListeners();
    }
  }

  Future<void> _persist() => _vault.write(_key, _value.toString());

  Future<void> memClear() async {
    _value = 0;
    notifyListeners();
    await _vault.delete(_key);
  }

  Future<void> memAdd(double v) async {
    _value += v;
    notifyListeners();
    await _persist();
  }

  Future<void> memSubtract(double v) async {
    _value -= v;
    notifyListeners();
    await _persist();
  }

  Future<void> memStore(double v) async {
    _value = v;
    notifyListeners();
    await _persist();
  }
}
