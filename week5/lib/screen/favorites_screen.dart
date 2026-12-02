import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/models/tmdb_movie_dto.dart';
import '../data/services/tmdb_movie_service.dart';
import '../view_models/favorites_view_model.dart';
import '../widget/tmdb_poster_image.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('내 즐겨찾기'),
        centerTitle: true,
      ),
      body: SafeArea(child: _body(favorites)),
    );
  }

  Widget _body(FavoritesViewModel favorites) {
    if (!favorites.loaded && favorites.busy) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!favorites.loaded && favorites.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(favorites.error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: favorites.load,
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      );
    }

    final ids = favorites.movieIds;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (favorites.busy) const LinearProgressIndicator(),
        if (favorites.error case final error?)
          TextButton(onPressed: favorites.load, child: Text('$error 다시 시도')),
        if (ids.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 80),
            child: Column(
              children: [
                Icon(Icons.bookmark_border, size: 36),
                SizedBox(height: 16),
                Text('아직 즐겨찾기한 영화가 없습니다.'),
                SizedBox(height: 8),
                Text('영화 상세에서 북마크를 눌러보세요.'),
              ],
            ),
          ),
        for (final movieId in ids)
          _FavoriteMovie(key: ValueKey(movieId), movieId: movieId),
      ],
    );
  }
}

class _FavoriteMovie extends StatefulWidget {
  const _FavoriteMovie({super.key, required this.movieId});

  final int movieId;

  @override
  State<_FavoriteMovie> createState() => _FavoriteMovieState();
}

class _FavoriteMovieState extends State<_FavoriteMovie> {
  late Future<TmdbMovieDto> _movie = _fetch();

  Future<TmdbMovieDto> _fetch() =>
      context.read<TmdbMovieService>().fetchMovie(widget.movieId);

  Future<void> _open(TmdbMovieDto movie) async {
    await context.push('/movies/${movie.id}', extra: movie);

    if (mounted) {
      await context.read<FavoritesViewModel>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TmdbMovieDto>(
      future: _movie,
      builder: (context, snapshot) {
        final movie = snapshot.data;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: TmdbPosterImage(
              posterPath: movie?.posterPath,
              width: 44,
              height: 64,
            ),
            title: Text(movie?.title ?? '영화 #${widget.movieId}'),
            subtitle: Text(
              snapshot.hasError
                  ? '영화 정보를 불러오지 못했어요. 눌러서 다시 시도'
                  : movie == null
                  ? '영화 정보 확인 중…'
                  : '즐겨찾기한 영화',
            ),
            trailing: movie == null ? null : const Icon(Icons.chevron_right),
            onTap: movie != null
                ? () => _open(movie)
                : snapshot.hasError
                ? () => setState(() => _movie = _fetch())
                : null,
          ),
        );
      },
    );
  }
}