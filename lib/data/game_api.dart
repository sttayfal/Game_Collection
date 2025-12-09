import 'dart:convert';
import 'package:http/http.dart' as http;

class GameApi {
  static const String _apiKey = '16c91c5264d74b738522b89d1323d2f5';
  static const String _baseUrl = 'https://api.rawg.io/api/games';

  static Future<List<Map<String, dynamic>>> searchGames(String query) async {
    final url = Uri.parse('$_baseUrl?search=$query&page_size=10&key=$_apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List;
      return results.map((game) => {
        'title': game['name'],
        'image': game['background_image'],
        'description': game['slug'], // краткое описание
      }).toList();
    } else {
      throw Exception('Ошибка загрузки игр');
    }
  }
}