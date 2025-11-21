import 'package:shared_preferences/shared_preferences.dart';

class FavoriteManager {
  static const String key = "favorite_movies";

  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? [];
  }

  static Future<void> toggleFavorite(String imdbID) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> fav = prefs.getStringList(key) ?? [];

    if (fav.contains(imdbID)) {
      fav.remove(imdbID);
    } else {
      fav.add(imdbID);
    }

    await prefs.setStringList(key, fav);
  }

  static Future<bool> isFavorite(String imdbID) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> fav = prefs.getStringList(key) ?? [];
    return fav.contains(imdbID);
  }
}
