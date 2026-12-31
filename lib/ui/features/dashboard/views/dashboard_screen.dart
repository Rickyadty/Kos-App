import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/room_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../view_models/dashboard_view_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.viewModel,
    required this.onNavigateToRooms,
    required this.onNavigateToTenants,
    required this.onNavigateToBills,
    required this.onNavigateToPayments,
    this.onOpenBillDetail,
    this.onOpenPaymentDetail,
  });

  final DashboardViewModel viewModel;
  final VoidCallback onNavigateToRooms;
  final VoidCallback onNavigateToTenants;
  final VoidCallback onNavigateToBills;
  final VoidCallback onNavigateToPayments;
  final ValueChanged<int>? onOpenBillDetail;
  final ValueChanged<int>? onOpenPaymentDetail;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;

        if (vm.isLoading && vm.dashboard == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (vm.error != null && vm.dashboard == null) {
          return ErrorView(
            title: 'Gagal Memuat Dashboard',
            message: vm.error!,
            onRetry: vm.loadDashboard,
          );
        }

        return RefreshIndicator(
          onRefresh: vm.loadDashboard,
          color: AppColors.jet,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              kFloatingNavBottomClearance +
                  MediaQuery.paddingOf(context).bottom +
                  24,
            ),
            children: [
              _HeroBanner(),
              const SizedBox(height: 14),
              _OccupancyCard(vm: vm),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      title: 'Total Pemasukan',
                      value: formatCurrency(
                        vm.dashboard?.totalPembayaranBulanIni ?? 0,
                      ),
                      subtitle: 'Bulan ini',
                      onTap: widget.onNavigateToPayments,
                      bars: const [0.35, 0.65, 0.85, 0.5, 1.0, 0.7],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      title: 'Tenant Aktif',
                      value: '${vm.dashboard?.totalTenantAktif ?? 0}',
                      subtitle: 'Penghuni aktif',
                      onTap: widget.onNavigateToTenants,
                      bars: const [0.55, 0.8, 0.65, 0.35, 1.0, 0.5],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _BillsSummaryCard(
                vm: vm,
                onViewBills: widget.onNavigateToBills,
              ),
              const SizedBox(height: 14),
              _ShowcaseRoomsCard(
                rooms: vm.showcaseRooms,
                onViewAll: widget.onNavigateToRooms,
              ),
              const SizedBox(height: 14),
              _ActivitySection(
                vm: vm,
                onNavigateToBills: widget.onNavigateToBills,
                onTapItem: (item) {
                  if (item.status == 'lunas' && item.paymentId != null) {
                    if (widget.onOpenPaymentDetail != null) {
                      widget.onOpenPaymentDetail!(item.paymentId!);
                    } else {
                      widget.onNavigateToPayments();
                    }
                  } else if (item.billId != null) {
                    if (widget.onOpenBillDetail != null) {
                      widget.onOpenBillDetail!(item.billId!);
                    } else {
                      widget.onNavigateToBills();
                    }
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 16 / 8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/kos-bu-ririen.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.jet,
                child: const Icon(
                  Icons.home_work_rounded,
                  size: 48,
                  color: Colors.white54,
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Color(0xB8000000),
                    Color(0x22000000),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Text(
                      'KOS RICKY',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Kelola properti kos Anda dengan mudah',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OccupancyCard extends StatelessWidget {
  const _OccupancyCard({required this.vm});

  final DashboardViewModel vm;

  @override
  Widget build(BuildContext context) {
    final terisiFlex = vm.totalKamar > 0 ? vm.kamarTerisi : 0;
    final kosongFlex = vm.totalKamar > 0 ? vm.kamarKosong : 1;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kamar Terisi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slate500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${vm.kamarTerisi} ',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.jet,
                            ),
                          ),
                          TextSpan(
                            text: '/ ${vm.totalKamar} Kamar',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.slate400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kamar Kosong',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slate500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${vm.kamarKosong} ',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.sand500,
                            ),
                          ),
                          const TextSpan(
                            text: 'Siap',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.slate400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 12,
              color: AppColors.slate100,
              child: Row(
                children: [
                  if (terisiFlex > 0)
                    Expanded(
                      flex: terisiFlex,
                      child: Container(color: AppColors.jet),
                    ),
                  if (kosongFlex > 0)
                    Expanded(
                      flex: kosongFlex,
                      child: Container(
                        color: vm.totalKamar > 0
                            ? AppColors.sand300
                            : AppColors.slate200,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.onTap,
    required this.bars,
  });

  final String title;
  final String value;
  final String subtitle;
  final VoidCallback onTap;
  final List<double> bars;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate500,
                  ),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.slate100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.north_east_rounded,
                  size: 14,
                  color: AppColors.slate700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.jet,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.slate400,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: bars.map((h) {
                  return Container(
                    margin: const EdgeInsets.only(left: 2.5),
                    width: 3,
                    height: 18 * h,
                    decoration: BoxDecoration(
                      color: h >= 0.7 ? AppColors.jet : AppColors.slate300,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BillsSummaryCard extends StatelessWidget {
  const _BillsSummaryCard({
    required this.vm,
    required this.onViewBills,
  });

  final DashboardViewModel vm;
  final VoidCallback onViewBills;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Tagihan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slate500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${vm.totalTagihan} Tagihan',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.jet,
            ),
          ),
          const Text(
            'Lunas vs Belum Bayar',
            style: TextStyle(fontSize: 11.5, color: AppColors.slate400),
          ),
          const SizedBox(height: 14),
          _BillProgressRow(
            label: 'Lunas',
            count: vm.tagihanLunas,
            pct: vm.lunasPct,
            color: AppColors.emerald,
          ),
          const SizedBox(height: 10),
          _BillProgressRow(
            label: 'Belum Bayar',
            count: vm.tagihanBelumLunas,
            pct: vm.belumLunasPct,
            color: AppColors.sand400,
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          InkWell(
            onTap: onViewBills,
            borderRadius: BorderRadius.circular(10),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Lihat semua tagihan',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.jet,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: AppColors.jet,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BillProgressRow extends StatelessWidget {
  const _BillProgressRow({
    required this.label,
    required this.count,
    required this.pct,
    required this.color,
  });

  final String label;
  final int count;
  final int pct;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 78,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slate600,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 22,
              color: AppColors.slate100,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (pct / 100).clamp(0.0, 1.0),
                child: Container(
                  color: color,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: pct >= 12
                      ? Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 36,
          child: Text(
            '$pct%',
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.slate500,
            ),
          ),
        ),
      ],
    );
  }
}

class _ShowcaseRoomsCard extends StatelessWidget {
  const _ShowcaseRoomsCard({
    required this.rooms,
    required this.onViewAll,
  });

  final List<RoomModel> rooms;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kamar',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.jet,
                    ),
                  ),
                  Text(
                    'Ringkasan beberapa unit kamar kos',
                    style: TextStyle(fontSize: 11.5, color: AppColors.slate400),
                  ),
                ],
              ),
              IconButton(
                onPressed: onViewAll,
                tooltip: 'Lihat Semua Kamar',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.slate100,
                ),
                icon: const Icon(
                  Icons.open_in_full_rounded,
                  size: 16,
                  color: AppColors.slate700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (rooms.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Belum ada data kamar.',
                  style: TextStyle(fontSize: 13, color: AppColors.slate400),
                ),
              ),
            )
          else
            SizedBox(
              height: 190,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: rooms.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final room = rooms[index];
                  final imgUrl = room.gambarUrl;
                  return SizedBox(
                    width: 168,
                    child: InkWell(
                      onTap: onViewAll,
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.06),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    if (imgUrl != null)
                                      Image.network(
                                        imgUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) =>
                                            _roomPlaceholder(),
                                      )
                                    else
                                      _roomPlaceholder(),
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: StatusBadge(
                                        status: room.statusKamar,
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 6,
                                      left: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.6),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          'Lantai ${room.lantai}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Kamar ${room.nomorKamar}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.jet,
                              ),
                            ),
                            Text(
                              '${room.jumlahPenghuniAktif} / ${room.kapasitas} penghuni',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.slate400,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    formatCurrency(room.hargaBulanan),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.jet,
                                    ),
                                  ),
                                ),
                                const Text(
                                  '/ bln',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.slate400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _roomPlaceholder() {
    return Container(
      color: AppColors.slate100,
      child: const Center(
        child: Icon(
          Icons.bed_rounded,
          color: AppColors.slate400,
          size: 30,
        ),
      ),
    );
  }
}

