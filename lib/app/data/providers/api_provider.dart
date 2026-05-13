import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class ApiProvider {
  static const String _baseUrl = 'https://api.spaceflightnewsapi.net/v4';

  // Fetch list: type = 'articles' | 'blogs' | 'reports'
  static Future<List<ArticleModel>> fetchList(String type,
      {int limit = 20}) async {
    final uri = Uri.parse('$_baseUrl/$type/?limit=$limit');
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final results = data['results'] as List<dynamic>;
      return results.map((e) => ArticleModel.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat data: ${response.statusCode}');
  }

  // Fetch detail by id
  static Future<ArticleModel> fetchDetail(String type, int id) async {
    final uri = Uri.parse('$_baseUrl/$type/$id/');
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      return ArticleModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Gagal memuat detail: ${response.statusCode}');
  }
}