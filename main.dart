// main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'dart:ui';
import 'dart:math' as math; // For random data and colors

// -----------------------------------------------------------------
// !!! REQUIRED CODE GENERATION PARTS !!!
// The code generation command must be run to create these files:
// flutter pub run build_runner watch
// -----------------------------------------------------------------
part 'main.g.dart';
part 'main.freezed.dart';

// ---------------------------------
// 1. DATA MODELS (Using Freezed & JSON Serialization)
// ---------------------------------

/// Base Movie Model
@freezed
class Movie with _$Movie {
  const factory Movie({
    required int id,
    required String title,
    required String overview,
    @JsonKey(name: 'poster_path') required String? posterPath,
    @JsonKey(name: 'vote_average') required double voteAverage,
    @JsonKey(name: 'release_date') required String releaseDate,
  }) = _Movie;

  factory Movie.fromJson(Map<String, dynamic> json) => _$MovieFromJson(json);
}

/// Top-Level Response Model
@freezed
class MovieResponse with _$MovieResponse {
  const factory MovieResponse({@Default([]) List<Movie> results}) =
      _MovieResponse;

  factory MovieResponse.fromJson(Map<String, dynamic> json) =>
      _$MovieResponseFromJson(json);
}

/// Credit Model (Cast/Crew)
@freezed
class Credit with _$Credit {
  const factory Credit({
    required int id,
    required String name,
    @Default('Unknown') String job,
    @Default('Unknown') String character,
    @JsonKey(name: 'profile_path') String? profilePath,
    @Default('en') String language, // Used for mock language in drawer
  }) = _Credit;

  factory Credit.fromJson(Map<String, dynamic> json) => _$CreditFromJson(json);
}

/// Review Model (CORRECTED: rating must be defaultable if not in raw JSON)
@freezed
class Review with _$Review {
  const factory Review({
    required String id,
    required String author,
    required String content,
    @Default(0.0)
    double rating, // Default value handles missing field in raw API response
  }) = _Review;

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
}

// --- Aggregated Detail Model ---
class MovieDetail {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final double voteAverage;
  final String releaseDate;
  final List<String> genres;
  final List<Credit> cast;
  final List<Credit> crew;
  final List<Review> reviews;
  final List<String> songs;

  const MovieDetail({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.voteAverage,
    required this.releaseDate,
    required this.genres,
    this.cast = const [],
    this.crew = const [],
    this.reviews = const [],
    this.songs = const [],
  });

  factory MovieDetail.fromResponses(
    Map<String, dynamic> detailsData,
    Map<String, dynamic> creditsData,
    Map<String, dynamic> reviewsData,
  ) {
    final genres = (detailsData['genres'] as List)
        .map((g) => g['name'] as String)
        .toList();

    final cast = (creditsData['cast'] as List)
        .map(
          (c) => Credit.fromJson({...c as Map<String, dynamic>, 'job': 'Cast'}),
        )
        .toList();
    final crew = (creditsData['crew'] as List)
        .map((c) => Credit.fromJson(c as Map<String, dynamic>))
        .toList();

    // Process reviews and add a mock rating based on movie vote average
    final rawReviews = reviewsData['results'] as List;

    final reviews = rawReviews.map((r) {
      // Parse the raw review (rating is 0.0 here)
      final review = Review.fromJson(r as Map<String, dynamic>);

      // Calculate mock rating (using explicit double types for math functions)
      final movieRating =
          (detailsData['vote_average'] as num?)?.toDouble() ?? 0.0;
      final mockRating = math.min<double>(
        10.0,
        math.max<double>(
          0.0,
          movieRating + (math.Random().nextDouble() * 2 - 1),
        ),
      );

      // Apply the calculated rating using copyWith
      return review.copyWith(rating: (mockRating / 2));
    }).toList(); // The type is inferred correctly now

    final mockSongs = [
      'The Opening Track',
      'Love in the Air',
      'The Chase Theme',
      'The Grand Finale',
    ];

    return MovieDetail(
      id: detailsData['id'] as int,
      title: detailsData['title'] as String,
      overview: detailsData['overview'] as String? ?? 'No overview available.',
      posterPath: detailsData['poster_path'] as String?,
      voteAverage: (detailsData['vote_average'] as num?)?.toDouble() ?? 0.0,
      releaseDate: detailsData['release_date'] as String? ?? 'N/A',
      genres: genres,
      cast: cast.where((c) => c.profilePath != null).take(10).toList(),
      crew: crew,
      reviews: reviews
          .cast<Review>()
          .take(5)
          .toList(), // Limit to 5 reviews, cast for safety
      songs: detailsData['id'] % 3 == 0 ? mockSongs.sublist(0, 2) : mockSongs,
    );
  }
}

