import 'package:material_ui/material_ui.dart';

import '../../widgets/bee_app_bar.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: const BeeAppBar(
          title: 'Explore',
          bottom: TabBar(
            tabs: [
              Tab(text: 'Vocabulary'),
              Tab(text: 'Conjugation'),
              Tab(text: 'Books'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('Vocabulary')),
            Center(child: Text('Conjugation')),
            Center(child: Text('Books')),
          ],
        ),
      ),
    );
  }
}
