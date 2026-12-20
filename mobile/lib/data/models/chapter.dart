import 'package:flutter/foundation.dart';

/// A run of photos grouped by the date they were taken (04, 06).
@immutable
class Chapter {
  const Chapter({required this.title, required this.photoCount});

  final String title;
  final int photoCount;
}
