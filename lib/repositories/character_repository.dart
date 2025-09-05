
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class CharacterRepository {
  final ApiService api;
  CharacterRepository({ApiService? api}) : api = api ?? ApiService();

  Future<Map<String, dynamic>> fetchPage({required int page, String? name, String? status, String? gender, String? species}) async {
    final data = await api.fetch(page: page, name: name, status: status, gender: gender, species: species);
    // cache last successful response (simple approach)
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('last_response', json.encode({'page': page, 'params': {'name': name, 'status': status, 'gender': gender, 'species': species}, 'data': data}));
    return data;
  }

  Future<Map<String, dynamic>?> getLastCached() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString('last_response');
    if (s == null) return null;
    return json.decode(s) as Map<String, dynamic>;
  }
}
