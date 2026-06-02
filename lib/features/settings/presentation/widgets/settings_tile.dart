import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? color;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = color ?? Theme.of(context).textTheme.bodyLarge?.color;
    final iconColor = color ?? AppColors.textSecondary;

    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: titleColor)),
      trailing: trailing ??
          (onTap != null
              ? Icon(Icons.arrow_forward_ios,
              size: 16, color: color != null ? color?.withOpacity(0.7) : AppColors.textSecondary)
              : null),
      onTap: onTap,
    );
  }
}