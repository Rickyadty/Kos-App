import 'package:flutter_test/flutter_test.dart';
import 'package:kos_app/app.dart';
import 'package:kos_app/core/theme/theme_controller.dart';
import 'package:kos_app/core/utils/formatters.dart';
import 'package:kos_app/data/models/dashboard_model.dart';
import 'package:kos_app/data/models/payment_model.dart';
import 'package:kos_app/data/models/room_bill_model.dart';
import 'package:kos_app/data/models/room_model.dart';
import 'package:kos_app/data/models/user_model.dart';
import 'package:kos_app/data/services/auth_service.dart';
import 'package:kos_app/ui/core/theme/app_theme.dart';
import 'package:kos_app/ui/core/widgets/animated_tab_stack.dart';
import 'package:kos_app/ui/features/auth/view_models/auth_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _UnauthenticatedAuthViewModel extends AuthViewModel {
  _UnauthenticatedAuthViewModel(SupabaseClient client)
      : super(authService: AuthService(client: client));

  @override
  bool get isInitializing => false;

  @override
  bool get isAuthenticated => false;
}

void main() {
  group('Formatters', () {
    test('formatCurrency formats Indonesian Rupiah correctly', () {
      expect(formatCurrency(null), '-');
      expect(formatCurrency(0), 'Rp 0');
      expect(formatCurrency(800000), 'Rp 800.000');
      expect(formatCurrency(1000000), 'Rp 1.000.000');
      expect(formatCurrency(12500000), 'Rp 12.500.000');
      expect(formatCurrency(-50000), '-Rp 50.000');
    });

    test('formatDate formats ISO dates in Indonesian', () {
      expect(formatDate(null), '-');
      expect(formatDate('2026-09-01'), '01 September 2026');
      expect(formatDate('2026-12-31T10:00:00.000000Z'), '31 Desember 2026');
    });

    test('formatPeriode formats YYYY-MM in Indonesian', () {
      expect(formatPeriode(null), '-');
      expect(formatPeriode('2026-08'), 'Agustus 2026');
      expect(formatPeriode('2026-01'), 'Januari 2026');
    });
  });

  group('Models JSON parsing (Supabase shapes)', () {
    test('UserModel parses UUID id correctly', () {
      final user = UserModel.fromJson({
        'id': '550e8400-e29b-41d4-a716-446655440000',
        'name': 'Ricky',
        'email': 'ricky@kos.test',
        'role': 'pemilik',
      });

      expect(user.id, '550e8400-e29b-41d4-a716-446655440000');
      expect(user.role, 'pemilik');
    });

    test('RoomModel computes status and activeTenantNames from nested rentals', () {
      final emptyRoom = RoomModel.fromJson({
        'id': 1,
        'nomor_kamar': '101',
        'lantai': 1,
        'harga_bulanan': 1000000,
        'kapasitas': 2,
        'rentals': [
          {
            'id': 10,
            'status': 'selesai',
            'tenant': {'name': 'Mantan Penghuni'},
          }
        ],
      });
      expect(emptyRoom.jumlahPenghuniAktif, 0);
      expect(emptyRoom.statusKamar, 'kosong');
      expect(emptyRoom.activeTenantNames, isEmpty);

      final halfRoom = RoomModel.fromJson(
        {
          'id': 2,
          'nomor_kamar': '102',
          'lantai': 1,
          'harga_bulanan': '1000000.00',
          'kapasitas': 2,
          'rentals': [
            {
              'id': 11,
              'status': 'aktif',
              'tenant': {'name': 'Budi Santoso'},
            },
          ],
        },
        resolvedImageUrl: 'https://example.supabase.co/storage/v1/rooms/102.jpg',
      );
      expect(halfRoom.jumlahPenghuniAktif, 1);
      expect(halfRoom.statusKamar, 'terisi');
      expect(halfRoom.activeTenantNames, ['Budi Santoso']);
      expect(halfRoom.occupancyRatio, 0.5);
      expect(halfRoom.gambarUrl, startsWith('https://example.supabase.co'));

      final fullRoom = RoomModel.fromJson({
        'id': 3,
        'nomor_kamar': '103',
        'lantai': 1,
        'harga_bulanan': 1000000,
        'kapasitas': 2,
        'rentals': [
          {'id': 12, 'status': 'aktif', 'tenant': {'name': 'Andi'}},
          {'id': 13, 'status': 'aktif', 'tenant': {'name': 'Candra'}},
        ],
      });
      expect(fullRoom.jumlahPenghuniAktif, 2);
      expect(fullRoom.statusKamar, 'penuh');
      expect(fullRoom.activeTenantNames, ['Andi', 'Candra']);
    });

    test('RoomBillModel handles payment as both Map and List', () {
      final billFromMap = RoomBillModel.fromJson({
        'id': 5,
        'room_id': 1,
        'periode': '2026-09',
        'jumlah_tagihan': 1000000,
        'jatuh_tempo': '2026-09-10',
        'status': 'lunas',
        'payment': {
          'id': 9,
          'room_bill_id': 5,
          'payer_tenant_id': 2,
          'jumlah_bayar': 1000000,
          'tanggal_bayar': '2026-09-06',
          'diterima_oleh': '550e8400-e29b-41d4-a716-446655440000',
        },
      });
      expect(billFromMap.payment?.id, 9);
      expect(
        billFromMap.payment?.diterimaOleh,
        '550e8400-e29b-41d4-a716-446655440000',
      );

      final billFromList = RoomBillModel.fromJson({
        'id': 6,
        'room_id': 1,
        'periode': '2026-10',
        'jumlah_tagihan': '1000000',
        'jatuh_tempo': '2026-10-10',
        'status': 'lunas',
        'payment': [
          {
            'id': 12,
            'room_bill_id': 6,
            'payer_tenant_id': 2,
            'jumlah_bayar': '1000000.00',
            'tanggal_bayar': '2026-10-05',
          }
        ],
      });
      expect(billFromList.payment?.id, 12);
      expect(billFromList.payment?.jumlahBayar, 1000000.0);
    });

    test('DashboardModel and PaymentModel parse nested relations', () {
      final dashboard = DashboardModel.fromJson({
        'total_kamar': 20,
        'kamar_kosong': 10,
        'kamar_terisi': 6,
        'kamar_penuh': 4,
        'total_tenant_aktif': 14,
        'tagihan_belum_lunas': 5,
        'tagihan_lunas': 15,
        'total_pembayaran_bulan_ini': '12000000',
      });
      final payment = PaymentModel.fromJson({
        'id': 1,
        'room_bill_id': 5,
        'payer_tenant_id': 2,
        'jumlah_bayar': 1000000,
        'tanggal_bayar': '2026-09-06',
        'diterima_oleh': 'abc-uuid',
      });

      expect(dashboard.occupiedRoomsCount, 10);
      expect(dashboard.totalTagihan, 20);
      expect(payment.diterimaOleh, 'abc-uuid');
    });
  });

  testWidgets('KosApp shows LoginScreen with Masuk & Daftar toggle', (tester) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'dummy-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    final vm = _UnauthenticatedAuthViewModel(client);
    addTearDown(() {
      vm.dispose();
      client.dispose();
    });

    await tester.pumpWidget(KosApp(authViewModelOverride: vm));
    await tester.pumpAndSettle();

    expect(find.text('Sistem Manajemen Kos'), findsOneWidget);
    expect(find.text('Masuk ke Sistem'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
  });

  testWidgets('AnimatedTabStack transitions smoothly between tabs', (tester) async {
    int currentIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: AnimatedTabStack(
                index: currentIndex,
                children: const [
                  Center(child: Text('Tab Satu')),
                  Center(child: Text('Tab Dua')),
                ],
              ),
              floatingActionButton: FloatingActionButton(
                onPressed: () => setState(() => currentIndex = 1),
                child: const Icon(Icons.arrow_forward),
              ),
            );
          },
        ),
      ),
    );

    expect(find.text('Tab Satu'), findsOneWidget);
    expect(find.text('Tab Dua'), findsNothing);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Tab Satu'), findsNothing);
    expect(find.text('Tab Dua'), findsOneWidget);
  });

  group('Theme & Account UI', () {
    test('ThemeController persists ThemeMode changes', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = ThemeController();
      await controller.init();
      expect(controller.themeMode, ThemeMode.system);

      await controller.setThemeMode(ThemeMode.dark);
      expect(controller.themeMode, ThemeMode.dark);

      final reloaded = ThemeController();
      await reloaded.init();
      expect(reloaded.themeMode, ThemeMode.dark);

      await reloaded.setThemeMode(ThemeMode.light);
      expect(reloaded.themeMode, ThemeMode.light);
      controller.dispose();
      reloaded.dispose();
    });

    test('AppTheme light and dark themes both provide AppPalette', () {
      expect(AppTheme.lightTheme.extension<AppPalette>(), isNotNull);
      expect(AppTheme.darkTheme.extension<AppPalette>(), isNotNull);
      expect(
        AppTheme.lightTheme.extension<AppPalette>()!.canvas,
        isNot(AppTheme.darkTheme.extension<AppPalette>()!.canvas),
      );
    });

    testWidgets('LoginScreen shows Lupa password? and opens Reset Password dialog',
        (tester) async {
      final client = SupabaseClient(
        'https://example.supabase.co',
        'dummy-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      final vm = _UnauthenticatedAuthViewModel(client);
      addTearDown(() {
        vm.dispose();
        client.dispose();
      });

      await tester.pumpWidget(KosApp(authViewModelOverride: vm));
      await tester.pumpAndSettle();

      expect(find.text('Lupa password?'), findsOneWidget);
      await tester.tap(find.text('Lupa password?'));
      await tester.pumpAndSettle();

      expect(find.text('Reset Password'), findsOneWidget);
      expect(find.text('Kirim Link'), findsOneWidget);
    });
  });
}
