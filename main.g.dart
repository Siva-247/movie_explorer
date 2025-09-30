// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'main.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MovieImpl _$$MovieImplFromJson(Map<String, dynamic> json) => _$MovieImpl(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      overview: json['overview'] as String,
      posterPath: json['poster_path'] as String?,
      voteAverage: (json['vote_average'] as num).toDouble(),
      releaseDate: json['release_date'] as String,
    );

Map<String, dynamic> _$$MovieImplToJson(_$MovieImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'overview': instance.overview,
      'poster_path': instance.posterPath,
      'vote_average': instance.voteAverage,
      'release_date': instance.releaseDate,
    };

_$MovieResponseImpl _$$MovieResponseImplFromJson(Map<String, dynamic> json) =>
    _$MovieResponseImpl(
      results: (json['results'] as List<dynamic>?)
              ?.map((e) => Movie.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$MovieResponseImplToJson(_$MovieResponseImpl instance) =>
    <String, dynamic>{
      'results': instance.results,
    };

_$CreditImpl _$$CreditImplFromJson(Map<String, dynamic> json) => _$CreditImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      job: json['job'] as String? ?? 'Unknown',
      character: json['character'] as String? ?? 'Unknown',
      profilePath: json['profile_path'] as String?,
      language: json['language'] as String? ?? 'en',
    );

Map<String, dynamic> _$$CreditImplToJson(_$CreditImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'job': instance.job,
      'character': instance.character,
      'profile_path': instance.profilePath,
      'language': instance.language,
    };

_$ReviewImpl _$$ReviewImplFromJson(Map<String, dynamic> json) => _$ReviewImpl(
      id: json['id'] as String,
      author: json['author'] as String,
      content: json['content'] as String,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$ReviewImplToJson(_$ReviewImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'author': instance.author,
      'content': instance.content,
      'rating': instance.rating,
    };

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$dioHash() => r'c62213bddb9aac89c0a19fe034ef243e2a285ba8';

/// See also [dio].
@ProviderFor(dio)
final dioProvider = AutoDisposeProvider<Dio>.internal(
  dio,
  name: r'dioProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$dioHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DioRef = AutoDisposeProviderRef<Dio>;
String _$movieApiServiceHash() => r'3f45e9e2371a7535a58a0164f81ce5b7997a1d23';

/// See also [movieApiService].
@ProviderFor(movieApiService)
final movieApiServiceProvider = AutoDisposeProvider<MovieApiService>.internal(
  movieApiService,
  name: r'movieApiServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$movieApiServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MovieApiServiceRef = AutoDisposeProviderRef<MovieApiService>;
String _$movieDetailHash() => r'c7877e70a48beb9d198f12f492d3b629c80b44b8';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [movieDetail].
@ProviderFor(movieDetail)
const movieDetailProvider = MovieDetailFamily();

/// See also [movieDetail].
class MovieDetailFamily extends Family<AsyncValue<MovieDetail>> {
  /// See also [movieDetail].
  const MovieDetailFamily();

  /// See also [movieDetail].
  MovieDetailProvider call(
    int movieId,
  ) {
    return MovieDetailProvider(
      movieId,
    );
  }

  @override
  MovieDetailProvider getProviderOverride(
    covariant MovieDetailProvider provider,
  ) {
    return call(
      provider.movieId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'movieDetailProvider';
}

/// See also [movieDetail].
class MovieDetailProvider extends AutoDisposeFutureProvider<MovieDetail> {
  /// See also [movieDetail].
  MovieDetailProvider(
    int movieId,
  ) : this._internal(
          (ref) => movieDetail(
            ref as MovieDetailRef,
            movieId,
          ),
          from: movieDetailProvider,
          name: r'movieDetailProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$movieDetailHash,
          dependencies: MovieDetailFamily._dependencies,
          allTransitiveDependencies:
              MovieDetailFamily._allTransitiveDependencies,
          movieId: movieId,
        );

  MovieDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.movieId,
  }) : super.internal();

  final int movieId;

  @override
  Override overrideWith(
    FutureOr<MovieDetail> Function(MovieDetailRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MovieDetailProvider._internal(
        (ref) => create(ref as MovieDetailRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        movieId: movieId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<MovieDetail> createElement() {
    return _MovieDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MovieDetailProvider && other.movieId == movieId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, movieId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin MovieDetailRef on AutoDisposeFutureProviderRef<MovieDetail> {
  /// The parameter `movieId` of this provider.
  int get movieId;
}

class _MovieDetailProviderElement
    extends AutoDisposeFutureProviderElement<MovieDetail> with MovieDetailRef {
  _MovieDetailProviderElement(super.provider);

  @override
  int get movieId => (origin as MovieDetailProvider).movieId;
}

String _$actorMoviesHash() => r'575ed37538269102d4ac6aacc6eaeec992f18099';

/// See also [actorMovies].
@ProviderFor(actorMovies)
const actorMoviesProvider = ActorMoviesFamily();

/// See also [actorMovies].
class ActorMoviesFamily extends Family<AsyncValue<List<Movie>>> {
  /// See also [actorMovies].
  const ActorMoviesFamily();

  /// See also [actorMovies].
  ActorMoviesProvider call(
    String actorName,
  ) {
    return ActorMoviesProvider(
      actorName,
    );
  }

  @override
  ActorMoviesProvider getProviderOverride(
    covariant ActorMoviesProvider provider,
  ) {
    return call(
      provider.actorName,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'actorMoviesProvider';
}

/// See also [actorMovies].
class ActorMoviesProvider extends AutoDisposeFutureProvider<List<Movie>> {
  /// See also [actorMovies].
  ActorMoviesProvider(
    String actorName,
  ) : this._internal(
          (ref) => actorMovies(
            ref as ActorMoviesRef,
            actorName,
          ),
          from: actorMoviesProvider,
          name: r'actorMoviesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$actorMoviesHash,
          dependencies: ActorMoviesFamily._dependencies,
          allTransitiveDependencies:
              ActorMoviesFamily._allTransitiveDependencies,
          actorName: actorName,
        );

  ActorMoviesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.actorName,
  }) : super.internal();

  final String actorName;

  @override
  Override overrideWith(
    FutureOr<List<Movie>> Function(ActorMoviesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ActorMoviesProvider._internal(
        (ref) => create(ref as ActorMoviesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        actorName: actorName,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Movie>> createElement() {
    return _ActorMoviesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ActorMoviesProvider && other.actorName == actorName;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, actorName.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ActorMoviesRef on AutoDisposeFutureProviderRef<List<Movie>> {
  /// The parameter `actorName` of this provider.
  String get actorName;
}

class _ActorMoviesProviderElement
    extends AutoDisposeFutureProviderElement<List<Movie>> with ActorMoviesRef {
  _ActorMoviesProviderElement(super.provider);

  @override
  String get actorName => (origin as ActorMoviesProvider).actorName;
}

String _$localeNotifierHash() => r'b48afc2d18c1bc6ffcb341be4dd0b18274392306';

/// See also [LocaleNotifier].
@ProviderFor(LocaleNotifier)
final localeNotifierProvider =
    NotifierProvider<LocaleNotifier, Locale>.internal(
  LocaleNotifier.new,
  name: r'localeNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$localeNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$LocaleNotifier = Notifier<Locale>;
String _$movieListHash() => r'af966e5b9508de29631277bd6f2bedd1d8beb1ee';

/// See also [MovieList].
@ProviderFor(MovieList)
final movieListProvider =
    AutoDisposeAsyncNotifierProvider<MovieList, List<Movie>>.internal(
  MovieList.new,
  name: r'movieListProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$movieListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$MovieList = AutoDisposeAsyncNotifier<List<Movie>>;
String _$seriesListHash() => r'0c43f6b5d9314599f2bbf545d857ef32998995ee';

/// See also [SeriesList].
@ProviderFor(SeriesList)
final seriesListProvider =
    AutoDisposeAsyncNotifierProvider<SeriesList, List<Movie>>.internal(
  SeriesList.new,
  name: r'seriesListProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$seriesListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$SeriesList = AutoDisposeAsyncNotifier<List<Movie>>;
String _$allMoviesListHash() => r'a84af02109d83aac3b7a22a06a2c7cf99d04b286';

/// See also [AllMoviesList].
@ProviderFor(AllMoviesList)
final allMoviesListProvider =
    AutoDisposeAsyncNotifierProvider<AllMoviesList, List<Movie>>.internal(
  AllMoviesList.new,
  name: r'allMoviesListProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$allMoviesListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$AllMoviesList = AutoDisposeAsyncNotifier<List<Movie>>;
String _$globalActorListHash() => r'bea9062cbb0d9f259f6abbe0868b1203eb65bd44';

/// See also [GlobalActorList].
@ProviderFor(GlobalActorList)
final globalActorListProvider =
    AsyncNotifierProvider<GlobalActorList, List<Credit>>.internal(
  GlobalActorList.new,
  name: r'globalActorListProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$globalActorListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$GlobalActorList = AsyncNotifier<List<Credit>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
