import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/generate_bills_result.dart';
import '../models/pagination_meta.dart';
import '../models/room_bill_model.dart';
import 'api_exception.dart';

class BillService {
  BillService({required this.client});

  final SupabaseClient client;

  static const int _pageSize = 20;
  static const _selectWithRelations =
      '*, room:rooms(*), payment:payments(*, payer:tenants(*), receiver:profiles(*))';

  Future<PaginatedResult<RoomBillModel>> getBills({
    String? periode,
    String? status,
    int? roomId,
    int page = 1,
  }) async {
    try {
      final from = (page - 1) * _pageSize;
      final to = from + _pageSize - 1;

      var query = client.from('room_bills').select(_selectWithRelations);

      if (periode != null && periode.isNotEmpty) {
        query = query.eq('periode', periode);
      }
      if (status != null && status.isNotEmpty) {
        query = query.eq('status', status);
      }
      if (roomId != null) {
        query = query.eq('room_id', roomId);
      }

      final res = await query
          .order('created_at', ascending: false)
          .range(from, to)
          .count(CountOption.exact);

      final items = res.data
          .whereType<Map<String, dynamic>>()
          .map(RoomBillModel.fromJson)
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

  Future<List<RoomBillModel>> getAllUnpaidBills() async {
    try {
      final rows = await client
          .from('room_bills')
          .select('*, room:rooms(*)')
          .eq('status', 'belum_bayar')
          .order('periode', ascending: false);

      return rows
          .whereType<Map<String, dynamic>>()
          .map(RoomBillModel.fromJson)
          .toList();
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<RoomBillModel> getBill(int id) async {
    try {
      final row = await client
          .from('room_bills')
          .select(_selectWithRelations)
          .eq('id', id)
          .single();
      return RoomBillModel.fromJson(row);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<GenerateBillsResult> generateBills(String periode) async {
    try {
      final res = await client.rpc(
        'generate_room_bills',
        params: {'p_periode': periode},
      );
      return GenerateBillsResult.fromJson(
        (res as Map<String, dynamic>?) ?? const {},
      );
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }
}
