import 'package:material_ui/material_ui.dart';

import '../../widgets/bee_app_bar.dart';

class TheoryScreen extends StatelessWidget {
  const TheoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: BeeAppBar(title: 'Theory'),
      body: Center(child: Text('Theory')),
    );
  }
}
