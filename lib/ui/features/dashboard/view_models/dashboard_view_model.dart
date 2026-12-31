import 'package:flutter/foundation.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/dashboard_model.dart';
import '../../../../data/models/room_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../data/services/dashboard_service.dart';
import '../../../../data/services/room_service.dart';

class ActivityItem {
  const ActivityItem({
    required this.key,
    required this.kamar,
    this.lantai,
    required this.periode,
    this.tenantName,
    required this.jumlah,
    required this.tanggal,
    required this.status,
    this.paymentId,
    this.billId,
  });

  final String key;
  final String? kamar;
  final int? lantai;
  final String periode;
  final String? tenantName;
  final double jumlah;
  final String tanggal;
  final String status; // 'lunas' | 'belum_bayar'
  final int? paymentId;
  final int? billId;
}

class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
    required this.dashboardService,
    required this.roomService,
  });

  final DashboardService dashboardService;
  final RoomService roomService;

  DashboardModel? _dashboard;
  List<RoomModel> _rooms = const [];
  bool _isLoading = false;
  String? _error;

  String _filterFloor = 'all'; // 'all' | '1' | '2'
  String _filterStatus = 'all'; // 'all' | 'lunas' | 'belum_bayar'
  String _searchQuery = '';

  DashboardModel? get dashboard => _dashboard;
  List<RoomModel> get rooms => _rooms;
  List<RoomModel> get showcaseRooms => _rooms.take(3).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filterFloor => _filterFloor;
  String get filterStatus => _filterStatus;
  String get searchQuery => _searchQuery;

  int get totalKamar => _dashboard?.totalKamar ?? 0;
  int get kamarTerisi => _dashboard?.occupiedRoomsCount ?? 0;
  int get kamarKosong => _dashboard?.kamarKosong ?? 0;
  int get terisiPct =>
      totalKamar > 0 ? ((kamarTerisi / totalKamar) * 100).round() : 0;
  int get kosongPct => totalKamar > 0 ? (100 - terisiPct) : 0;

  int get tagihanLunas => _dashboard?.tagihanLunas ?? 0;
  int get tagihanBelumLunas => _dashboard?.tagihanBelumLunas ?? 0;
  int get totalTagihan => tagihanLunas + tagihanBelumLunas;
  int get lunasPct =>
      totalTagihan > 0 ? ((tagihanLunas / totalTagihan) * 100).round() : 0;
  int get belumLunasPct => totalTagihan > 0 ? (100 - lunasPct) : 0;

  List<ActivityItem> get filteredActivities {
    final dash = _dashboard;
    if (dash == null) return const [];

    final items = <ActivityItem>[
      ...dash.recentPayments.map(
        (p) => ActivityItem(
          key: 'payment-${p.id}',
          kamar: p.roomBill?.room?.nomorKamar,
          lantai: p.roomBill?.room?.lantai,
          periode: p.roomBill?.periode ?? '',
          tenantName: p.payer?.name,
          jumlah: p.jumlahBayar,
          tanggal: p.tanggalBayar,
          status: 'lunas',
          paymentId: p.id,
          billId: p.roomBillId,
        ),
      ),
      ...dash.unpaidBills.map(
        (b) => ActivityItem(
          key: 'bill-${b.id}',
          kamar: b.room?.nomorKamar,
          lantai: b.room?.lantai,
          periode: b.periode,
          tenantName: (b.room?.activeTenantNames.isNotEmpty ?? false)
              ? b.room!.activeTenantNames.join(', ')
              : null,
          jumlah: b.jumlahTagihan,
          tanggal: b.jatuhTempo,
          status: 'belum_bayar',
          billId: b.id,
        ),
      ),
    ];

    items.sort((a, b) {
      final da = DateTime.tryParse(a.tanggal) ?? DateTime(1970);
      final db = DateTime.tryParse(b.tanggal) ?? DateTime(1970);
      return db.compareTo(da);
    });

    return items.where((item) {
      if (_filterFloor != 'all' && item.lantai?.toString() != _filterFloor) {
        return false;
      }
      if (_filterStatus != 'all' && item.status != _filterStatus) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final haystack =
            '${item.kamar ?? ''} ${item.tenantName ?? ''} ${formatPeriode(item.periode)}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  void setFilterFloor(String value) {
    _filterFloor = value;
    notifyListeners();
  }

  void setFilterStatus(String value) {
    _filterStatus = value;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        dashboardService.getDashboard(),
        roomService.getRooms(),
      ]);
      _dashboard = results[0] as DashboardModel;
      _rooms = results[1] as List<RoomModel>;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Gagal memuat data dashboard.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
