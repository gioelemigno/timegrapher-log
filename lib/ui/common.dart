import 'package:flutter/material.dart';

import '../theme/tg_colors.dart';

/// App bar with a title and an optional muted sub-title.
class TgAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TgAppBar({super.key, required this.title, this.subtitle, this.actions});

  final String title;
  final String? subtitle;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return AppBar(
      toolbarHeight: 76,
      actions: actions,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: tg.muted,
              ),
            ),
        ],
      ),
    );
  }
}

/// Small green upper-case section heading.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: context.tg.accent,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

/// A settings row: title, optional sub-title, optional value and chevron.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: tg.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16)),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          subtitle!,
                          style: TextStyle(fontSize: 12.5, color: tg.muted),
                        ),
                      ),
                  ],
                ),
              ),
              if (value != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    value!,
                    style: TextStyle(fontSize: 14, color: tg.muted),
                  ),
                ),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                Icon(Icons.chevron_right, color: tg.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// A settings row with a switch; the whole row toggles it.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SettingRow(
      title: title,
      subtitle: subtitle,
      onTap: () => onChanged(!value),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}

/// A dialog with − and + buttons around a big number. Returns the chosen value.
Future<int?> showNumberDialog(
  BuildContext context, {
  required String title,
  required int initial,
  required int min,
  required int max,
  int step = 1,
  String unit = '',
}) {
  return showDialog<int>(
    context: context,
    builder: (ctx) {
      var v = initial;
      return StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            title: Text(title),
            content: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  tooltip: 'Decrease',
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: v > min
                      ? () => setState(
                          () => v = (v - step).clamp(min, max).toInt(),
                        )
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    unit.isEmpty ? '$v' : '$v $unit',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Increase',
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: v < max
                      ? () => setState(
                          () => v = (v + step).clamp(min, max).toInt(),
                        )
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, v),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    },
  );
}
