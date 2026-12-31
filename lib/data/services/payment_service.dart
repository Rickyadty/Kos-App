import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/pagination_meta.dart';
import '../models/payment_model.dart';
import 'api_exception.dart';

class PaymentService {
  PaymentService({required this.client});

  final SupabaseClient client;

  static const int _pageSize = 20;

  String _selectQuery({required bool innerBill}) =>
      '*, room_bill:room_bills${innerBill ? '!inner' : ''}(*, room:rooms(*)), payer:tenants(*), receiver:profiles(*)';

  Future<PaginatedResult<PaymentModel>> getPayments({
    int? payerTenantId,
    String? tanggalBayar,
    String? bulan,
    int page = 1,
  }) async {
    try {
      final from = (page - 1) * _pageSize;
      final to = from + _pageSize - 1;
      final hasBulan = bulan != null && bulan.isNotEmpty;

      var query = client
          .from('payments')
          .select(_selectQuery(innerBill: hasBulan));

      if (payerTenantId != null) {
        query = query.eq('payer_tenant_id', payerTenantId);
      }
      if (tanggalBayar != null && tanggalBayar.isNotEmpty) {
        query = query.eq('tanggal_bayar', tanggalBayar);
      }
      if (hasBulan) {
        query = query.eq('room_bill.periode', bulan);
      }

      final res = await query
          .order('created_at', ascending: false)
          .range(from, to)
          .count(CountOption.exact);

      final items = res.data
          .whereType<Map<String, dynamic>>()
          .map(PaymentModel.fromJson)
          .toList();
      final total = res.count;
      final lastPage = total > 0 ? ((total + _pageSize - 1) ~/ _pageSize) : 1;

      return PaginatedResult(
        items: items,
        meta: PaginationMeta(
          currentPage: page,
          lastPage: lastPage,
          perPage: _pageSize,
          total: total,
        ),
      );
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<PaymentModel> getPayment(int id) async {
    try {
      final row = await client
          .from('payments')
          .select(_selectQuery(innerBill: false))
          .eq('id', id)
          .single();
      return PaymentModel.fromJson(row);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<PaymentModel> createPayment({
    required int roomBillId,
    required int payerTenantId,
    required double jumlahBayar,
    required String tanggalBayar,
    String? keterangan,
  }) async {
    try {
      final rpcRes = await client.rpc(
        'record_payment',
        params: {
          'p_room_bill_id': roomBillId,
          'p_payer_tenant_id': payerTenantId,
          'p_jumlah_bayar': jumlahBayar,
          'p_tanggal_bayar': tanggalBayar,
          'p_keterangan': keterangan,
        },
      );
      final map = rpcRes as Map<String, dynamic>;
      final id = (map['id'] as num).toInt();
      return await getPayment(id);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }
}
