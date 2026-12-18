import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/content/content_db.dart';
import '../../data/services.dart';

/// CEFR levels used to group the theory topics.
const theoryLevels = {'A1': 'Beginner', 'A2': 'Elementary', 'B1': 'Intermediate', 'B2': 'Upper intermediate'};

typedef TheoryTopicInfo = AllTopicsResult;

/// A table on a theory card; [header] may be all empty strings.
class TheoryTable {
  const TheoryTable(this.header, this.rows);

  final List<String> header;
  final List<List<String>> rows;

  bool get hasHeader => header.any((h) => h.isNotEmpty);

  int get columns => header.length;

  static TheoryTable? fromJson(String? json) {
    if (json == null) return null;
    final map = jsonDecode(json) as Map<String, dynamic>;
    return TheoryTable(
      [for (final h in map['header'] as List) h as String],
      [
        for (final row in map['rows'] as List) [for (final cell in row as List) cell as String],
      ],
    );
  }
}

/// One example sentence with its English translation.
typedef TheoryExample = ({String spanish, String english});

class TheoryCardData {
  const TheoryCardData({required this.title, required this.body, this.table, this.examples = const []});

  factory TheoryCardData.fromRow(TheoryCard row) => TheoryCardData(
    title: row.title,
    body: row.body,
    table: TheoryTable.fromJson(row.tableJson),
    examples: [
      for (final e in jsonDecode(row.examplesJson) as List) (spanish: e[0] as String, english: e[1] as String),
    ],
  );

  final String title;

  /// Text with **bold** markup.
  final String body;
  final TheoryTable? table;
  final List<TheoryExample> examples;
}

/// All topics in reading order (A1 first).
final theoryTopicsProvider = FutureProvider<List<TheoryTopicInfo>>((ref) {
  return ref.watch(contentDbProvider).allTopics().get();
});

final theoryCardsProvider = FutureProvider.family<List<TheoryCardData>, String>((ref, topicId) async {
  final rows = await ref.watch(contentDbProvider).cardsForTopic(topicId).get();
  return [for (final row in rows) TheoryCardData.fromRow(row)];
});
