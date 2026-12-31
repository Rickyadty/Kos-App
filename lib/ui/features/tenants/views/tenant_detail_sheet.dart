import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/tenant_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/toast_helper.dart';
import '../view_models/tenants_view_model.dart';

Future<void> showTenantDetailSheet({
  required BuildContext context,
  required TenantsViewModel viewModel,
  required TenantModel initialTenant,
  required ValueChanged<TenantModel> onEdit,
  required VoidCallback onDeleted,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _TenantDetailSheet(
      viewModel: viewModel,
      initialTenant: initialTenant,
      onEdit: (t) {
        Navigator.of(ctx).pop();
        onEdit(t);
      },
      onDeleted: () {
        Navigator.of(ctx).pop();
        onDeleted();
      },
    ),
  );
}

class _TenantDetailSheet extends StatelessWidget {
  const _TenantDetailSheet({
    required this.viewModel,
    required this.initialTenant,
    required this.onEdit,
    required this.onDeleted,
  });

  final TenantsViewModel viewModel;
  final TenantModel initialTenant;
  final ValueChanged<TenantModel> onEdit;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    final t = initialTenant;
    final initial = t.name.isNotEmpty ? t.name[0].toUpperCase() : '?';

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SheetDragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Detail Penghuni',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.jet,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.jet,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.jet,
                              ),
                            ),
                            const SizedBox(height: 5),
                            StatusBadge(status: t.status),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: InfoTile(label: 'No HP', value: t.noHp),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InfoTile(
                          label: 'Kontak Darurat',
                          value: t.kontakDarurat ?? '-',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: InfoTile(
                          label: 'No Identitas (KTP)',
                          value: t.noIdentitas ?? '-',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InfoTile(
                          label: 'Pekerjaan',
                          value: t.pekerjaan ?? '-',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  InfoTile(label: 'Alamat Asal', value: t.alamat ?? '-'),
                  const SizedBox(height: 10),
                  InfoTile(
                    label: 'Terdaftar Sejak',
                    value: formatDate(t.createdAt),
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await showConfirmDialog(
                        context: context,
                        title: 'Hapus Penghuni',
                        message:
                            'Apakah Anda yakin ingin menghapus penghuni "${t.name}"?',
                        confirmText: 'Ya, Hapus',
                        variant: ConfirmVariant.danger,
                      );
                      if (!ok || !context.mounted) return;
                      try {
                        await viewModel.deleteTenant(t.id);
                        if (!context.mounted) return;
                        showAppToast(
                          context,
                          'Penghuni ${t.name} berhasil dihapus.',
                          type: ToastType.success,
                        );
                        onDeleted();
                      } on ApiException catch (e) {
                        if (!context.mounted) return;
                        showAppToast(context, e.message, type: ToastType.error);
                      } catch (_) {
                        if (!context.mounted) return;
                        showAppToast(
                          context,
                          'Gagal menghapus penghuni.',
                          type: ToastType.error,
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.rose,
                      side: BorderSide(
                        color: AppColors.rose.withValues(alpha: 0.35),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Hapus'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => onEdit(t),
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Edit Penghuni'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
