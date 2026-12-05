import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/blocked_model.dart';
import '../../data/blocked_repository.dart';

class BlockedListSection extends StatefulWidget {
  const BlockedListSection({super.key});

  @override
  State<BlockedListSection> createState() => _BlockedListSectionState();
}

class _BlockedListSectionState extends State<BlockedListSection> {
  List<BlockedContactModel> _items = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await context.read<BlockedRepository>().listBlocked();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _items = res.data ?? const [];
    });
  }

  Future<void> _unblock(String id) async {
    final res = await context.read<BlockedRepository>().unblock(id);
    if (!mounted) return;
    AppSnackbar.show(context, message: res.success ? 'আনব্লক করা হয়েছে' : res.message, type: res.success ? AppSnackType.success : AppSnackType.error);
    if (res.success) _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const AppLoader(label: 'ব্লক তালিকা লোড হচ্ছে...');
    if (_items.isEmpty) {
      return const AppEmptyState(icon: Icons.block_outlined, title: 'কোনো ব্লক করা নম্বর নেই', description: 'ভুয়া সিরিয়ালকারীকে সিরিয়াল কার্ড থেকে ব্লক করলে এখানে দেখাবে।');
    }
    return Column(
      children: _items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.phone.isEmpty ? 'অজানা নম্বর' : item.phone, style: const TextStyle(color: AppColors.ink, fontSize: 13, fontWeight: FontWeight.w700)),
                      Text(item.reason, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                    ],
                  ),
                ),
                AppButton(label: 'আনব্লক', compact: true, variant: AppButtonVariant.outline, onPressed: () => _unblock(item.id)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
