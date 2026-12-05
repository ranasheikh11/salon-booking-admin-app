import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../reviews/bloc/review_bloc.dart';

class ReviewsModerationSection extends StatefulWidget {
  const ReviewsModerationSection({super.key});

  @override
  State<ReviewsModerationSection> createState() => _ReviewsModerationSectionState();
}

class _ReviewsModerationSectionState extends State<ReviewsModerationSection> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('কাস্টমার রিভিউ মডারেশন', style: TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          BlocBuilder<ReviewBloc, ReviewState>(
            builder: (context, state) {
              if (state.reviews.isEmpty) {
                return const Text('এখনো কোনো কাস্টমার রিভিউ নেই।', style: TextStyle(color: AppColors.muted, fontSize: 11.5));
              }
              final visibleList = _showAll ? state.reviews : state.reviews.take(4).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...visibleList.map((r) => _reviewTile(context, r)),
                  if (state.reviews.length > 4)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: AppButton(
                        label: _showAll ? 'কম দেখুন' : 'সব রিভিউ দেখুন (${state.reviews.length}টি)',
                        variant: AppButtonVariant.outline,
                        compact: true,
                        onPressed: () => setState(() => _showAll = !_showAll),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _reviewTile(BuildContext context, dynamic r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${r.customerName} (${r.rating}★)', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.ink, fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(r.comment, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
              ],
            ),
          ),
          IconButton(
            tooltip: r.isVisible ? 'লুকান' : 'দেখান',
            onPressed: () => context.read<ReviewBloc>().add(ReviewToggled(r.id)),
            icon: Icon(r.isVisible ? Icons.visibility : Icons.visibility_off, color: AppColors.accent, size: 18),
          ),
          IconButton(
            onPressed: () async {
              final ok = await AppConfirmDialog.show(context, title: 'রিভিউ ডিলিট?', message: 'রিভিউটি স্থায়ীভাবে মুছে ফেলতে চান?');
              if (ok && context.mounted) context.read<ReviewBloc>().add(ReviewDeleted(r.id));
            },
            icon: const Icon(Icons.delete_outline, color: AppColors.dangerText, size: 18),
          ),
        ],
      ),
    );
  }
}
