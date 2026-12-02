import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/models/tmdb_movie_dto.dart';
import '../data/services/tmdb_movie_service.dart';
import '../widget/tmdb_poster_image.dart';

enum MovieListMode { home, browse, search }

class MovieListScreen extends StatefulWidget {
  const MovieListScreen({
    super.key,
    this.mode = MovieListMode.browse,
  });

  final MovieListMode mode;

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  final _search = TextEditingController();
  final _movies = <int, TmdbMovieDto>{};

  String _query = '';
  int _page = 0;
  int _totalPages = 1;
  int _request = 0;
  bool _loading = false;
  bool _failed = false;

  bool get _isSearch => widget.mode == MovieListMode.search;
  bool get _isHome => widget.mode == MovieListMode.home;

  @override
  void initState() {
    super.initState();
    if (!_isSearch) _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _submit(String input) {
    FocusScope.of(context).unfocus();

    final query = input.trim();
    _request++;

    setState(() {
      _query = query;
      _movies.clear();
      _page = 0;
      _totalPages = 1;
      _loading = false;
      _failed = false;
    });

    if (query.isNotEmpty) _load();
  }

  Future<void> _load() async {
    if (_loading || _page >= _totalPages) return;

    final request = ++_request;
    final nextPage = _page + 1;
    final service = context.read<TmdbMovieService>();

    setState(() {
      _loading = true;
      _failed = false;
    });

    try {
      final response = switch (widget.mode) {
        MovieListMode.home => await service.fetchPopular(),
        MovieListMode.browse => await service.discoverMovies(page: nextPage),
        MovieListMode.search =>
          await service.searchMovies(_query, page: nextPage),
      };

      if (!mounted || request != _request) return;

      setState(() {
        final results = _isHome ? response.results.take(5) : response.results;

        for (final movie in results) {
          _movies[movie.id] = movie;
        }

        _page = nextPage;
        _totalPages = _isHome
            ? 1
            : response.totalPages.clamp(0, 500).toInt();
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;

      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final movies = _movies.values.toList(growable: false);
    final title = switch (widget.mode) {
      MovieListMode.home => '인기 영화',
      MovieListMode.browse => '영화',
      MovieListMode.search => '영화 검색',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        automaticallyImplyLeading: _isSearch,
        actions: [
          if (!_isSearch)
            IconButton(
              tooltip: '영화 검색',
              onPressed: () => context.push('/movies/search'),
              icon: const Icon(Icons.search),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_isSearch)
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _submit,
                  decoration: InputDecoration(
                    labelText: '영화 제목 검색',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: '검색',
                      onPressed: () => _submit(_search.text),
                      icon: const Icon(Icons.search),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: movies.length + 1,
                itemBuilder: (context, index) {
                  if (index == movies.length) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(child: _footer()),
                    );
                  }

                  final movie = movies[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: TmdbPosterImage(
                        posterPath: movie.posterPath,
                        width: 44,
                        height: 64,
                      ),
                      title: Text(movie.title),
                      subtitle: Text(movie.releaseDate ?? ''),
                      onTap: () => context.push(
                        '/movies/${movie.id}',
                        extra: movie,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _footer() {
    if (_loading) return const CircularProgressIndicator();

    if (_failed) {
      return OutlinedButton(
        onPressed: _load,
        child: Text(_page == 0 ? '다시 시도' : '다음 페이지 다시 시도'),
      );
    }

    if (_isSearch && _query.isEmpty) {
      return const Text('영화 제목을 입력해 주세요.');
    }

    if (_movies.isEmpty) {
      return Text(_isSearch ? '검색 결과가 없습니다.' : '표시할 영화가 없습니다.');
    }

    if (_isHome) return const SizedBox.shrink();

    if (_page >= _totalPages) {
      return const Text('모든 영화를 확인했습니다.');
    }

    return FilledButton(
      onPressed: _load,
      child: Text(_isSearch ? '검색 결과 더 보기' : '더 보기'),
    );
  }
}