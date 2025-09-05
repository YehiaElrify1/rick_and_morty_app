
import 'package:flutter/foundation.dart';
import '../models/character.dart';
import '../repositories/character_repository.dart';
import 'dart:collection';

class CharacterViewModel extends ChangeNotifier {
  final repo = CharacterRepository();

  List<Character> _items = [];
  UnmodifiableListView<Character> get items => UnmodifiableListView(_items);

  bool loading = false;
  bool hasMore = true;
  String? error;
  int _page = 1;

  // filters
  String query = '';
  String status = 'Any';
  String gender = 'Any';
  String species = '';

  // favorites (ids)
  final Set<int> favorites = {};

  CharacterViewModel() {
    _loadCachedAndFetch();
  }

  Future<void> _loadCachedAndFetch() async {
    final cached = await repo.getLastCached();
    if (cached != null) {
      try {
        final map = cached['data'] as Map<String, dynamic>;
        final list = (map['results'] as List).map((e) => Character.fromJson(e)).toList();
        _items = list;
        hasMore = map['info']?['next'] != null;
        _page = (cached['page'] as int) + 1;
        notifyListeners();
      } catch (_) {}
    }
    await fetch(reset: true);
  }

  Future<void> fetch({bool reset = false}) async {
    if (loading) return;
    loading = true;
    error = null;
    if (reset) {
      _page = 1;
      hasMore = true;
      _items = [];
      notifyListeners();
    }
    try {
      final data = await repo.fetchPage(page: _page, name: query, status: status, gender: gender, species: species);
      final list = (data['results'] as List).map((e) => Character.fromJson(e)).toList();
      _items.addAll(list);
      _page += 1;
      hasMore = data['info']?['next'] != null;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async => fetch(reset: true);

  void applyFilters({String? q, String? s, String? g, String? sp}) {
    query = q ?? query;
    status = s ?? status;
    gender = g ?? gender;
    species = sp ?? species;
    fetch(reset: true);
  }

  void toggleFavorite(int id) {
    if (favorites.contains(id)) favorites.remove(id);
    else favorites.add(id);
    notifyListeners();
  }

  bool isFavorite(int id) => favorites.contains(id);
}
