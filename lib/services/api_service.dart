
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const base = 'https://rickandmortyapi.com/api/character';

  Future<Map<String, dynamic>> fetch({int page = 1, String? name, String? status, String? gender, String? species}) async {
    final params = <String, String>{ 'page': '$page' };
    if (name != null && name.isNotEmpty) params['name'] = name;
    if (status != null && status != 'Any') params['status'] = status.toLowerCase();
    if (gender != null && gender != 'Any') params['gender'] = gender.toLowerCase();
    if (species != null && species.isNotEmpty) params['species'] = species;
    final uri = Uri.parse(base).replace(queryParameters: params);
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
    return json.decode(res.body) as Map<String, dynamic>;
  }
}
