import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../barbers/bloc/barber_bloc.dart';
import '../../bloc/seat_bloc.dart';
import '../../bloc/seat_event.dart';

class AddSeatSheet extends StatefulWidget {
  const AddSeatSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const AddSeatSheet(),
    );
  }

  @override
  State<AddSeatSheet> createState() => _AddSeatSheetState();
}

class _AddSeatSheetState extends State<AddSeatSheet> {
  final _formKey = GlobalKey<FormState>();
  final _numCtrl = TextEditingController();
  final _labelCtrl = TextEditingController();
  String? _barberId;

  @override
  void dispose() {
    _numCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barbers = context.watch<BarberBloc>().state.barbers;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('নতুন সিট যোগ করুন', style: TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              AppTextField(
                controller: _numCtrl,
                label: 'সিট নম্বর',
                hint: 'যেমন: 4',
                keyboardType: TextInputType.number,
                validator: (v) => AppValidators.positiveNumber(v, 'সিট নম্বর', min: 1),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _labelCtrl,
                label: 'সিটের নাম (ঐচ্ছিক)',
                hint: 'যেমন: সিট ৪',
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: _barberId,
                isExpanded: true,
                dropdownColor: AppColors.surface,
                decoration: InputDecoration(
                  labelText: 'নির্ধারিত স্টাইলিস্ট (ঐচ্ছিক)',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('কেউ নির্ধারিত নয়', overflow: TextOverflow.ellipsis)),
                  ...barbers.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name, overflow: TextOverflow.ellipsis))),
                ],
                onChanged: (v) => setState(() => _barberId = v),
              ),
              const SizedBox(height: 18),
              AppButton(
                label: 'সিট সেভ করুন',
                fullWidth: true,
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  final numVal = int.parse(_numCtrl.text.trim());
                  final label = _labelCtrl.text.trim().isEmpty ? 'সিট $numVal' : _labelCtrl.text.trim();
                  context.read<SeatBloc>().add(SeatCreated({
                        'seatNumber': numVal,
                        'label': label,
                        'assignedBarber': _barberId,
                      }));
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
