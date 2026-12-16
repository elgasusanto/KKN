import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class AkunScreen extends StatefulWidget {
  const AkunScreen({super.key});

  @override
  State<AkunScreen> createState() => _AkunScreenState();
}

class _AkunScreenState extends State<AkunScreen> {
  String _themeMode = 'Terang (Sage)';
  String _refreshInterval = '5 detik';
  bool _fullAlertEnabled = true;

  void _pickThemeMode() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        for (final mode in const ['Terang (Sage)', 'Otomatis']) {
          return ListTile(
            title: Text(mode, style: AppTextStyles.body),
            trailing: _themeMode == mode
                ? const Icon(Icons.check_rounded, color: AppColors.primary)
                : null,
            onTap: () {
              setState(() => _themeMode = mode);
              Navigator.pop(ctx);
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  void _pickRefreshInterval() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        for (final interval in const ['5 detik', '15 detik', '30 detik']) {
          return ListTile(
            title: Text(interval, style: AppTextStyles.body),
            trailing: _refreshInterval == interval
                ? const Icon(Icons.check_rounded, color: AppColors.primary)
                : null,
            onTap: () {
              setState(() => _refreshInterval = interval);
              Navigator.pop(ctx);
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Tentang Aplikasi', style: AppTextStyles.sectionTitle),
        content: Text(
          'Komposter Pintar — Monitoring Sampah KKN untuk pemantauan organik, anorganik, peta titik, dan tren.',
          style: AppTextStyles.bodyMuted,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Tutup', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Akun', style: AppTextStyles.pageTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('petugas@kkn.desa', style: AppTextStyles.cardTitle),
                      const SizedBox(height: 2),
                      Text('Petugas', style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              children: [
                ListTile(
                  title: Text('Mode Tampilan', style: AppTextStyles.body),
                  subtitle: Text(_themeMode, style: AppTextStyles.caption),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickThemeMode,
                ),
                const Divider(height: 1, color: AppColors.border),
                ListTile(
                  title: Text('Interval Auto-refresh', style: AppTextStyles.body),
                  subtitle: Text(_refreshInterval, style: AppTextStyles.caption),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickRefreshInterval,
                ),
                const Divider(height: 1, color: AppColors.border),
                SwitchListTile(
                  value: _fullAlertEnabled,
                  activeTrackColor: AppColors.primary,
                  title: Text(
                    'Notifikasi Kapasitas Penuh',
                    style: AppTextStyles.body,
                  ),
                  subtitle: Text(
                    _fullAlertEnabled ? 'Aktif (90% - 100%)' : 'Nonaktif',
                    style: AppTextStyles.caption,
                  ),
                  onChanged: (v) => setState(() => _fullAlertEnabled = v),
                ),
                const Divider(height: 1, color: AppColors.border),
                ListTile(
                  title: Text('Tentang Aplikasi', style: AppTextStyles.body),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _showAboutDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () => context.go(R.login),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.statusDanger,
              side: const BorderSide(color: AppColors.outline),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Keluar',
              style: AppTextStyles.button.copyWith(color: AppColors.statusDanger),
            ),
          ),
        ],
      ),
    );
  }
}
