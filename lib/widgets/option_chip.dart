import 'package:material_ui/material_ui.dart';

/// A compact chip that opens a menu to pick one of [values].
class OptionChip<T> extends StatelessWidget {
  const OptionChip({
    super.key,
    required this.value,
    required this.values,
    required this.label,
    required this.onSelected,
    this.icon,
  });

  final T value;
  final List<T> values;
  final String Function(T) label;
  final ValueChanged<T> onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      menuChildren: [
        for (final v in values)
          MenuItemButton(
            leadingIcon: Icon(v == value ? Icons.radio_button_checked : Icons.radio_button_unchecked, size: 18),
            onPressed: () => onSelected(v),
            child: Text(label(v)),
          ),
      ],
      builder: (context, controller, _) => ActionChip(
        avatar: icon == null ? null : Icon(icon, size: 18),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [Text(label(value)), const Icon(Icons.arrow_drop_down, size: 18)],
        ),
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
