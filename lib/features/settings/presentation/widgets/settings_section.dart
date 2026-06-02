import 'package:flutter/material.dart';
import '../../../../core/constants/app_sizes.dart';
import 'settings_tile.dart';

class SettingsSection extends StatelessWidget {
  final String title;
  final List<SettingsTile> tiles;

  const SettingsSection({
    super.key,
    required this.title,
    required this.tiles,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
              left: AppSizes.paddingMedium,
              top: AppSizes.paddingLarge,
              bottom: AppSizes.paddingSmall),
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Card(
          child: Column(children: tiles),
        ),
      ],
    );
  }
}