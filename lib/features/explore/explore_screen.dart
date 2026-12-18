import 'package:material_ui/material_ui.dart';

import '../../widgets/bee_app_bar.dart';
import 'books_explore_tab.dart';
import 'conj_explore_tab.dart';
import 'vocab_explore_tab.dart';

/// Explore: free practice with random words, phrases and verbs, plus the
/// starter books.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: BeeAppBar(
          title: 'Explore',
          bottom: TabBar(
            tabs: [
              Tab(text: 'Vocabulary'),
              Tab(text: 'Conjugation'),
              Tab(text: 'Books'),
            ],
          ),
        ),
        body: TabBarView(children: [VocabExploreTab(), ConjExploreTab(), BooksExploreTab()]),
      ),
    );
  }
}
