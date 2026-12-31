import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/room_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/status_badge.dart';

Future<void> showRoomDetailSheet({
  required BuildContext context,
  required RoomModel room,
  required VoidCallback onEdit,
  required VoidCallback onDelete,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _RoomDetailSheet(
      room: room,
      onEdit: () {
        Navigator.of(ctx).pop();
        onEdit();
      },
      onDelete: () {
        Navigator.of(ctx).pop();
        onDelete();
      },
    ),
  );
}

class _RoomDetailSheet extends StatelessWidget {
  const _RoomDetailSheet({
    required this.room,
    required this.onEdit,
    required this.onDelete,
  });

  final RoomModel room;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final imgUrl = room.gambarUrl;
    final pct = room.occupancyRatio;
    final barColor = pct == 0
        ? AppColors.emerald
        : pct < 1
            ? AppColors.sand400
            : AppColors.rose;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SheetDragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Detail Kamar ${room.nomorKamar}',
                      style: const TextStyle(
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (imgUrl != null)
                            Image.network(
                              imgUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _placeholder(),
                            )
                          else
                            _placeholder(),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: StatusBadge(status: room.statusKamar),
                          ),
                          Positioned(
                            bottom: 10,
                            left: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Lantai ${room.lantai}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: InfoTile(
                          label: 'Nomor Kamar',
                          value: room.nomorKamar,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InfoTile(
                          label: 'Harga Bulanan',
                          value: formatCurrency(room.hargaBulanan),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: InfoTile(
                          label: 'Kapasitas',
                          value: '${room.kapasitas} orang',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InfoTile(
                          label: 'Penghuni Aktif',
                          value: '${room.jumlahPenghuniAktif} orang',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.03),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Okupansi',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.slate500,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${room.jumlahPenghuniAktif} / ${room.kapasitas} orang',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.jet,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: pct,
                            minHeight: 9,
                            backgroundColor: AppColors.slate200,
                            valueColor: AlwaysStoppedAnimation(barColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (room.keterangan != null &&
                      room.keterangan!.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    InfoTile(
                      label: 'Keterangan',
                      value: room.keterangan!,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    'Dibuat: ${formatDate(room.createdAt)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.slate400,
                    ),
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
                    onPressed: onDelete,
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
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Edit Kamar'),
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

  Widget _placeholder() {
    return Container(
      color: AppColors.slate100,
      child: const Center(
        child: Icon(Icons.bed_rounded, size: 42, color: AppColors.slate400),
      ),
    );
  }
}
