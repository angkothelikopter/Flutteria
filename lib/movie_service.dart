import 'dart:convert';
import 'package:http/http.dart' as http;
import 'movie.dart';

class MovieService {
  final String apiKey = '1acce506';
  final String baseUrl = 'http://www.omdbapi.com/';

  // 🔍 Fungsi pencarian film
  Future<List<Movie>> searchMovies(String query) async {
    final url = Uri.parse('$baseUrl?s=$query&apikey=$apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['Search'] != null) {
        return (data['Search'] as List)
            .map((item) => Movie.fromJson(item))
            .toList();
      }
    }
    return [];
  }

  // 🆕 Fungsi detail film berdasarkan imdbID
  Future<Movie?> getMovieDetail(String imdbID) async {
    final url = Uri.parse('$baseUrl?i=$imdbID&apikey=$apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Movie.fromJson(data);
    }
    return null;
  }
}
