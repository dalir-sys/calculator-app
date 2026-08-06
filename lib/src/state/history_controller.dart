import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryEntry {
  HistoryEntry({
    required this.id,
    required this.expression,
    required this.result,
    required this.tool,
    this.pinned = false,
    DateTime? time,
  }) : time = time ?? DateTime.now();

  final String id;
  String expression;
  String result;
  final String tool;
  bool pinned;
  final DateTime time;

  Map<String, dynamic> toJson() => {
        'id': id,
        'expression': expression,
        'result': result,
        'tool': tool,
        'pinned': pinned,
        'time': time.toIso8601String(),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        id: j['id'] as String,
        expression: j['expression'] as String,
        result: j['result'] as String,
        tool: (j['tool'] as String?) ?? 'calc',
        pinned: (j['pinned'] as bool?) ?? false,
        time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
      );
}

/// Calculation history with search, pin, edit, reuse, delete, and persistence.
class HistoryController extends ChangeNotifier {
  HistoryController(this._prefs);

  final SharedPreferences _prefs;
  static const _kKey = 'history.entries';
  static const _max = 500;

  final List<HistoryEntry> _entries = [];

  /// Entries sorted with pinned first, then most recent.
  List<HistoryEntry> get entries {
    final list = [..._entries];
    list.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.time.compareTo(a.time);
    });
    return list;
  }

  List<HistoryEntry> search(String query) {
    if (query.trim().isEmpty) return entries;
    final q = query.toLowerCase();
    return entries
        .where((e) =>
            e.expression.toLowerCase().contains(q) ||
            e.result.toLowerCase().contains(q))
        .toList();
  }

  void load() {
    final raw = _prefs.getString(_kKey);
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List)
          .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      _entries
        ..clear()
        ..addAll(list);
      notifyListeners();
    } catch (_) {
      // Corrupt data: start fresh.
    }
  }

  Future<void> _persist() async {
    final raw = jsonEncode(_entries.map((e) => e.toJson()).toList());
    await _prefs.setString(_kKey, raw);
  }

  Future<void> add({
    required String expression,
    required String result,
    String tool = 'calc',
  }) async {
    _entries.add(HistoryEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      expression: expression,
      result: result,
      tool: tool,
    ));
    if (_entries.length > _max) {
      _entries.removeRange(0, _entries.length - _max);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> togglePin(String id) async {
    final e = _entries.firstWhere((e) => e.id == id);
    e.pinned = !e.pinned;
    notifyListeners();
    await _persist();
  }

  Future<void> edit(String id, {String? expression, String? result}) async {
    final e = _entries.firstWhere((e) => e.id == id);
    if (expression != null) e.expression = expression;
    if (result != null) e.result = result;
    notifyListeners();
    await _persist();
  }

  Future<void> delete(String id) async {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> clear({bool keepPinned = true}) async {
    _entries.removeWhere((e) => keepPinned ? !e.pinned : true);
    notifyListeners();
    await _persist();
  }
}
