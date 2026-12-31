import 'payment_model.dart';
import 'room_model.dart';

double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

class RoomBillModel {
  const RoomBillModel({
    required this.id,
    required this.roomId,
    required this.periode,
    required this.jumlahTagihan,
    required this.jatuhTempo,
    required this.status,
    this.room,
    this.payment,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int roomId;
  final String periode;
  final double jumlahTagihan;
  final String jatuhTempo;
  final String status;
  final RoomModel? room;
  final PaymentModel? payment;
  final String? createdAt;
  final String? updatedAt;

  factory RoomBillModel.fromJson(Map<String, dynamic> json) {
    final paymentRaw = json['payment'];
    PaymentModel? parsedPayment;
    if (paymentRaw is Map<String, dynamic>) {
      parsedPayment = PaymentModel.fromJson(paymentRaw);
    } else if (paymentRaw is List && paymentRaw.isNotEmpty) {
      final first = paymentRaw.first;
      if (first is Map<String, dynamic>) {
        parsedPayment = PaymentModel.fromJson(first);
      }
    }

    return RoomBillModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      roomId: (json['room_id'] as num?)?.toInt() ?? 0,
      periode: (json['periode'] as String?) ?? '',
      jumlahTagihan: _parseDouble(json['jumlah_tagihan']),
      jatuhTempo: (json['jatuh_tempo'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'belum_bayar',
      room: json['room'] is Map<String, dynamic>
          ? RoomModel.fromJson(json['room'] as Map<String, dynamic>)
          : null,
      payment: parsedPayment,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }
}
