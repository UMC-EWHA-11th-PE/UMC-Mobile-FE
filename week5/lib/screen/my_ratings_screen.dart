import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/movie_log_models.dart';
import '../view_models/my_ratings_view_model.dart';
import '../widget/rating_dialog.dart';
import '../widget/delete_rating_dialog.dart';
import '../widget/tmdb_poster_image.dart';

class MyRatingsScreen extends StatelessWidget {
  const MyRatingsScreen({super.key});
  Future<void> _edit(BuildContext context, RatingDto rating) async {
    final vm = context.read<MyRatingsViewModel>();
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RatingDialog(
        initialScore: rating.score,
        initialComment: rating.comment,
        onSubmit: (score, comment) => vm.updateRating(
          ratingId: rating.ratingId,
          score: score,
          comment: comment,
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, RatingDto rating) async {
    final vm = context.read<MyRatingsViewModel>();
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          DeleteRatingDialog(onConfirm: () => vm.deleteRating(rating.ratingId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyRatingsViewModel>();
    return PopScope(
      canPop: !vm.isWriting,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text('내가 등록한 평점'),
          actions: [
            IconButton(
              onPressed:
                  vm.isWriting || vm.status == MyRatingsLoadStatus.loading
                  ? null
                  : vm.load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: _body(context, vm),
      ),
    );
  }

  Widget _body(BuildContext context, MyRatingsViewModel vm) {
    if (vm.status == MyRatingsLoadStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.status == MyRatingsLoadStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(vm.refreshWarning ?? vm.message ?? '목록을 불러오지 못했습니다.'),
              FilledButton(
                onPressed: vm.isWriting ? null : vm.load,
                child: const Text('조회만 다시 시도'),
              ),
            ],
          ),
        ),
      );
    }
    if (vm.status == MyRatingsLoadStatus.empty) {
      return const Center(child: Text('등록한 평점이 없습니다.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vm.entries.length,
      itemBuilder: (context, index) {
        final entry = vm.entries[index];
        final rating = entry.rating;
        // 이 화면은 세션의 memberId로 조회한 본인 목록만 표시합니다.
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TmdbPosterImage(
                  posterPath: entry.movie?.posterPath,
                  width: 72,
                  height: 108,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.movie?.title ?? '영화 #${rating.movieId}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('별점 ${rating.score} / 5'),
                      if (rating.comment != null) Text(rating.comment!),
                      if (entry.movie == null) const Text('포스터 정보 없음'),
                    ],
                  ),
                ),
                Column(
                  children: [
                    TextButton(
                      onPressed: vm.isWriting
                          ? null
                          : () => _edit(context, rating),
                      child: const Text('수정'),
                    ),
                    TextButton(
                      onPressed: vm.isWriting
                          ? null
                          : () => _delete(context, rating),
                      child: const Text(
                        '삭제',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}