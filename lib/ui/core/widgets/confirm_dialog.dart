import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum ConfirmVariant { primary, danger, success }

Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = 'Konfirmasi',
  String cancelText = 'Batal',
  ConfirmVariant variant = ConfirmVariant.danger,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => _ConfirmDialog(
      title: title,
      message: message,
      confirmText: confirmText,
      cancelText: cancelText,
      variant: variant,
    ),
  );
  return result ?? false;
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmText,
    required this.cancelText,
    required this.variant,
  });

  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final ConfirmVariant variant;

  @override
  Widget build(BuildContext context) {
    final (accentBg, accentColor, btnColor, icon) = switch (variant) {
      ConfirmVariant.danger => (
          AppColors.roseBg,
          AppColors.rose,
          AppColors.rose,
          Icons.delete_outline_rounded,
        ),
      ConfirmVariant.success => (
          AppColors.emeraldBg,
          AppColors.emeraldText,
          AppColors.emerald,
          Icons.check_circle_outline_rounded,
        ),
      ConfirmVariant.primary => (
          AppColors.slate100,
          AppColors.jet,
          AppColors.jet,
          Icons.info_outline_rounded,
        ),
    };

    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: accentBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: accentColor, size: 26),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.jet,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.slate600,
              height: 1.4,
            ),
          ),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(cancelText),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(backgroundColor: btnColor),
                child: Text(confirmText),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
