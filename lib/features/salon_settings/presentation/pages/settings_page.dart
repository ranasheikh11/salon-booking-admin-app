import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../auth/bloc/auth_bloc.dart';
import '../../../auth/bloc/auth_event.dart';
import '../../../auth/presentation/widgets/change_password_sheet.dart';
import '../../../blocked/presentation/widgets/blocked_list_section.dart';
import '../../../reviews/presentation/widgets/reviews_moderation_section.dart';
import '../../bloc/salon_settings_bloc.dart';
import '../../bloc/salon_settings_state.dart';
import '../widgets/cover_style_section.dart';
import '../widgets/footer_settings_form.dart';
import '../widgets/gallery_manager_section.dart';
import '../widgets/salon_info_form.dart';
import '../widgets/schedule_editor_section.dart';
import '../widgets/settings_menu_tile.dart';
import '../widgets/why_choose_us_form.dart';
import 'settings_sub_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
        child: Text(text, style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.4)),
      );

  Widget _divider() => const Divider(height: 1, thickness: 1, indent: 49, color: AppColors.border);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalonSettingsBloc, SalonSettingsState>(
      builder: (context, state) {
        if (state.viewStatus == SalonViewStatus.loading && state.salon == null) {
          return const AppLoader(fullScreen: true, label: 'সেটিংস লোড হচ্ছে...');
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _sectionLabel('সেলুন ও ওয়েবসাইট'),
            SettingsMenuTile(
              icon: Icons.photo_library_outlined,
              title: 'কভার ছবি ও স্টাইল-গ্যালারি',
              subtitle: 'হিরো কভার, স্টাইল শিরোনাম ও গ্যালারি ছবি',
              onTap: () => SettingsSubPage.push(
                context,
                title: 'কভার ও স্টাইল-গ্যালারি',
                builder: (s) => Column(children: [CoverStyleSection(salon: s), const SizedBox(height: 12), GalleryManagerSection(gallery: s.gallery)]),
              ),
            ),
            _divider(),
            SettingsMenuTile(
              icon: Icons.store_outlined,
              title: 'সেলুনের মূল তথ্য ও ম্যাপ',
              subtitle: 'নাম, ট্যাগলাইন, ফোন, ঠিকানা ও সুবিধাসমূহ',
              onTap: () => SettingsSubPage.push(context, title: 'সেলুনের মূল তথ্য', builder: (s) => SalonInfoForm(salon: s)),
            ),
            _divider(),
            SettingsMenuTile(
              icon: Icons.auto_awesome_outlined,
              title: 'কেন আমাদের বেছে নেবেন',
              subtitle: 'বৈশিষ্ট্য ব্যাজ, বিবরণ ও কোট',
              onTap: () => SettingsSubPage.push(context, title: 'কেন আমাদের বেছে নেবেন', builder: (s) => WhyChooseUsForm(info: s.whyChooseUs)),
            ),
            _divider(),
            SettingsMenuTile(
              icon: Icons.web_outlined,
              title: 'ওয়েবসাইট ফুটার তথ্য',
              subtitle: 'পরিচিতি, সোশ্যাল লিংক ও কপিরাইট',
              onTap: () => SettingsSubPage.push(context, title: 'ওয়েবসাইট ফুটার', builder: (s) => FooterSettingsForm(footer: s.footer)),
            ),
            _sectionLabel('সময় ও রিভিউ'),
            SettingsMenuTile(
              icon: Icons.schedule_outlined,
              title: 'সাপ্তাহিক সময়সূচি',
              subtitle: 'শনি–শুক্র খোলা ও বন্ধের সময়',
              onTap: () => SettingsSubPage.push(context, title: 'সাপ্তাহিক সময়সূচি', builder: (s) => ScheduleEditorSection(schedule: s.schedule)),
            ),
            _divider(),
            SettingsMenuTile(
              icon: Icons.reviews_outlined,
              title: 'কাস্টমার রিভিউ মডারেশন',
              subtitle: 'রিভিউ লুকানো, দেখানো বা ডিলিট',
              onTap: () => SettingsSubPage.push(context, title: 'কাস্টমার রিভিউ', builder: (_) => const ReviewsModerationSection()),
            ),
            _divider(),
            SettingsMenuTile(
              icon: Icons.block_outlined,
              title: 'ব্লক করা নম্বর তালিকা',
              subtitle: 'ভুয়া সিরিয়ালকারীকে আনব্লক করুন',
              onTap: () => SettingsSubPage.push(context, title: 'ব্লক তালিকা', builder: (_) => const BlockedListSection()),
            ),
            _sectionLabel('অ্যাকাউন্ট'),
            SettingsMenuTile(
              icon: Icons.lock_reset_outlined,
              title: 'পাসওয়ার্ড পরিবর্তন',
              subtitle: 'অ্যাডমিন লগইন পাসওয়ার্ড আপডেট করুন',
              onTap: () => ChangePasswordSheet.show(context),
            ),
            _divider(),
            SettingsMenuTile(
              icon: Icons.logout,
              title: 'লগআউট',
              subtitle: 'অ্যাডমিন অ্যাকাউন্ট থেকে বের হয়ে যান',
              danger: true,
              onTap: () async {
                final ok = await AppConfirmDialog.show(context, title: 'লগআউট করবেন?', message: 'আপনি কি অ্যাডমিন অ্যাকাউন্ট থেকে বের হতে চান?', confirmLabel: 'লগআউট');
                if (ok && context.mounted) context.read<AuthBloc>().add(const AuthLogoutRequested());
              },
            ),
          ],
        );
      },
    );
  }
}