// ---------------------------------
// 2. API SERVICE
// ---------------------------------

const String _kImageBaseUrl = 'https://image.tmdb.org/t/p/';
const String _kBaseUrl = 'https://api.themoviedb.org/3';

// UPDATED: Added more languages for testing Request 4 & 5
const List<String> availableLanguages = [
  'en-US',
  'es-ES',
  'fr-FR',
  'hi-IN',
  'ja-JP',
  'pt-BR',
];

class MovieApiService {
  final Dio _dio;
  // NOTE: Your API key is visible here. In a real app, this should be hidden (e.g., in a .env file).
  static const String _apiKey = 'f7433d3e10b71ba485ee539bc8c65e62';
  final String currentLanguage; // Dependency for API calls

  MovieApiService(this._dio, this.currentLanguage);

  Future<List<Movie>> getPopularMovies() async {
    return _fetchMovies('/movie/popular');
  }

  // NEW: Fetch movies by actor (Mocked using popular movies for simplicity)
  Future<List<Movie>> getMoviesByActor(String actorName) async {
    await Future.delayed(
      const Duration(milliseconds: 500),
    ); // Simulate network delay
    // In a real scenario, this would call /discover/movie with the actor's ID
    final allMovies = await getPopularMovies();
    // Mock filter by initial of the actor's name
    return allMovies
        .where(
          (m) => m.title.toLowerCase().contains(
                actorName.split(' ').first.toLowerCase(),
              ),
        )
        .toList();
  }

  // Helper function to fetch a list of actors for the drawer (Request 2)
  Future<List<Credit>> fetchActorsForMovie(int movieId) async {
    try {
      final response = await _dio.get(
        '$_kBaseUrl/movie/$movieId/credits',
        queryParameters: {'api_key': _apiKey},
      );

      final cast = (response.data['cast'] as List)
          .map(
            (c) =>
                Credit.fromJson({...c as Map<String, dynamic>, 'job': 'Cast'}),
          )
          .toList();

      // Filter for actors with a profile photo and limit to a reasonable number
      final actors = cast.where((c) => c.profilePath != null).take(30).toList();

      // Mock 'all languages' by adding a language tag to the returned actors
      return actors.map((c) {
        final index = c.id % availableLanguages.length;
        final langCode = availableLanguages[index];
        final parts = langCode.split('-');
        final lang = parts[0].toUpperCase();
        return c.copyWith(language: lang);
      }).toList();
    } on DioException {
      rethrow;
    }
  }

  Future<List<Movie>> searchMovies(String query) async {
    if (query.isEmpty) return getPopularMovies();
    // Use selected language for search results (Request 5)
    return _fetchMovies('/search/movie', query: query);
  }

  // NEW: Mock series search by using movie search (TMDb separates Movie and TV APIs)
  Future<List<Movie>> searchSeries(String query) async {
    // In a real application, this would call /search/tv
    return _fetchMovies('/search/movie', query: query);
  }

  Future<List<Movie>> _fetchMovies(String path, {String? query}) async {
    try {
      final response = await _dio.get(
        '$_kBaseUrl$path',
        queryParameters: {
          'api_key': _apiKey,
          'language': currentLanguage, // Use selected language (Request 5)
          if (query != null) 'query': query,
        },
      );
      final movieResponse = MovieResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      return movieResponse.results;
    } on DioException {
      rethrow;
    }
  }

