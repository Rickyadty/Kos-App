import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../models/room_model.dart';
import 'api_exception.dart';

class RoomService {
  RoomService({required this.client});

  final SupabaseClient client;

  static const _selectWithRentals =
      '*, rentals(id, status, tenant:tenants(name))';

  RoomModel _mapRoom(Map<String, dynamic> json) {
    final resolvedUrl = SupabaseConfig.resolveRoomImageUrl(
      client,
      json['gambar'] as String?,
    );
    return RoomModel.fromJson(json, resolvedImageUrl: resolvedUrl);
  }

  Future<List<RoomModel>> getRooms({int? lantai, String? status}) async {
    try {
      var query = client.from('rooms').select(_selectWithRentals);
      if (lantai != null) {
        query = query.eq('lantai', lantai);
      }

      final rows = await query.order('nomor_kamar', ascending: true);
      var rooms = rows
          .whereType<Map<String, dynamic>>()
          .map(_mapRoom)
          .toList();

      if (status != null && status.isNotEmpty) {
        rooms = rooms.where((r) => r.statusKamar == status).toList();
      }
      return rooms;
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<RoomModel> getRoom(int id) async {
    try {
      final row = await client
          .from('rooms')
          .select(_selectWithRentals)
          .eq('id', id)
          .single();
      return _mapRoom(row);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<String> _uploadRoomImage(String imagePath) async {
    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    final ext = imagePath.contains('.')
        ? imagePath.split('.').last.toLowerCase()
        : 'jpg';
    final normalizedExt = switch (ext) {
      'png' => 'png',
      'webp' => 'webp',
      _ => 'jpg',
    };
    final contentType = switch (normalizedExt) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
    final fileName =
        'room_${DateTime.now().millisecondsSinceEpoch}.$normalizedExt';

    await client.storage.from(SupabaseConfig.roomsBucket).uploadBinary(
          fileName,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: contentType,
          ),
        );
    return fileName;
  }

  Future<void> _deleteRoomImage(String? gambar) async {
    if (gambar == null || gambar.trim().isEmpty) return;
    if (gambar.startsWith('http://') || gambar.startsWith('https://')) return;
    try {
      await client.storage.from(SupabaseConfig.roomsBucket).remove([gambar]);
    } catch (_) {
      // Non-fatal cleanup
    }
  }

  Future<RoomModel> createRoom({
    required String nomorKamar,
    required int lantai,
    required double hargaBulanan,
    required int kapasitas,
    String? keterangan,
    String? imagePath,
  }) async {
    try {
      String? uploadedPath;
      if (imagePath != null && imagePath.isNotEmpty) {
        uploadedPath = await _uploadRoomImage(imagePath);
      }

      final payload = <String, dynamic>{
        'nomor_kamar': nomorKamar,
        'lantai': lantai,
        'harga_bulanan': hargaBulanan,
        'kapasitas': kapasitas,
        'keterangan': (keterangan?.trim().isNotEmpty ?? false)
            ? keterangan!.trim()
            : null,
        'gambar': ?uploadedPath,
      };

      final row = await client
          .from('rooms')
          .insert(payload)
          .select(_selectWithRentals)
          .single();
      return _mapRoom(row);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<RoomModel> updateRoom({
    required int id,
    required String nomorKamar,
    required int lantai,
    required double hargaBulanan,
    required int kapasitas,
    String? keterangan,
    String? imagePath,
  }) async {
    try {
      String? oldGambar;
      String? uploadedPath;

      if (imagePath != null && imagePath.isNotEmpty) {
        final existing = await client
            .from('rooms')
            .select('gambar')
            .eq('id', id)
            .maybeSingle();
        oldGambar = existing?['gambar'] as String?;
        uploadedPath = await _uploadRoomImage(imagePath);
      }

      final payload = <String, dynamic>{
        'nomor_kamar': nomorKamar,
        'lantai': lantai,
        'harga_bulanan': hargaBulanan,
        'kapasitas': kapasitas,
        'keterangan': (keterangan?.trim().isNotEmpty ?? false)
            ? keterangan!.trim()
            : null,
        'gambar': ?uploadedPath,
      };

      final row = await client
          .from('rooms')
          .update(payload)
          .eq('id', id)
          .select(_selectWithRentals)
          .single();

      if (uploadedPath != null && oldGambar != uploadedPath) {
        await _deleteRoomImage(oldGambar);
      }

      return _mapRoom(row);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<void> deleteRoom(int id) async {
    try {
      final existing = await client
          .from('rooms')
          .select('gambar')
          .eq('id', id)
          .maybeSingle();
      final oldGambar = existing?['gambar'] as String?;

      await client.from('rooms').delete().eq('id', id);
      await _deleteRoomImage(oldGambar);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }
}
