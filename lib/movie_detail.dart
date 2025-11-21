import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';


class MovieDetailPage extends StatefulWidget {
  final String imdbID;

  const MovieDetailPage({super.key, required this.imdbID});

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  Map<String, dynamic>? movieDetail;
  bool isLoading = true;
  bool isError = false;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    fetchMovieDetail();
    checkIfFavorite();
  }

  Future<void> fetchMovieDetail() async {
    try {
      final url = Uri.parse(
          'https://www.omdbapi.com/?apikey=5b69bac2&i=${widget.imdbID}&plot=full');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['Response'] == 'True') {
          setState(() {
            movieDetail = data;
            isLoading = false;
          });
        } else {
          setState(() {
            isError = true;
            isLoading = false;
          });
        }
      } else {
        setState(() {
          isError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isError = true;
        isLoading = false;
      });
    }
  }

 Future<void> checkIfFavorite() async {
  final prefs = await SharedPreferences.getInstance();
  final favorites = prefs.getStringList('favorites') ?? [];

  setState(() {
    isFavorite = favorites.contains(widget.imdbID);
  });
}


  Future<void> toggleFavorite() async {
  final prefs = await SharedPreferences.getInstance();
  final favorites = prefs.getStringList('favorites') ?? [];

 
  if (isFavorite) {
    favorites.remove(widget.imdbID);
  } else {
    favorites.add(widget.imdbID);
  }

  await prefs.setStringList('favorites', favorites);

  setState(() {
    isFavorite = !isFavorite;
  });
}


  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.redAccent),
        ),
      );
    }

    if (isError || movieDetail == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text('Detail Film'),
        ),
        body: const Center(
          child: Text(
            '❌ Gagal memuat detail film.\nCoba lagi nanti.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ),
      );
    }

    final movie = movieDetail!;
    final poster = movie['Poster'] != null && movie['Poster'] != 'N/A'
        ? movie['Poster']
        : 'https://via.placeholder.com/400x600.png?text=No+Image';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(movie['Title']),
        actions: [
          IconButton(
            onPressed: toggleFavorite,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.redAccent : Colors.white,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background blur image
          Positioned.fill(
            child: Image.network(
              poster,
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.6),
              colorBlendMode: BlendMode.darken,
            ),
          ),

          // Movie detail content
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Movie Poster
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      poster,
                      height: 400,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title & Year
                Text(
                  "${movie['Title']} (${movie['Year']})",
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),

                // Genre & Info
                Row(
                  children: [
                    _buildTag(movie['Genre'] ?? '-'),
                    const SizedBox(width: 10),
                    _buildTag("⭐ ${movie['imdbRating'] ?? '-'}"),
                    const SizedBox(width: 10),
                    _buildTag(movie['Runtime'] ?? '-'),
                  ],
                ),
                const SizedBox(height: 20),

                // Release date
                Text(
                  "📅 Rilis: ${movie['Released'] ?? '-'}",
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 20),

                // Plot / Sinopsis
                const Text(
                  "Sinopsis",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  movie['Plot'] ?? 'Tidak ada sinopsis.',
                  style: const TextStyle(color: Colors.white70, height: 1.5),
                ),
                const SizedBox(height: 20),

                // Actors
                const Text(
                  "Aktor",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  movie['Actors'] ?? '-',
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 30),

                // Button Favorite
                Center(
                  child: ElevatedButton.icon(
                    onPressed: toggleFavorite,
                    icon: Icon(
                      isFavorite ? Icons.check : Icons.favorite_border,
                      color: Colors.white,
                    ),
                    label: Text(
                      isFavorite
                          ? 'Sudah Ditambahkan ke Favorit'
                          : 'Tambahkan ke Favorit',
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isFavorite ? Colors.redAccent.shade700 : Colors.red,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
    );
  }
}
