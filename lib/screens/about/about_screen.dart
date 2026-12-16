import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_feedback.dart';

/// About the shop and how to reach the developer.
///
/// Every link here is a real one that belongs to the project owner; tapping a
/// link copies it so it can be opened anywhere, since the app ships no URL
/// launcher dependency.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const List<({String label, String value, IconData icon})> _links =
      <({String label, String value, IconData icon})>[
        (
          label: 'GreenCart store',
          value: 'https://e-commerce-website-nu-fawn.vercel.app/',
          icon: Icons.storefront_rounded,
        ),
        (
          label: 'Developer portfolio',
          value: 'https://my-protfolio-sand-alpha.vercel.app',
          icon: Icons.work_outline_rounded,
        ),
        (
          label: 'GitHub',
          value: 'https://github.com/Shaban-Bargal',
          icon: Icons.code_rounded,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.sm),
          child: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              side: const BorderSide(color: AppColors.outlineSoft),
            ),
          ),
        ),
        title: Text(
          'About',
          style: context.type.headlineMedium?.copyWith(letterSpacing: -0.4),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          physics: const BouncingScrollPhysics(),
          children: <Widget>[
            _buildHeader(context),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'About the shop',
              style: context.type.headlineSmall?.copyWith(fontSize: 16),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'FreshCart is the Flutter storefront for the GreenCart grocery '
              'shop. Every product, price and photograph on these screens '
              'comes from the shop database, so what you see is the live '
              'catalogue.',
              style: context.type.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Get in touch',
              style: context.type.headlineSmall?.copyWith(fontSize: 16),
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final ({String label, String value, IconData icon}) link
                in _links)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: _LinkTile(
                  label: link.label,
                  value: link.value,
                  icon: link.icon,
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.brLg,
                border: Border.all(color: AppColors.outlineSoft),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'FreshCart · version 1.0.0',
                      style: context.type.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: AppRadius.brXl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: AppRadius.brSm,
            ),
            child: const Icon(
              Icons.shopping_bag_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'FreshCart',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Fresh groceries, delivered with care.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.brLg,
      child: InkWell(
        borderRadius: AppRadius.brLg,
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: value));
          if (!context.mounted) return;
          showAppSnack(
            context,
            '$label link copied',
            tone: AppSnackTone.success,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brLg,
            border: Border.all(color: AppColors.outlineSoft),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: AppRadius.brXs,
                ),
                child: Icon(icon, size: 18, color: AppColors.accentDeep),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: context.type.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.copy_rounded,
                size: 16,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
