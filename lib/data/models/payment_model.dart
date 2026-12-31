import 'room_bill_model.dart';
import 'tenant_model.dart';
import 'user_model.dart';

double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

class PaymentModel {
  const PaymentModel({
    required this.id,
    required this.roomBillId,
    required this.payerTenantId,
    required this.jumlahBayar,
    required this.tanggalBayar,
    this.diterimaOleh,
    this.keterangan,
    this.roomBill,
    this.payer,
    this.receiver,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int roomBillId;
  final int payerTenantId;
  final double jumlahBayar;
  final String tanggalBayar;
  final String? diterimaOleh;
  final String? keterangan;
  final RoomBillModel? roomBill;
  final TenantModel? payer;
  final UserModel? receiver;
  final String? createdAt;
  final String? updatedAt;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      roomBillId: (json['room_bill_id'] as num?)?.toInt() ?? 0,
      payerTenantId: (json['payer_tenant_id'] as num?)?.toInt() ?? 0,
      jumlahBayar: _parseDouble(json['jumlah_bayar']),
      tanggalBayar: (json['tanggal_bayar'] as String?) ?? '',
      diterimaOleh: json['diterima_oleh']?.toString(),
      keterangan: json['keterangan'] as String?,
      roomBill: json['room_bill'] is Map<String, dynamic>
          ? RoomBillModel.fromJson(json['room_bill'] as Map<String, dynamic>)
          : null,
      payer: json['payer'] is Map<String, dynamic>
          ? TenantModel.fromJson(json['payer'] as Map<String, dynamic>)
          : null,
      receiver: json['receiver'] is Map<String, dynamic>
          ? UserModel.fromJson(json['receiver'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }
}
