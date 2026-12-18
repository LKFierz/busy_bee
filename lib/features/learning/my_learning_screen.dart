import 'package:material_ui/material_ui.dart';

import '../../widgets/bee_app_bar.dart';
import '../books/books_list_tab.dart';
import 'conj_list_tab.dart';
import 'vocab_list_tab.dart';

/// My learning: your cards with daily practice, your books and notes.
class MyLearningScreen extends StatelessWidget {
  const MyLearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: BeeAppBar(
          title: 'My learning',
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            tabs: [
              Tab(text: 'Vocabulary'),
              Tab(text: 'Conjugation'),
              Tab(text: 'Books'),
              Tab(text: 'Notes'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            VocabListTab(),
            ConjListTab(),
            BooksListTab(),
            Center(child: Text('Notes')),
          ],
        ),
      ),
    );
  }
}
