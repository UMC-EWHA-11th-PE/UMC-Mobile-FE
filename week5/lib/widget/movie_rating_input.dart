import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class MovieRatingInput extends StatelessWidget {
  const MovieRatingInput({
    super.key,
    required this.rating,
    required this.onRatingUpdate,
    this.enabled = true,
  });
  final double rating;
  final ValueChanged<double> onRatingUpdate;
  final bool enabled;
  @override
  Widget build(BuildContext context) => RatingBar.builder(
    initialRating: rating,
    minRating: 1,
    allowHalfRating: false,
    ignoreGestures: !enabled,
    itemCount: 5,
    itemSize: 36,
    itemBuilder: (_, index) => const Icon(Icons.star, color: Color(0xFF6D50B4)),
    onRatingUpdate: onRatingUpdate,
  );
}