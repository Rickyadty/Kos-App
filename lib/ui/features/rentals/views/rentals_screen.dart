import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/rental_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/status_badge.dart';
import '../view_models/rentals_view_model.dart';
import 'rental_create_sheet.dart';
import 'rental_sheets.dart';

class RentalsScreen extends StatefulWidget {
  const RentalsScreen({super.key, required this.viewModel});

  final RentalsViewModel viewModel;

  @override
  State<RentalsScreen> createState() => _RentalsScreenState();
}

class _RentalsScreenState extends State<RentalsScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadRentals();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: kFloatingNavBottomClearance + bottomPad),
        child: FloatingActionButton.extended(
          onPressed: () => showRentalCreateSheet(
            context: context,
            viewModel: widget.viewModel,
          ),
          icon: const Icon(Icons.key_rounded),
          label: const Text('Tambah Hunian'),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          return Column(
            children: [
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  children: [
                    FilterPillChip(
                      label: 'Semua Status',
                      selected: vm.statusFilter.isEmpty,
                      onTap: () => vm.setStatusFilter(''),
                    ),
                    const SizedBox(width: 8),
                    FilterPillChip(
                      label: 'Aktif',
                      selected: vm.statusFilter == 'aktif',
                      onTap: () => vm.setStatusFilter('aktif'),
                    ),
                    const SizedBox(width: 8),
                    FilterPillChip(
                      label: 'Selesai',
                      selected: vm.statusFilter == 'selesai',
                      onTap: () => vm.setStatusFilter('selesai'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: vm.isLoading && vm.rentals.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : vm.error != null && vm.rentals.isEmpty
                        ? ErrorView(
                            message: vm.error!,
                            onRetry: vm.loadRentals,
                          )
                        : vm.rentals.isEmpty
                            ? const EmptyState(
                                icon: Icons.meeting_room_outlined,
                                title: 'Belum ada data hunian',
                                description:
                                    'Tambahkan hunian baru untuk mendaftarkan penghuni ke kamar.',
                              )
                            : RefreshIndicator(
                                onRefresh: vm.loadRentals,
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
                                  itemCount: vm.rentals.length +
                                      (vm.hasMore ? 1 : 0),
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    if (index == vm.rentals.length) {
                                      return Center(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                          child: OutlinedButton(
                                            onPressed: vm.isLoadingMore
                                                ? null
                                                : vm.loadMore,
                                            child: vm.isLoadingMore
                                                ? const SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                : const Text('Muat Lebih Banyak'),
                                          ),
                                        ),
                                      );
                                    }

                                    final rental = vm.rentals[index];
                                    return _RentalCard(
                                      rental: rental,
                                      onDetail: () => showRentalDetailSheet(
                                        context: context,
                                        viewModel: vm,
                                        rental: rental,
                                      ),
                                      onCheckout: rental.status == 'aktif'
                                          ? () => showCheckoutDialog(
                                                context: context,
                                                viewModel: vm,
                                                rental: rental,
                                              )
                                          : null,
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

class _RentalCard extends StatelessWidget {
  const _RentalCard({
    required this.rental,
    required this.onDetail,
    this.onCheckout,
  });

  final RentalModel rental;
  final VoidCallback onDetail;
  final VoidCallback? onCheckout;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onDetail,
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      rental.room?.nomorKamar ?? '-',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.jet,
                      ),
                    ),
                    Text(
                      'Lt. ${rental.room?.lantai ?? '-'}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rental.tenant?.name ?? '-',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.jet,
                      ),
                    ),
                    Text(
                      rental.tenant?.noHp ?? '-',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: rental.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Masuk: ${formatDate(rental.tanggalMasuk)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.slate600,
                  ),
                ),
              ),
              Text(
                'Keluar: ${rental.tanggalKeluar != null ? formatDate(rental.tanggalKeluar) : '—'}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.slate500,
                ),
              ),
            ],
          ),
          if (onCheckout != null) ...[
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: onDetail,
                  child: const Text('Detail'),
                ),
                const SizedBox(width: 4),
                FilledButton.tonalIcon(
                  onPressed: onCheckout,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.amberBg,
                    foregroundColor: AppColors.amberText,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 15),
                  label: const Text(
                    'Checkout',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
