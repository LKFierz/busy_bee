import 'package:material_ui/material_ui.dart';

import '../../widgets/bee_app_bar.dart';

class MyLearningScreen extends StatelessWidget {
  const MyLearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: const BeeAppBar(
          title: 'My learning',
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Vocabulary'),
              Tab(text: 'Conjugation'),
              Tab(text: 'Books'),
              Tab(text: 'Notes'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('Vocabulary')),
            Center(child: Text('Conjugation')),
            Center(child: Text('Books')),
            Center(child: Text('Notes')),
          ],
        ),
      ),
    );
  }
}
