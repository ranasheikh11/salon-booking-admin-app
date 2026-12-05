import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/network/network_caller.dart';
import 'core/network/token_storage.dart';
import 'core/services/fcm_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_loader.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/auth/bloc/auth_state.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/barbers/bloc/barber_bloc.dart';
import 'features/barbers/data/barber_repository.dart';
import 'features/blocked/data/blocked_repository.dart';
import 'features/dashboard/presentation/pages/admin_shell_page.dart';
import 'features/reviews/bloc/review_bloc.dart';
import 'features/reviews/data/review_repository.dart';
import 'features/salon_settings/bloc/salon_settings_bloc.dart';
import 'features/salon_settings/data/salon_settings_repository.dart';
import 'features/seats/bloc/seat_bloc.dart';
import 'features/seats/data/seat_repository.dart';
import 'features/serials/bloc/serial_bloc.dart';
import 'features/serials/data/serial_repository.dart';
import 'features/services/bloc/service_bloc.dart';
import 'features/services/data/service_repository.dart';

class SalonAdminApp extends StatelessWidget {
  final NetworkCaller? networkCaller;
  final TokenStorage? tokenStorage;
  final FcmService? fcmService;
  final bool useGoogleFonts;

  const SalonAdminApp({
    super.key,
    this.networkCaller,
    this.tokenStorage,
    this.fcmService,
    this.useGoogleFonts = true,
  });

  @override
  Widget build(BuildContext context) {
    final storage = tokenStorage ?? TokenStorage();
    final caller = networkCaller ?? NetworkCaller(tokenStorage: storage);
    final fcm = fcmService ?? FcmService();

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: storage),
        RepositoryProvider.value(value: fcm),
        RepositoryProvider(create: (_) => AuthRepository(caller: caller, storage: storage)),
        RepositoryProvider(create: (_) => SalonSettingsRepository(caller)),
        RepositoryProvider(create: (_) => SerialRepository(caller)),
        RepositoryProvider(create: (_) => BarberRepository(caller)),
        RepositoryProvider(create: (_) => SeatRepository(caller)),
        RepositoryProvider(create: (_) => ServiceRepository(caller)),
        RepositoryProvider(create: (_) => ReviewRepository(caller)),
        RepositoryProvider(create: (_) => BlockedRepository(caller)),
      ],
      child: Builder(
        builder: (context) {
          final authBloc = AuthBloc(repo: context.read<AuthRepository>(), fcm: fcm)
            ..add(const AuthCheckRequested());
          caller.onUnauthorized = () => authBloc.add(const AuthSessionExpired());

          return MultiBlocProvider(
            providers: [
              BlocProvider.value(value: authBloc),
              BlocProvider(create: (c) => SalonSettingsBloc(c.read<SalonSettingsRepository>())),
              BlocProvider(create: (c) => SerialBloc(c.read<SerialRepository>())),
              BlocProvider(create: (c) => BarberBloc(c.read<BarberRepository>())),
              BlocProvider(create: (c) => SeatBloc(c.read<SeatRepository>())),
              BlocProvider(create: (c) => ServiceBloc(c.read<ServiceRepository>())),
              BlocProvider(create: (c) => ReviewBloc(c.read<ReviewRepository>())),
            ],
            child: MaterialApp(
              title: 'সেলুন অ্যাডমিন',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.dark(useGoogleFonts: useGoogleFonts),
              home: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  if (state.status == AuthStatus.initial || state.status == AuthStatus.loading && state.admin == null) {
                    return const Scaffold(body: AppLoader(fullScreen: true, label: 'লোড হচ্ছে...'));
                  }
                  if (state.status == AuthStatus.authenticated) {
                    return const AdminShellPage();
                  }
                  return const LoginPage();
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