  Future<MovieDetail> getMovieDetails(int movieId) async {
    try {
      // Pass language to details and credits requests (Request 1)
      final detailsFuture = _dio.get(
        '$_kBaseUrl/movie/$movieId',
        queryParameters: {'api_key': _apiKey, 'language': currentLanguage},
      );
      final creditsFuture = _dio.get(
        '$_kBaseUrl/movie/$movieId/credits',
        queryParameters: {'api_key': _apiKey},
      ); // Credits usually don't need language
      final reviewsFuture = _dio.get(
        '$_kBaseUrl/movie/$movieId/reviews',
        queryParameters: {'api_key': _apiKey},
      );

      final responses = await Future.wait([
        detailsFuture,
        creditsFuture,
        reviewsFuture,
      ]);

      return MovieDetail.fromResponses(
        responses[0].data as Map<String, dynamic>,
        responses[1].data as Map<String, dynamic>,
        responses[2].data as Map<String, dynamic>,
      );
    } on DioException {
      rethrow;
    }
  }

  static String getImageUrl(String? path, {String size = 'w500'}) {
    if (path == null)
      return 'https://placehold.co/500x750/121212/ffffff?text=No+Poster';
    return '$_kImageBaseUrl$size$path';
  }

  static String getProfileImageUrl(String? path) {
    if (path == null)
      return 'https://placehold.co/200x200/444444/ffffff?text=No+Photo';
    return '$_kImageBaseUrl/w185$path';
  }
}

// ---------------------------------
// 3. RIVERPOD STATE MANAGEMENT
// ---------------------------------

// === Locale/Language State (Request 4 & 5) ===
// @riverpod annotations require running build_runner
@Riverpod(keepAlive: true)
class LocaleNotifier extends _$LocaleNotifier {
  @override
  Locale build() {
    return const Locale('en', 'US');
  }

  void setLocale(String langCode, String countryCode) {
    state = Locale(langCode, countryCode);
  }
}
// ===============================================

// Standard Dio Provider
@riverpod
Dio dio(DioRef ref) => Dio();

// API Service Provider (Now depends on the selected language)
@riverpod
MovieApiService movieApiService(MovieApiServiceRef ref) {
  final locale = ref.watch(localeNotifierProvider);
  final langCode = locale.toString().replaceFirst('_', '-');
  return MovieApiService(ref.watch(dioProvider), langCode);
}

// === List State Notifiers (Request 4 & 5) ===

// 1. Movie List (Home Screen)
@riverpod
class MovieList extends _$MovieList {
  late final MovieApiService _apiService;
  String _currentQuery = '';

  @override
  FutureOr<List<Movie>> build() {
    _apiService = ref.watch(movieApiServiceProvider);
    return _loadPopularMovies();
  }

  Future<List<Movie>> _loadPopularMovies() async {
    try {
      return await _apiService.getPopularMovies();
    } catch (e) {
      // Return empty list on failure to prevent crashing the whole app
      print('Error loading popular movies: $e');
      return [];
    }
  }

