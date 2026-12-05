import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/token_storage.dart';
import '../../../../core/services/fcm_service.dart';
import '../../../../core/services/socket_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/smooth_tab_switcher.dart';
import '../../../barbers/bloc/barber_bloc.dart';
import '../../../barbers/bloc/barber_event.dart';
import '../../../reviews/bloc/review_bloc.dart';
import '../../../salon_settings/bloc/salon_settings_bloc.dart';
import '../../../salon_settings/bloc/salon_settings_event.dart';
import '../../../salon_settings/presentation/pages/settings_page.dart';
import '../../../seats/bloc/seat_bloc.dart';
import '../../../seats/bloc/seat_event.dart';
import '../../../serials/bloc/serial_bloc.dart';
import '../../../serials/bloc/serial_event.dart';
import '../../../serials/presentation/pages/serials_page.dart';
import '../../../services/bloc/service_bloc.dart';
import '../../../services/bloc/service_event.dart';
import '../widgets/bloc_feedback_listener.dart';
import 'dashboard_page.dart';
import 'shop_manage_page.dart';

class AdminShellPage extends StatefulWidget {
  const AdminShellPage({super.key});

  @override
  State<AdminShellPage> createState() => _AdminShellPageState();
}

class _AdminShellPageState extends State<AdminShellPage> {
  int _tabIndex = 0;
  final _socket = SocketService();

  @override
  void initState() {
    super.initState();
    _fetchAll();
    _connectRealtime();
  }

  Future<void> _fetchAll() async {
    if (!mounted) return;
    context.read<SalonSettingsBloc>().add(const SalonSettingsFetched());
    context.read<SerialBloc>().add(const SerialsFetched());
    context.read<BarberBloc>().add(const BarbersFetched());
    context.read<SeatBloc>().add(const SeatsFetched());
    context.read<ServiceBloc>().add(const ServicesFetched());
    context.read<ReviewBloc>().add(const ReviewsFetched());
  }

  Future<void> _connectRealtime() async {
    final token = await context.read<TokenStorage>().getToken();
    _socket.connect(token: token, onUpdate: (_) { if (mounted) _fetchAll(); });
    if (!mounted) return;
    context.read<FcmService>().listenForeground((title, body) {
      if (!mounted) return;
      AppSnackbar.show(context, message: '$title — $body');
      _fetchAll();
    });
  }

  @override
  void dispose() {
    _socket.disconnect();
    super.dispose();
  }

  Future<void> _openWebsitePreview() async {
    final uri = Uri.tryParse(ApiEndpoints.websiteUrl);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) AppSnackbar.show(context, message: 'ওয়েবসাইট ওপেন করা যায়নি: $uri', type: AppSnackType.error);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(onRefreshAll: _fetchAll, onOpenSettings: () => setState(() => _tabIndex = 3)),
      const SerialsPage(),
      const ShopManagePage(),
      const SettingsPage(),
    ];

    return BlocFeedbackListener(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('সেলুন অ্যাডমিন ড্যাশবোর্ড', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppColors.border)),
          actions: [
            IconButton(tooltip: 'ওয়েবসাইট প্রিভিউ', onPressed: _openWebsitePreview, icon: const Icon(Icons.open_in_new_rounded, size: 20, color: AppColors.accent)),
          ],
        ),
        body: SmoothTabSwitcher(index: _tabIndex, children: pages),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
          child: BottomNavigationBar(
            currentIndex: _tabIndex,
            onTap: (i) => setState(() => _tabIndex = i),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'ড্যাশবোর্ড'),
              BottomNavigationBarItem(icon: Icon(Icons.format_list_numbered), label: 'সিরিয়াল'),
              BottomNavigationBarItem(icon: Icon(Icons.storefront_outlined), label: 'সিট ও টিম'),
              BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'সেটিংস'),
            ],
          ),
        ),
      ),
    );
  }
}
