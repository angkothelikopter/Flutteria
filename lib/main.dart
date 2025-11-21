import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'movie.dart';
import 'movie_detail.dart';
import 'movie_service.dart';
import 'auth/login_page.dart';
import 'utils/session_manager.dart';
import 'utils/favorite_manager.dart';
import 'favorite_page.dart';
import 'splash_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool loggedIn = await SessionManager.isLoggedIn();

  runApp(MovieApp(
    startPage: loggedIn ? const MainHomePage() : const LoginPage(),
  ));
}

class MovieApp extends StatelessWidget {
  final Widget startPage;
  const MovieApp({super.key, required this.startPage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ClassicMovieTV---Watch all your favorite classics!',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        colorScheme: const ColorScheme.dark(
          primary: Colors.red,
          secondary: Colors.orange,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A0A0A),
          elevation: 2,
          centerTitle: false,
        ),
      ),
       home: const SplashScreen(),
    );
  }
}

// 🎬 Main Home Page with Side Navigation + Logout Button + PROFILE BUTTON
class MainHomePage extends StatefulWidget {
  const MainHomePage({super.key});

  @override
  State<MainHomePage> createState() => _MainHomePageState();
}


class _MainHomePageState extends State<MainHomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    FeaturedMoviesPage(),
    SearchMoviesPage(),
     FavoritePage(),
  ];

  Future<void> _confirmLogout(BuildContext context) async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A0A0A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text(
            "Confirm Logout",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "Are you sure you want to log out?",
            style: TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text("Logout", style: TextStyle(color: Colors.grey)),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await SessionManager.logout();
      if (!context.mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        title: const Text(
          "ClassicMoviesTV",
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            letterSpacing: -0.5,
          ),
        ),

        /// 🔥 TOMBOL PROFILE DISISIPKAN DI SINI
        actions: [
          IconButton(
            icon: const Icon(Icons.person_rounded),
            tooltip: "Profile",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            },
          ),
          
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: "Logout",
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A0A0A),
              Color(0xFF2D0A0A),
              Color(0xFF0A0A0A),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: _pages[_currentIndex],
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.black.withOpacity(0.9),
              Colors.black.withOpacity(0.95),
            ],
          ),
          border: const Border(
            top: BorderSide(
              color: Color(0xFF2A0A0A),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Colors.red,
          unselectedItemColor: Colors.white54,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.local_fire_department_rounded),
              label: 'Featured',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded),
              label: 'Discover',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite),
  label: 'Favorites',
            ),
          ],
        ),
      ),
    );
  }
}

// 🔥 Featured Movies Page
class FeaturedMoviesPage extends StatefulWidget {
  const FeaturedMoviesPage({super.key});

  @override
  State<FeaturedMoviesPage> createState() => _FeaturedMoviesPageState();
}

class _FeaturedMoviesPageState extends State<FeaturedMoviesPage> {
  final MovieService _service = MovieService();
  final List<String> _featuredMovies = [
    "Patton",
    "Dr Strangelove",
    "Stalker",
    "Charge Of The Light Brigade",
    "Oh What A Lovely War",
    "Metropolis",
    "55 Days At Peking",
    "The Shining",
    "Psycho",
    "Night Of The Living Dead",
    "Twelve Angry Men",
  ];

  List<Movie> _movies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFeaturedMovies();
  }

  Future<void> _loadFeaturedMovies() async {
    setState(() => _loading = true);
    List<Movie> loaded = [];

    for (final title in _featuredMovies) {
      final result = await _service.searchMovies(title);
      if (result.isNotEmpty) loaded.add(result.first);
    }

    setState(() {
      _movies = loaded;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(
            child: CircularProgressIndicator(color: Colors.red, strokeWidth: 2),
          )
        : Padding(
            padding: const EdgeInsets.all(20),
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: _movies.length,
              itemBuilder: (context, index) {
                final movie = _movies[index];
                return FeaturedMovieCard(movie: movie, index: index);
              },
            ),
          );
  }
}

// 🎭 Featured Movie Card
class FeaturedMovieCard extends StatelessWidget {
  final Movie movie;
  final int index;

  const FeaturedMovieCard({super.key, required this.movie, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      height: 140,
      child: Row(
        children: [
          // Ranking Number
          Container(
            width: 40,
            alignment: Alignment.topCenter,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Colors.white.withOpacity(0.3),
              ),
            ),
          ),

          // Movie Poster
          Container(
            width: 70,
            height: 105,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(2, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: movie.poster ??
                    'https://via.placeholder.com/200x300?text=No+Image',
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(color: Colors.red, strokeWidth: 2),
                ),
                errorWidget: (context, url, error) => const Icon(
                  Icons.movie_creation_rounded,
                  color: Colors.white24,
                  size: 40,
                ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Movie Info + Favorite Button
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Title & Year
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.red.withOpacity(0.5)),
                      ),
                      child: Text(
                        movie.year,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                // ❤️ Favorite Button
                Align(
                  alignment: Alignment.bottomRight,
                  child: StatefulBuilder(
                    builder: (context, setInnerState) {
                      return FutureBuilder<bool>(
                        future: FavoriteManager.isFavorite(movie.imdbID),
                        builder: (context, snapshot) {
                          final bool isFav = snapshot.data ?? false;

                          return IconButton(
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: Colors.red,
                              size: 28,
                            ),
                            onPressed: () async {
                              await FavoriteManager.toggleFavorite(movie.imdbID);
                              setInnerState(() {}); // Refresh icon
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// 🔍 Search / Discover Movies Page
class SearchMoviesPage extends StatefulWidget {
  const SearchMoviesPage({super.key});

  @override
  State<SearchMoviesPage> createState() => _SearchMoviesPageState();
}

class _SearchMoviesPageState extends State<SearchMoviesPage> {
  final MovieService _service = MovieService();
  final TextEditingController _controller = TextEditingController();
  List<Movie> _movies = [];
  bool _loading = false;

  Future<void> _search() async {
    if (_controller.text.isEmpty) return;
    setState(() => _loading = true);
    final results = await _service.searchMovies(_controller.text);
    setState(() {
      _movies = results;
      _loading = false;
    });
  }
  

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            controller: _controller,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Search movie title...",
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
              prefixIcon: const Icon(Icons.search, color: Colors.white54),
              filled: true,
              fillColor: const Color(0xFF1A1A1A),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onSubmitted: (_) => _search(),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.red, strokeWidth: 2),
                  )
                : _movies.isEmpty
                    ? const Center(
                        child: Text("No movies found",
                            style: TextStyle(color: Colors.white70)),
                      )
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.75,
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
                                  'https://via.placeholder.com/200x300?text=No+Image',
                              fit: BoxFit.cover,
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// 🔵 PROFILE PAGE — disisipkan bagian paling bawah
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("About This App"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo Aplikasi
            const Icon(
              Icons.movie_filter_rounded,
              size: 120,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 20),

            // Judul Aplikasi
            const Text(
              "ClassicMoviesTV",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),

            const Text(
              "Aplikasi pencarian film yang menggunakan OMDb API untuk menampilkan informasi seperti judul, tahun, rating, genre, dan detail lainnya.",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // Informasi Developer
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: const [
                  Text(
                    "Developer",
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Dibuat untuk latihan Flutter dan konsumsi API.\n"
                    "Aplikasi ini dikembangkan sebagai proyek belajar.",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Info Versi
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: const [
                  Text(
                    "Version",
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "ClassicMoviesTV v1.0",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            const Text(
              "© 2025 ClassicMoviesTV .v0234 – All Rights Reserved",
              style: TextStyle(
                color: Colors.white38,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

