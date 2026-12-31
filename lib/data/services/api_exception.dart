import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  String? firstFieldError(String field) {
    final list = fieldErrors[field];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  factory ApiException.fromSupabase(Object error) {
    if (error is ApiException) return error;

    if (error is AuthException) {
      final raw = error.message;
      final lower = raw.toLowerCase();
      String message = raw;
      if (lower.contains('invalid login credentials')) {
        message = 'Email atau password salah.';
      } else if (lower.contains('email not confirmed')) {
        message = 'Email belum dikonfirmasi. Periksa inbox email Anda.';
      } else if (lower.contains('user already registered')) {
        message = 'Email sudah terdaftar.';
      } else if (lower.contains('password should be at least')) {
        message = 'Password minimal 6 karakter.';
      }
      final code = int.tryParse(error.statusCode ?? '');
      return ApiException(message: message, statusCode: code);
    }

    if (error is PostgrestException) {
      if (error.code == '23505') {
        return const ApiException(
          message:
              'Data duplikat sudah ada (misal nomor kamar/tagihan sudah terdaftar).',
          statusCode: 422,
        );
      }
      return ApiException(
        message: error.message.isNotEmpty
            ? error.message
            : 'Terjadi kesalahan pada database.',
        statusCode: 422,
      );
    }

    if (error is StorageException) {
      return ApiException(
        message: error.message.isNotEmpty
            ? error.message
            : 'Gagal mengunggah file ke storage.',
      );
    }

    if (error is SocketException || error is TimeoutException) {
      return const ApiException(
        message:
            'Tidak dapat terhubung ke Supabase. Periksa koneksi internet Anda.',
      );
    }

    return ApiException(message: error.toString());
  }

  @override
  String toString() => message;
}
