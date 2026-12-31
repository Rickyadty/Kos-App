import 'package:flutter/foundation.dart';

import '../../../../data/models/pagination_meta.dart';
import '../../../../data/models/payment_model.dart';
import '../../../../data/models/room_bill_model.dart';
import '../../../../data/models/tenant_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../data/services/bill_service.dart';
import '../../../../data/services/payment_service.dart';
import '../../../../data/services/rental_service.dart';
import '../../../../data/services/tenant_service.dart';

class PaymentFormOptions {
  const PaymentFormOptions({
    required this.unpaidBills,
    required this.activeTenants,
  });

  final List<RoomBillModel> unpaidBills;
  final List<TenantModel> activeTenants;
}

class PaymentsViewModel extends ChangeNotifier {
  PaymentsViewModel({
    required this.paymentService,
    required this.billService,
    required this.tenantService,
    required this.rentalService,
  });

  final PaymentService paymentService;
  final BillService billService;
  final TenantService tenantService;
  final RentalService rentalService;

  final List<PaymentModel> _payments = [];
  PaginationMeta? _meta;
  String _bulanFilter = '';
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  List<PaymentModel> get payments => List.unmodifiable(_payments);
  PaginationMeta? get meta => _meta;
  String get bulanFilter => _bulanFilter;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _meta?.hasMore ?? false;
  String? get error => _error;

  Future<void> setBulanFilter(String bulan) async {
    if (_bulanFilter == bulan) return;
    _bulanFilter = bulan;
    notifyListeners();
    await loadPayments();
  }

  Future<void> loadPayments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await paymentService.getPayments(
        bulan: _bulanFilter,
        page: 1,
      );
      _payments
        ..clear()
        ..addAll(result.items);
      _meta = result.meta;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Gagal memuat data pembayaran.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = (_meta?.currentPage ?? 1) + 1;
      final result = await paymentService.getPayments(
        bulan: _bulanFilter,
        page: nextPage,
      );
      _payments.addAll(result.items);
      _meta = result.meta;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<PaymentModel> getPaymentDetail(int id) =>
      paymentService.getPayment(id);

  Future<PaymentFormOptions> loadFormOptions() async {
    final results = await Future.wait([
      billService.getAllUnpaidBills(),
      tenantService.getAllActiveTenants(),
    ]);
    return PaymentFormOptions(
      unpaidBills: results[0] as List<RoomBillModel>,
      activeTenants: results[1] as List<TenantModel>,
    );
  }

  /// Fetches active resident tenant IDs for the given room so the payer dropdown
  /// can highlight and pre-select the room's actual active residents.
  Future<Set<int>> getActiveResidentIdsForRoom(int roomId) async {
    try {
      final result = await rentalService.getRentals(
        roomId: roomId,
        status: 'aktif',
        page: 1,
      );
      return result.items.map((r) => r.tenantId).toSet();
    } catch (_) {
      return const {};
    }
  }

  Future<PaymentModel> createPayment({
    required int roomBillId,
    required int payerTenantId,
    required double jumlahBayar,
    required String tanggalBayar,
    String? keterangan,
  }) async {
    final payment = await paymentService.createPayment(
      roomBillId: roomBillId,
      payerTenantId: payerTenantId,
      jumlahBayar: jumlahBayar,
      tanggalBayar: tanggalBayar,
      keterangan: keterangan,
    );
    await loadPayments();
    return payment;
  }
}
