import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/room_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/toast_helper.dart';
import '../view_models/rooms_view_model.dart';
import 'room_detail_sheet.dart';
import 'room_form_sheet.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key, required this.viewModel});

  final RoomsViewModel viewModel;

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadRooms();
  }

  Future<void> _confirmDelete(RoomModel room) async {
    final ok = await showConfirmDialog(
      context: context,
      title: 'Hapus Kamar',
      message:
          'Apakah Anda yakin ingin menghapus Kamar ${room.nomorKamar}? Tindakan ini tidak dapat dibatalkan.',
      confirmText: 'Ya, Hapus',
      variant: ConfirmVariant.danger,
    );
    if (!ok || !mounted) return;
    try {
      await widget.viewModel.deleteRoom(room.id);
      if (!mounted) return;
      showAppToast(
        context,
        'Kamar ${room.nomorKamar} berhasil dihapus.',
        type: ToastType.success,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      showAppToast(context, e.message, type: ToastType.error);
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, 'Gagal menghapus kamar.', type: ToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: kFloatingNavBottomClearance + bottomPad),
        child: FloatingActionButton.extended(
          onPressed: () => showRoomFormSheet(
            context: context,
            viewModel: widget.viewModel,
          ),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah Kamar'),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          return Column(
            children: [
              // Horizontal pill filter bar
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  itemCount: RoomsViewModel.filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final f = RoomsViewModel.filters[index];
                    return FilterPillChip(
                      label: f.label,
                      selected: vm.activeFilterIndex == index,
                      onTap: () => vm.setFilter(index),
                    );
                  },
                ),
              ),
              Expanded(
                child: vm.isLoading && vm.rooms.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : vm.error != null && vm.rooms.isEmpty
                        ? ErrorView(
                            message: vm.error!,
                            onRetry: vm.loadRooms,
                          )
                        : vm.rooms.isEmpty
                            ? EmptyState(
                                icon: Icons.bed_outlined,
                                title: 'Belum ada kamar',
                                description:
                                    'Mulai dengan menambahkan kamar kos pertama Anda.',
                                action: FilledButton.icon(
                                  onPressed: () => showRoomFormSheet(
                                    context: context,
                                    viewModel: vm,
                                  ),
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text('Tambah Kamar'),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: vm.loadRooms,
                                color: AppColors.jet,
                                child: ListView.separated(
                                  padding: EdgeInsets.fromLTRB(
                                    16,
                                    8,
                                    16,
                                    kFloatingNavBottomClearance +
                                        bottomPad +
                                        84,
                                  ),
                                  itemCount: vm.rooms.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 14),
                                  itemBuilder: (context, index) {
                                    final room = vm.rooms[index];
                                    return _RoomCard(
                                      room: room,
                                      onDetail: () => showRoomDetailSheet(
                                        context: context,
                                        room: room,
                                        onEdit: () => showRoomFormSheet(
                                          context: context,
                                          viewModel: vm,
                                          room: room,
                                        ),
                                        onDelete: () => _confirmDelete(room),
                                      ),
                                      onEdit: () => showRoomFormSheet(
                                        context: context,
                                        viewModel: vm,
                                        room: room,
                                      ),
                                      onDelete: () => _confirmDelete(room),
                                    );
                                  },
                                ),
                              ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({
    required this.room,
    required this.onDetail,
    required this.onEdit,
    required this.onDelete,
  });

  final RoomModel room;
  final VoidCallback onDetail;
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

    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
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
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Lantai ${room.lantai}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kamar ${room.nomorKamar}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.jet,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      (room.keterangan?.trim().isNotEmpty ?? false)
                          ? room.keterangan!
                          : 'Fasilitas standar Lantai ${room.lantai}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatCurrency(room.hargaBulanan),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.jet,
                    ),
                  ),
                  const Text(
                    '/ bulan',
                    style: TextStyle(fontSize: 10.5, color: AppColors.slate400),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.slate50,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Kapasitas Penghuni',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slate500,
                      ),
                    ),
                    Text(
                      '${room.jumlahPenghuniAktif} / ${room.kapasitas} orang',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.jet,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 7,
                    backgroundColor: AppColors.slate200,
                    valueColor: AlwaysStoppedAnimation(barColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDetail,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text('Detail'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onEdit,
                tooltip: 'Edit Kamar',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.slate100,
                ),
                icon: const Icon(Icons.edit_outlined, size: 18),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Hapus Kamar',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.slate100,
                  foregroundColor: AppColors.rose,
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.slate100,
      child: const Center(
        child: Icon(Icons.bed_rounded, size: 40, color: AppColors.slate400),
      ),
    );
  }
}
