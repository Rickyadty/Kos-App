import 'room_model.dart';
import 'tenant_model.dart';

class RentalModel {
  const RentalModel({
    required this.id,
    required this.tenantId,
    required this.roomId,
    required this.tanggalMasuk,
    this.tanggalKeluar,
    required this.status,
    this.tenant,
    this.room,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int tenantId;
  final int roomId;
  final String tanggalMasuk;
  final String? tanggalKeluar;
  final String status;
  final TenantModel? tenant;
  final RoomModel? room;
  final String? createdAt;
  final String? updatedAt;

  factory RentalModel.fromJson(Map<String, dynamic> json) {
    return RentalModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      tenantId: (json['tenant_id'] as num?)?.toInt() ?? 0,
      roomId: (json['room_id'] as num?)?.toInt() ?? 0,
      tanggalMasuk: (json['tanggal_masuk'] as String?) ?? '',
      tanggalKeluar: json['tanggal_keluar'] as String?,
      status: (json['status'] as String?) ?? 'aktif',
      tenant: json['tenant'] is Map<String, dynamic>
          ? TenantModel.fromJson(json['tenant'] as Map<String, dynamic>)
          : null,
      room: json['room'] is Map<String, dynamic>
          ? RoomModel.fromJson(json['room'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }
}
