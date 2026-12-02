import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/tmdb_movie_dto.dart';
import '../theme/app_text_styles.dart';
import '../view_models/favorites_view_model.dart';
import '../view_models/movie_detail_view_model.dart';
import '../view_models/sign_up_view_model.dart';
import '../widget/rating_dialog.dart';
import '../widget/tmdb_poster_image.dart';

class MovieDetailScreen extends StatelessWidget {
  const MovieDetailScreen({super.key, required this.movie});

  final TmdbMovieDto movie;

  Future<void> _rate(BuildContext context) async {
    final viewModel = context.read<MovieDetailViewModel>();

    if (viewModel.memberId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 학습용 회원가입을 해 주세요.')),
      );
      return;
    }

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RatingDialog(
        onSubmit: (score, comment) =>
            viewModel.createRating(score: score, comment: comment),
      ),
    );

    if (!context.mounted || saved != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('평점을 등록했습니다.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rating = context.watch<MovieDetailViewModel>();
    final favorites = context.watch<FavoritesViewModel>();
    final isFavorite = favorites.contains(movie.id);
    final submittingRating = rating.submitStatus == SubmitStatus.submitting;

    final favoriteLabel = !favorites.loaded
        ? '즐겨찾기 상태 다시 조회'
        : isFavorite
        ? '즐겨찾기 해제'
        : '즐겨찾기 등록';

    return PopScope(
      canPop: !submittingRating,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('영화 상세'),
          centerTitle: true,
        ),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: TmdbPosterImage(
                posterPath: movie.backdropPath ?? movie.posterPath,
                width: double.infinity,
                height: 220,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(movie.title, style: AppTextStyles.titleLarge),
                      if (movie.releaseDate case final releaseDate?)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            releaseDate,
                            style: AppTextStyles.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton.outlined(
                      tooltip: favoriteLabel,
                      isSelected: isFavorite,
                      onPressed: favorites.busy
                          ? null
                          : () => favorites.toggle(movie.id),
                      icon: favorites.busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              isFavorite ? Icons.bookmark : Icons.bookmark_border,
                            ),
                    ),
                    const Text('즐겨찾기', style: AppTextStyles.bodySmall),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              movie.overview.isEmpty ? '줄거리 정보가 없습니다.' : movie.overview,
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: submittingRating ? null : () => _rate(context),
              child: const Text('평점 남기기'),
            ),
            if (favorites.error case final error?) ...[
              const SizedBox(height: 16),
              Text(
                error,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}