import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_admin/core/theme/app_colors.dart';
import 'package:salon_admin/core/utils/validators.dart';
import 'package:salon_admin/core/widgets/app_button.dart';
import 'package:salon_admin/core/widgets/app_text_field.dart';
import 'package:salon_admin/core/widgets/sheet_header.dart';
import '../../../services/bloc/service_bloc.dart';
import '../../bloc/serial_bloc.dart';
import '../../bloc/serial_event.dart';
import 'guest_count_chips.dart';
import 'walkin_service_chips.dart';

class AddWalkInSheet extends StatefulWidget {
  const AddWalkInSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        enableDrag: true,
        isDismissible: true,
        backgroundColor: AppColors.card,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (_) => const AddWalkInSheet(),
      );

  @override
  State<AddWalkInSheet> createState() => _AddWalkInSheetState();
}

class _AddWalkInSheetState extends State<AddWalkInSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final Set<String> _selectedIds = {};
  int _guestCount = 1;
  String _serviceErr = '';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedIds.isEmpty) {
      setState(() => _serviceErr = 'কমপক্ষে ১টি সার্ভিস সিলেক্ট করুন');
      return;
    }
    context.read<SerialBloc>().add(WalkInSerialAdded(
          customerName: _nameCtrl.text,
          customerPhone: _phoneCtrl.text,
          guestCount: _guestCount,
          serviceIds: _selectedIds.toList(),
        ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final services = context.watch<ServiceBloc>().state.services.where((s) => s.isActive).toList();
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.86),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHeader(title: 'ওয়াক-ইন সিরিয়াল যোগ করুন'),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(controller: _nameCtrl, label: 'কাস্টমারের নাম', hint: 'যেমন: সাকিব', validator: (v) => AppValidators.requiredText(v, 'নাম', minLength: 2)),
                      const SizedBox(height: 10),
                      AppTextField(controller: _phoneCtrl, label: 'মোবাইল নম্বর (ঐচ্ছিক)', hint: '017XXXXXXXX', keyboardType: TextInputType.phone, validator: (v) => AppValidators.bdPhone(v, optional: true)),
                      const SizedBox(height: 12),
                      GuestCountChips(value: _guestCount, onChanged: (n) => setState(() => _guestCount = n)),
                      const SizedBox(height: 12),
                      const Text('সার্ভিস নির্বাচন করুন', style: TextStyle(color: AppColors.ink, fontSize: 11.5, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      WalkinServiceChips(
                        services: services,
                        selectedIds: _selectedIds,
                        onToggle: (id) => setState(() {
                          _selectedIds.contains(id) ? _selectedIds.remove(id) : _selectedIds.add(id);
                          _serviceErr = '';
                        }),
                      ),
                      if (_serviceErr.isNotEmpty) ...[const SizedBox(height: 6), Text(_serviceErr, style: const TextStyle(color: AppColors.dangerText, fontSize: 11.5))],
                      const SizedBox(height: 16),
                      AppButton(label: 'সিরিয়াল যোগ করুন', fullWidth: true, onPressed: _submit),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
