import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/theme_controller.dart';
import 'data/services/auth_service.dart';
import 'data/services/bill_service.dart';
import 'data/services/dashboard_service.dart';
import 'data/services/payment_service.dart';
import 'data/services/rental_service.dart';
import 'data/services/room_service.dart';
import 'data/services/tenant_service.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/auth/view_models/auth_view_model.dart';
import 'ui/features/auth/views/login_screen.dart';
import 'ui/features/bills/view_models/bills_view_model.dart';
import 'ui/features/dashboard/view_models/dashboard_view_model.dart';
import 'ui/features/payments/view_models/payments_view_model.dart';
import 'ui/features/rentals/view_models/rentals_view_model.dart';
import 'ui/features/rooms/view_models/rooms_view_model.dart';
import 'ui/features/shell/main_shell.dart';
import 'ui/features/tenants/view_models/tenants_view_model.dart';

class KosApp extends StatefulWidget {
  const KosApp({
    super.key,
    this.authViewModelOverride,
    this.supabaseClientOverride,
    this.themeController,
  });

  /// Optional overrides used by widget tests.
  final AuthViewModel? authViewModelOverride;
  final SupabaseClient? supabaseClientOverride;
  final ThemeController? themeController;

  @override
  State<KosApp> createState() => _KosAppState();
}

class _KosAppState extends State<KosApp> {
  late final ThemeController _themeController;
  late final AuthViewModel _authViewModel;
  late final DashboardViewModel _dashboardViewModel;
  late final RoomsViewModel _roomsViewModel;
  late final TenantsViewModel _tenantsViewModel;
  late final RentalsViewModel _rentalsViewModel;
  late final BillsViewModel _billsViewModel;
  late final PaymentsViewModel _paymentsViewModel;

  @override
  void initState() {
    super.initState();

    _themeController = widget.themeController ?? ThemeController();

    final client = widget.supabaseClientOverride ??
        (widget.authViewModelOverride != null
            ? widget.authViewModelOverride!.authService.client
            : Supabase.instance.client);

    final authService = AuthService(client: client);
    _authViewModel = widget.authViewModelOverride ??
        AuthViewModel(authService: authService);

    final dashboardService = DashboardService(client: client);
    final roomService = RoomService(client: client);
    final tenantService = TenantService(client: client);
    final rentalService = RentalService(client: client);
    final billService = BillService(client: client);
    final paymentService = PaymentService(client: client);

    _dashboardViewModel = DashboardViewModel(
      dashboardService: dashboardService,
      roomService: roomService,
    );
    _roomsViewModel = RoomsViewModel(roomService: roomService);
    _tenantsViewModel = TenantsViewModel(tenantService: tenantService);
    _rentalsViewModel = RentalsViewModel(
      rentalService: rentalService,
      tenantService: tenantService,
      roomService: roomService,
    );
    _billsViewModel = BillsViewModel(billService: billService);
    _paymentsViewModel = PaymentsViewModel(
      paymentService: paymentService,
      billService: billService,
      tenantService: tenantService,
      rentalService: rentalService,
    );

    if (widget.authViewModelOverride == null) {
      _authViewModel.initAuth();
    }
  }

  @override
  void dispose() {
    if (widget.themeController == null) {
      _themeController.dispose();
    }
    if (widget.authViewModelOverride == null) {
      _authViewModel.dispose();
    }
    _dashboardViewModel.dispose();
    _roomsViewModel.dispose();
    _tenantsViewModel.dispose();
    _rentalsViewModel.dispose();
    _billsViewModel.dispose();
    _paymentsViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Kos Ricky',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _themeController.themeMode,
          home: ListenableBuilder(
            listenable: _authViewModel,
            builder: (context, _) {
              final Widget screen;
              if (_authViewModel.isInitializing) {
                screen = const _SplashScreen(key: ValueKey('splash'));
              } else if (!_authViewModel.isAuthenticated) {
                screen = LoginScreen(
                  key: const ValueKey('login'),
                  viewModel: _authViewModel,
                );
              } else {
                screen = MainShell(
                  key: const ValueKey('main'),
                  themeController: _themeController,
                  authViewModel: _authViewModel,
                  dashboardViewModel: _dashboardViewModel,
                  roomsViewModel: _roomsViewModel,
                  tenantsViewModel: _tenantsViewModel,
                  rentalsViewModel: _rentalsViewModel,
                  billsViewModel: _billsViewModel,
                  paymentsViewModel: _paymentsViewModel,
                );
              }

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale:
                        Tween<double>(begin: 0.97, end: 1.0).animate(animation),
                    child: child,
                  ),
                ),
                child: screen,
              );
            },
          ),
        );
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF09090B),
              AppColors.jet,
              AppColors.slate800,
            ],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.home_rounded, color: Colors.white, size: 52),
              SizedBox(height: 14),
              Text(
                'Kos Ricky',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 22),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
