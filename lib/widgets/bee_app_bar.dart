import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'bee_logo.dart';

/// App bar used by the three top-level screens: logo, title and settings.
class BeeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BeeAppBar({super.key, required this.title, this.bottom, this.actions = const []});

  final String title;
  final PreferredSizeWidget? bottom;
  final List<Widget> actions;

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          const BeeLogo(size: 32),
          const SizedBox(width: 12),
          Text(title),
        ],
      ),
      actions: [
        ...actions,
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => context.push('/settings'),
        ),
      ],
      bottom: bottom,
    );
  }
}
