import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class AiWarningWidget extends StatefulWidget {
  const AiWarningWidget({super.key});

  @override
  State<AiWarningWidget> createState() => _AiWarningWidgetState();
}

class _AiWarningWidgetState extends State<AiWarningWidget> {
  static bool _hasSeenGlobalAiWarning = false;
  bool _isAiWarningExpanded = false;

  @override
  void initState() {
    super.initState();
    if (!_hasSeenGlobalAiWarning) {
      _isAiWarningExpanded = true;
      _hasSeenGlobalAiWarning = true;
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _isAiWarningExpanded = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isAiWarningExpanded = !_isAiWarningExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: _isAiWarningExpanded ? 16 : 12,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(_isAiWarningExpanded ? 12 : 30),
          border: Border.all(color: AppColors.textSecondary.withOpacity(0.2)),
          boxShadow:[
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children:[
            const Icon(Icons.info_outline_rounded, color: AppColors.textSecondary, size: 20),
            AnimatedSize(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              child: _isAiWarningExpanded
                  ? Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width - 120,
                  ),
                  child: Text(
                    "Ushbu test AI tomonidan yaratilgan, unda xatolar uchrashi mumkin.",
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}