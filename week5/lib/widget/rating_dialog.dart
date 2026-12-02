import 'package:flutter/material.dart';

import '../data/models/movie_log_models.dart';
import '../data/services/movie_log_error.dart';
import 'movie_rating_input.dart';
import 'movielog_button.dart';

class RatingDialog extends StatefulWidget {
  const RatingDialog({
    super.key,
    this.initialScore = 0,
    this.initialComment,
    required this.onSubmit,
  });
  final int initialScore;
  final String? initialComment;
  final Future<void> Function(int, String?) onSubmit;
  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  late int _score = widget.initialScore;
  late final _comment = TextEditingController(
    text: widget.initialComment ?? '',
  );
  bool _submitting = false;
  String? _error;
  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_submitting || _score < 1) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final text = _comment.text.trim();
    try {
      await widget.onSubmit(_score, text.isEmpty ? null : text);
      if (!mounted) return;
      // PopScope가 완료 pop을 막지 않도록 먼저 프레임에 상태를 반영합니다.
      setState(() => _submitting = false);
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = toApiFailure(error).message;
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_submitting,
    child: AlertDialog(
      title: const Text('평점을 남겨주세요'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MovieRatingInput(
              rating: _score.toDouble(),
              enabled: !_submitting,
              onRatingUpdate: (value) =>
                  setState(() => _score = validateServerScore(value)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _comment,
              maxLines: 3,
              maxLength: 500,
              enabled: !_submitting,
              decoration: const InputDecoration(labelText: '코멘트 (선택, 최대 500자)'),
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context, false),
          child: const Text('취소'),
        ),
        MovieLogButton(
          label: '확인',
          isLoading: _submitting,
          onPressed: _score > 0 && !_submitting ? _save : null,
        ),
      ],
    ),
  );
}