class _ActivitySection extends StatelessWidget {
  const _ActivitySection({
    required this.vm,
    required this.onNavigateToBills,
    required this.onTapItem,
  });

  final DashboardViewModel vm;
  final VoidCallback onNavigateToBills;
  final ValueChanged<ActivityItem> onTapItem;

  @override
  Widget build(BuildContext context) {
    final activities = vm.filteredActivities;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Aktivitas Terbaru',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.jet,
                ),
              ),
              IconButton(
                onPressed: onNavigateToBills,
                tooltip: 'Buka Tagihan',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.jet,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(32, 32),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.north_east_rounded, size: 15),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Cari kamar / tenant / periode...',
              prefixIcon: Icon(Icons.search_rounded, size: 18),
            ),
            onChanged: vm.setSearchQuery,
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _MiniDropdown(
                  value: vm.filterFloor,
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Semua Lantai')),
                    DropdownMenuItem(value: '1', child: Text('Lantai 1')),
                    DropdownMenuItem(value: '2', child: Text('Lantai 2')),
                  ],
                  onChanged: (v) {
                    if (v != null) vm.setFilterFloor(v);
                  },
                ),
                const SizedBox(width: 8),
                _MiniDropdown(
                  value: vm.filterStatus,
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Semua Status')),
                    DropdownMenuItem(value: 'lunas', child: Text('Lunas')),
                    DropdownMenuItem(
                      value: 'belum_bayar',
                      child: Text('Belum Bayar'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) vm.setFilterStatus(v);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (activities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Tidak ada data yang sesuai filter.',
                  style: TextStyle(fontSize: 13, color: AppColors.slate400),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activities.length,
              separatorBuilder: (_, _) => const Divider(height: 18),
              itemBuilder: (context, index) {
                final item = activities[index];
                return InkWell(
                  onTap: () => onTapItem(item),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: item.status == 'lunas'
                                ? AppColors.emeraldBg
                                : AppColors.sand100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            item.status == 'lunas'
                                ? Icons.check_rounded
                                : Icons.receipt_long_rounded,
                            color: item.status == 'lunas'
                                ? AppColors.emeraldText
                                : AppColors.sand500,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kamar ${item.kamar ?? '-'}',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.jet,
                                ),
                              ),
                              Text(
                                '${formatPeriode(item.periode)}${item.tenantName != null ? ' · ${item.tenantName}' : ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.slate500,
                                ),
                              ),
                              Text(
                                formatDate(item.tanggal),
                                style: const TextStyle(
                                  fontSize: 10.5,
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
                              formatCurrency(item.jumlah),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.jet,
                              ),
                            ),
                            const SizedBox(height: 4),
                            StatusBadge(status: item.status),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _MiniDropdown extends StatelessWidget {
  const _MiniDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.slate700,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
