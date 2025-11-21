import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'movie_service.dart';
import 'movie_detail.dart';
import 'movie.dart';
import 'utils/favorite_manager.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  final MovieService _service = MovieService();
  List<Movie> _movies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    List<String> favIDs = await FavoriteManager.getFavorites();
    List<Movie> loaded = [];

    for (final id in favIDs) {
      final movie = await _service.getMovieDetail(id);
      if (movie != null) loaded.add(movie);
    }

    setState(() {
      _movies = loaded;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: Colors.red))
        : _movies.isEmpty
            ? const Center(
                child: Text("No favorite movies yet", style: TextStyle(color: Colors.white70)),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.7,
                ),
                itemCount: _movies.length,
                itemBuilder: (context, index) {
                  final movie = _movies[index];

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MovieDetailPage(imdbID: movie.imdbID),
                        ),
                      );
                    },
                    child: CachedNetworkImage(
                      imageUrl: movie.poster ??
                          "https://via.placeholder.com/200x300?text=No+Image",
                      fit: BoxFit.cover,
                    ),
                  );
                },
              );
  }
}
