import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum ToastType { success, error, warning, info }

void showAppToast(
  BuildContext context,
  String message, {
  ToastType type = ToastType.info,
}) {
  final (bg, icon) = switch (type) {
    ToastType.success => (AppColors.emeraldText, Icons.check_circle_rounded),
    ToastType.error => (AppColors.rose, Icons.error_outline_rounded),
    ToastType.warning => (AppColors.amberText, Icons.warning_amber_rounded),
    ToastType.info => (AppColors.jet, Icons.info_outline_rounded),
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: bg,
        elevation: 4,
        margin: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          kFloatingNavBottomClearance + MediaQuery.paddingOf(context).bottom,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}