  Future<void> searchMovies(String query) async {
    if (_currentQuery == query.trim()) return;

    _currentQuery = query.trim();
    state = const AsyncValue.loading();

    try {
      final movies = await _apiService.searchMovies(_currentQuery);
      state = AsyncValue.data(movies);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// 2. Series List (Placeholder for Series Tab)
@riverpod
class SeriesList extends _$SeriesList {
  late final MovieApiService _apiService;
  String _currentQuery = '';

  @override
  FutureOr<List<Movie>> build() async {
    _apiService = ref.watch(movieApiServiceProvider);
    return []; // Start empty or load popular series
  }

  Future<void> searchSeries(String query) async {
    _currentQuery = query.trim();
    state = const AsyncValue.loading();

    try {
      // Using movie search as a mock for series search
      final series = await _apiService.searchSeries(_currentQuery);
      state = AsyncValue.data(series);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// 3. Full Movies List (Placeholder for Movies Tab)
@riverpod
class AllMoviesList extends _$AllMoviesList {
  late final MovieApiService _apiService;
  String _currentQuery = '';

  @override
  FutureOr<List<Movie>> build() async {
    _apiService = ref.watch(movieApiServiceProvider);
    // Load popular movies initially
    return _apiService.getPopularMovies();
  }

  Future<void> searchAllMovies(String query) async {
    _currentQuery = query.trim();
    state = const AsyncValue.loading();

    try {
      final movies = await _apiService.searchMovies(_currentQuery);
      state = AsyncValue.data(movies);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
// ===============================================

// Movie Detail FutureProvider (Family)
@riverpod
Future<MovieDetail> movieDetail(MovieDetailRef ref, int movieId) async {
  final apiService = ref.watch(movieApiServiceProvider);
  return apiService.getMovieDetails(movieId);
}

// All Actors Provider for the Drawer & Filtering (Request 3)
@Riverpod(keepAlive: true)
class GlobalActorList extends _$GlobalActorList {
  String _currentQuery = '';

  @override
  FutureOr<List<Credit>> build() async {
    final apiService = ref.watch(movieApiServiceProvider);
    try {
      // Fetch a large list of actors once (Inception ID)
      final allActors = await apiService.fetchActorsForMovie(27205);
      return allActors;
    } catch (e) {
      print('Error loading global actors: $e');
      return [];
    }
  }

  // Filter the existing list based on the search query (Request 3)
  void filterActors(String query) async {
    _currentQuery = query.trim().toLowerCase();

    // Check if the current state holds data
    if (state.hasValue) {
      final allActors = state.value!;

      // If query is empty, revert to the full list (which is the initial state value)
      if (_currentQuery.isEmpty) {
        // Rebuild state with the initial, un-filtered list from the future property
        state = AsyncValue.data(await future);
        return;
      }

      final filteredList = allActors.where((actor) {
        return actor.name.toLowerCase().contains(_currentQuery);
      }).toList();

      state = AsyncValue.data(filteredList);
    } else if (!state.isLoading) {
      // Re-trigger load if it failed but we're trying to search
      await future;
      filterActors(query); // Re-run filter on newly loaded data
    }
  }
}

// NEW: Actor's Movies FutureProvider (Mock for Request 6)
@riverpod
Future<List<Movie>> actorMovies(ActorMoviesRef ref, String actorName) async {
  final apiService = ref.watch(movieApiServiceProvider);
  return apiService.getMoviesByActor(actorName);
}

// ---------------------------------
// 4. UI COMPONENTS
// ---------------------------------

/// Main Application Widget (Themed)
class MovieExplorerApp extends ConsumerWidget {
  const MovieExplorerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeNotifierProvider);

    // Convert to Locale objects for Flutter's supportedLocales
    final locales = availableLanguages.map((e) {
      final parts = e.split('-');
      return Locale(parts[0], parts[1]);
    }).toList();

    return MaterialApp(
      title: 'Movie Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.red[700],
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          color: Colors.black,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        textTheme: TextTheme(
          headlineMedium: const TextStyle(color: Colors.white),
          titleLarge: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: const TextStyle(color: Colors.white70),
          bodyMedium: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        cardColor: Colors.grey[900],
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.red,
          brightness: Brightness.dark,
          backgroundColor: Colors.black,
        ).copyWith(secondary: Colors.red[700]),
      ),
      locale: locale,
      supportedLocales: locales, // Use the generated list
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const MainTabScreen(),
    );
  }
}

// === Search Bar Widget (Reused across multiple screens for Requests 3, 4, 5) ===
class CustomSearchBar extends ConsumerStatefulWidget
    implements PreferredSizeWidget {
  final String hintText;
  final Function(String) onSearchSubmitted;
  final bool autofocus;

  const CustomSearchBar({
    super.key,
    required this.hintText,
    required this.onSearchSubmitted,
    this.autofocus = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60.0);

  @override
  ConsumerState<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends ConsumerState<CustomSearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {}); // Rebuild to show/hide clear icon
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearch() {
    widget.onSearchSubmitted(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: TextField(
        controller: _controller,
        onSubmitted: (_) => _onSearch(),
        autofocus: widget.autofocus,
        style: const TextStyle(color: Colors.white),
        cursorColor: Colors.red,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(color: Colors.grey[600]),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    _controller.clear();
                    _onSearch(); // Trigger search with empty query
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.grey[900],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
        ),
      ),
    );
  }
}
// ===========================================

// === Screens for Requests 4 & 5 ===

class SeriesListScreen extends ConsumerWidget {
  const SeriesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Correct usage of generated provider
    final seriesAsync = ref.watch(seriesListProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text(
              'TV SERIES (All Languages)',
              style: TextStyle(color: Colors.red),
            ),
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: Colors.black,
            // Request 4: Search bar for series
            bottom: CustomSearchBar(
              hintText: 'Search TV Series in any language...',
              onSearchSubmitted: (query) {
                // Correct usage of generated notifier
                ref.read(seriesListProvider.notifier).searchSeries(query);
              },
            ),
          ),
          seriesAsync.when(
            data: (series) => SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.6,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = series[index];
                  return MovieCard(movie: item);
                }, childCount: series.length),
              ),
            ),
            loading: () => const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: Colors.red),
              ),
            ),
            error: (e, s) => SliverFillRemaining(
              child: Center(
                child: Text(
                  'Error loading series: $e',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MoviesListScreenPlaceholder extends ConsumerWidget {
  const MoviesListScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Correct usage of generated provider
    final moviesAsync = ref.watch(allMoviesListProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text(
              'ALL MOVIES (Any Language)',
              style: TextStyle(color: Colors.red),
            ),
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: Colors.black,
            // Request 5: Search bar for all movies
            bottom: CustomSearchBar(
              hintText: 'Search Movies in any language...',
              onSearchSubmitted: (query) {
                // Correct usage of generated notifier
                ref.read(allMoviesListProvider.notifier).searchAllMovies(query);
              },
            ),
          ),
          moviesAsync.when(
            data: (movies) => SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.6,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = movies[index];
                  return MovieCard(movie: item);
                }, childCount: movies.length),
              ),
            ),
            loading: () => const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: Colors.red),
              ),
            ),
            error: (e, s) => SliverFillRemaining(
              child: Center(
                child: Text(
                  'Error loading movies: $e',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// =================================================================

/// Main Screen with Bottom Navigation
class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});

  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static final List<Widget> _widgetOptions = <Widget>[
    const MovieListScreen(), // 0: Home/Recommended Movies
    const SeriesListScreen(), // 1: Series (Request 4)
    const SizedBox.shrink(), // 2: Placeholder for large central button
    const MoviesListScreenPlaceholder(), // 3: Movies (Full List) (Request 5)
    const SettingsScreen(), // 4: Settings/Sign Out Placeholder
  ];

  void _onItemTapped(int index) {
    if (index == 2) return;

    if (index == 4) {
      _scaffoldKey.currentState?.openEndDrawer();
      setState(() => _selectedIndex = 0);
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      endDrawer: const SettingsDrawer(),
      body: IndexedStack(index: _selectedIndex, children: _widgetOptions),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontSize: 10),
        unselectedLabelStyle: const TextStyle(fontSize: 10),
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(
            // 1. Home Icon (Replaced with outlined)
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            // 2. Series Icon (Replaced with Explore/Search/TV)
            icon: Icon(Icons.explore_outlined),
            label: 'Series',
          ),
          BottomNavigationBarItem(
            // 3. Central Logo (Kept as is for the large N look)
            icon: Padding(
              padding: const EdgeInsets.only(bottom: 2.0),
              child: Icon(Icons.favorite, size: 30, color: Colors.red[700]),
            ),
            label: '',
          ),
          const BottomNavigationBarItem(
            // 4. Movies/My Netflix Icon (Replaced with downloads/My Netflix folder icon)
            icon: Icon(Icons.folder_open_outlined),
            label: 'Movies',
          ),
          const BottomNavigationBarItem(
            // 5. Settings/Profile Icon (Replaced logout with user icon)
            icon: Icon(Icons.person_outline),
            label: 'Setting', // Label changed to match image style
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

/// Placeholder Screen for Settings
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: const Text('Settings', style: TextStyle(color: Colors.red)),
          backgroundColor: Colors.black,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: () {
                Scaffold.of(context).openEndDrawer();
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        SliverFillRemaining(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'This screen is a placeholder. Settings are available via the right-side drawer.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      Scaffold.of(context).openEndDrawer();
                    },
                    icon: const Icon(Icons.settings),
                    label: const Text('Open Settings Drawer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Settings Drawer Widget
class SettingsDrawer extends ConsumerWidget {
  const SettingsDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Correct usage of generated provider/notifier
    final actorsAsync = ref.watch(globalActorListProvider);
    final actorNotifier = ref.read(globalActorListProvider.notifier);
    final currentLocale = ref.watch(localeNotifierProvider);
    final localeNotifier = ref.read(localeNotifierProvider.notifier);

    return Drawer(
      backgroundColor: Colors.black,
      width: 300,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.red[700]),
            child: const Text(
              'User Settings & Profiles',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Language Selection Implementation (Request 5)
          ListTile(
            leading: const Icon(Icons.language, color: Colors.white70),
            title: Text(
              'Language (${currentLocale.languageCode.toUpperCase()}-${currentLocale.countryCode})',
              style: const TextStyle(color: Colors.white),
            ),
            trailing: const Icon(Icons.arrow_drop_down, color: Colors.white),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => SimpleDialog(
                  title: const Text('Select Language'),
                  backgroundColor: Colors.grey[900],
                  children: availableLanguages.map((langCode) {
                    final parts = langCode.split('-');
                    return SimpleDialogOption(
                      onPressed: () {
                        localeNotifier.setLocale(parts[0], parts[1]);
                        Navigator.pop(context);
                      },
                      child: Text(
                        '${parts[0].toUpperCase()}-${parts[1]}',
                        style: TextStyle(
                          color: langCode ==
                                  currentLocale.toString().replaceFirst(
                                        '_',
                                        '-',
                                      )
                              ? Colors.red
                              : Colors.white70,
                          fontWeight: langCode ==
                                  currentLocale.toString().replaceFirst(
                                        '_',
                                        '-',
                                      )
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
          const Divider(color: Colors.white10),
          // Request 3: Search Bar for All Actors
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Search All Actors (Global)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
            ),
          ),
          CustomSearchBar(
            hintText: 'Search actors globally...',
            autofocus: false,
            onSearchSubmitted: (query) {
              actorNotifier.filterActors(query);
            },
          ),

          Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 10, bottom: 8),
            child: Text(
              'Results:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),

          // Request 3 & 6: Display Filtered Actors
          actorsAsync.when(
            loading: () => const Center(
              child: SizedBox(
                height: 120,
                child: CircularProgressIndicator(
                  color: Colors.red,
                  strokeWidth: 2,
                ),
              ),
            ),
            error: (err, st) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Failed to load actors: ${err.toString().split(':')[0]}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            data: (actors) => SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: actors.length,
                itemBuilder: (context, index) {
                  final actor = actors[index];
                  final profileUrl = MovieApiService.getProfileImageUrl(
                    actor.profilePath,
                  );

                  // Wrap actor card in a GestureDetector for navigation (Request 6)
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context); // Close drawer
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ActorDetailScreen(actor: actor),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: Column(
                        children: [
                          ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: profileUrl,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[800],
                                width: 60,
                                height: 60,
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.white54,
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[800],
                                width: 60,
                                height: 60,
                                child: const Icon(
                                  Icons.person_off,
                                  color: Colors.white54,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 60,
                            child: Text(
                              actor.name.split(' ').first,
                              textAlign: TextAlign.center,
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(fontSize: 10),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(
                            width: 60,
                            child: Text(
                              '(${actor.language})', // Display mock language
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 9,
                                    color: Colors.redAccent,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const Divider(
            color: Colors.white10,
            indent: 16,
            endIndent: 16,
            height: 30,
          ),
          // Sign Out Logic
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.red),
            title: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('User Signed Out (Mock Action)')),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// NEW: Actor Detail Screen (Request 6)
class ActorDetailScreen extends ConsumerWidget {
  final Credit actor;
  const ActorDetailScreen({super.key, required this.actor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Correct usage of generated provider
    final moviesAsync = ref.watch(actorMoviesProvider(actor.name));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${actor.name}\'s Filmography',
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: Colors.black,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: MovieApiService.getProfileImageUrl(
                          actor.profilePath,
                        ),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[800],
                          width: 100,
                          height: 100,
                          child: const Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.white54,
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[800],
                          width: 100,
                          height: 100,
                          child: const Icon(
                            Icons.person_off,
                            size: 50,
                            color: Colors.white54,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      actor.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  Center(
                    child: Text(
                      'Known For: ${actor.job}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const Divider(color: Colors.white10, height: 30),
                  Text(
                    'Known Movies:',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
          // Display the actor's movies (Request 6)
          moviesAsync.when(
            loading: () => const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: Colors.red),
              ),
            ),
            error: (e, s) => SliverToBoxAdapter(
              child: Center(
                child: Text(
                  'Failed to load movies: ${e.toString().split(':')[0]}',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
            data: (movies) {
              if (movies.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 50.0),
                      child: Text(
                        'No known movies found.',
                        style: TextStyle(color: Colors.white54),
                      ),
                    ),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.5,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    return MovieCard(
                      movie: movies[index],
                      cardType: MovieCardType.standard,
                    );
                  }, childCount: movies.length),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Movie Card Widget (Updated with Play Icon - Request 2)
enum MovieCardType { standard, hero, rank }

class MovieCard extends StatelessWidget {
  final Movie movie;
  final MovieCardType cardType;
  final int? rank;

  const MovieCard({
    super.key,
    required this.movie,
    this.cardType = MovieCardType.standard,
    this.rank,
  });

  @override
  Widget build(BuildContext context) {
    final bool isHero = cardType == MovieCardType.hero;
    final double cardWidth = isHero ? 140 : 100;
    final double cardHeight = isHero ? 200 : 150;

    // Check if the movie has a poster path
    final hasPoster = movie.posterPath != null;
    final imageUrl = MovieApiService.getImageUrl(
      movie.posterPath,
      size: isHero ? 'w300' : 'w185',
    );

    return GestureDetector(
      onTap: () {
        // Navigate to the new Detail Screen (Request 1)
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MovieDetailScreen(movieId: movie.id),
          ),
        );
      },
      child: Container(
        width: cardWidth,
        margin: cardType == MovieCardType.rank
            ? EdgeInsets.zero
            : const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: cardWidth,
                    height: cardHeight,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: cardWidth,
                      height: cardHeight,
                      color: Colors.grey[900],
                      child: const Center(
                        child: Icon(Icons.image, color: Colors.white38),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: cardWidth,
                      height: cardHeight,
                      color: Colors.grey[900],
                      child: const Center(
                        child: Icon(Icons.movie, color: Colors.white38),
                      ),
                    ),
                  ),
                ),
                // Play Button Overlay (Request 2)
                if (hasPoster)
                  Positioned.fill(
                    child: Center(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: const Icon(
                          Icons
                              .play_circle_fill_rounded, // Better icon for play
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                if (rank != null)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.8),
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(8),
                        ),
                      ),
                      child: Text(
                        '#$rank',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (!isHero)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  movie.title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Row of Movie Cards
class MovieRow extends StatelessWidget {
  final String title;
  final List<Movie> movies;
  final MovieCardType cardType;

  const MovieRow({
    super.key,
    required this.title,
    required this.movies,
    this.cardType = MovieCardType.standard,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12.0, bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            height: cardType == MovieCardType.hero ? 220 : 180,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final movie = movies[index];
                if (cardType == MovieCardType.rank) {
                  return MovieCard(
                    movie: movie,
                    cardType: MovieCardType.rank,
                    rank: index + 1,
                  );
                }
                return MovieCard(movie: movie, cardType: cardType);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Home Screen with all the movie rows
class MovieListScreen extends ConsumerWidget {
  const MovieListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moviesAsyncValue = ref.watch(movieListProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text(
              'MOVIE EXPLORER',
              style: TextStyle(color: Colors.red),
            ),
            centerTitle: false,
            automaticallyImplyLeading: false,
            floating: true,
            pinned: false,
            backgroundColor: Colors.black,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () {
                  Scaffold.of(context).openEndDrawer();
                },
              ),
              const SizedBox(width: 8),
            ],
            // Request 1: Search Bar for Home Screen
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60.0),
              child: CustomSearchBar(
                hintText: 'Search popular movies...',
                onSearchSubmitted: (query) {
                  ref.read(movieListProvider.notifier).searchMovies(query);
                },
              ),
            ),
          ),
          // Sliver content for movies
          SliverList(
            delegate: SliverChildListDelegate([
              moviesAsyncValue.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.red),
                ),
                error: (err, stack) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Error: ${err.toString().split(':')[0]}\nCheck your API key and connection.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                ),
                data: (movies) {
                  if (movies.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 50.0),
                        child: Text(
                          'No movies found matching your search or API call failed.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    );
                  }

                  // Split list for different rows
                  final heroMovies = movies.take(5).toList();
                  final top10Movies = movies.skip(5).take(10).toList();
                  final animationMovies = movies.skip(15).take(5).toList();
                  final continueWatching = movies.take(4).toList();

                  return Column(
                    children: [
                      MovieRow(
                        title: 'New Releases',
                        movies: heroMovies,
                        cardType: MovieCardType.hero,
                      ),
                      MovieRow(
                        title: 'Top 10 Movies in Netflix Today',
                        movies: top10Movies,
                        cardType: MovieCardType.rank,
                      ),
                      MovieRow(
                        title: 'Continue Watching',
                        movies: continueWatching,
                        cardType: MovieCardType.standard,
                      ),
                      MovieRow(
                        title: 'Animation',
                        movies: animationMovies,
                        cardType: MovieCardType.standard,
                      ),
                    ],
                  );
                },
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

// === NEW: Movie Detail Screen (Request 1) ===

class MovieDetailScreen extends ConsumerWidget {
  final int movieId;
  const MovieDetailScreen({super.key, required this.movieId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the detail provider (Request 1)
    final detailAsync = ref.watch(movieDetailProvider(movieId));

    return Scaffold(
      backgroundColor: Colors.black,
      body: detailAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: Colors.red)),
        error: (e, s) => Center(
          child: Text(
            'Failed to load movie details: ${e.toString().split(':')[0]}',
            style: const TextStyle(color: Colors.red),
          ),
        ),
        data: (detail) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 400.0,
              pinned: true,
              backgroundColor: Colors.black,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(detail.title, style: const TextStyle(fontSize: 16)),
                background: CachedNetworkImage(
                  imageUrl: MovieApiService.getImageUrl(
                    detail.posterPath,
                    size: 'w780',
                  ),
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[900],
                    child: const Icon(
                      Icons.movie,
                      color: Colors.white54,
                      size: 50,
                    ),
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildListDelegate([
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Vote Average (Public Feedback)
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.yellow,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${detail.voteAverage.toStringAsFixed(1)}/10',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(width: 16),
                          Text(
                            '(${detail.releaseDate.split('-').first})',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Genres (Request 1)
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 4.0,
                        children: detail.genres
                            .map(
                              (genre) => Chip(
                                label: Text(
                                  genre,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.red[700],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        detail.overview,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),

                      const Divider(height: 30, color: Colors.white10),

                      // Cast Section
                      Text(
                        'Top Cast',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: detail.cast.length,
                          itemBuilder: (context, index) {
                            final actor = detail.cast[index];
                            return Padding(
                              padding: const EdgeInsets.only(right: 12.0),
                              child: Column(
                                children: [
                                  ClipOval(
                                    child: CachedNetworkImage(
                                      imageUrl:
                                          MovieApiService.getProfileImageUrl(
                                        actor.profilePath,
                                      ),
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(
                                        width: 60,
                                        height: 60,
                                        color: Colors.grey[800],
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Container(
                                        width: 60,
                                        height: 60,
                                        color: Colors.grey[800],
                                        child: const Icon(
                                          Icons.person,
                                          color: Colors.white54,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  SizedBox(
                                    width: 60,
                                    child: Text(
                                      actor.name.split(' ').first,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(fontSize: 10),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      const Divider(height: 30, color: Colors.white10),

                      // Reviews Section (Public Feedback - Request 1)
                      Text(
                        'Public Reviews (${detail.reviews.length})',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      if (detail.reviews.isEmpty)
                        const Text(
                          'No reviews available.',
                          style: TextStyle(color: Colors.white54),
                        ),
                      ...detail.reviews
                          .map(
                            (review) => Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: Card(
                                color: Colors.grey[900],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'By ${review.author}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.star,
                                                color: Colors.amber,
                                                size: 16,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                review.rating.toStringAsFixed(
                                                  1,
                                                ),
                                                style: const TextStyle(
                                                  color: Colors.amber,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        review.content,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium,
                                        maxLines: 5,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),

                      const SizedBox(height: 50), // Final padding
                    ],
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------
// 5. APPLICATION ENTRYPOINT
// ---------------------------------

void main() {
  // Ensure that WidgetsFlutterBinding is initialized before running the app
  WidgetsFlutterBinding.ensureInitialized();

  // Wrap the entire application in ProviderScope to enable Riverpod
  runApp(
    const ProviderScope(
      child: MovieExplorerApp(), // Your main MaterialApp widget
    ),
  );
}
