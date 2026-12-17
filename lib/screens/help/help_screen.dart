import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_feedback.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const String supportEmail = 'shabanpargal20@gmail.com';

  static const List<(String, String)> _questions = <(String, String)>[
    (
      'How do I place an order?',
      'Add what you need to the basket, open the Basket tab, tap Checkout, '
          'confirm your delivery details and the order is placed.',
    ),
    (
      'Where do I find my orders?',
      'Every order you place is saved to your account. Open the Orders tab in '
          'the bottom bar and it loads them newest first.',
    ),
    (
      'How do I pay?',
      'Orders are cash on delivery. You pay when the basket arrives at your '
          'door.',
    ),
    (
      'How do I save an item for later?',
      'Tap the heart on any product card. Saved items live in the Saved tab.',
    ),
    (
      'Why do I have to sign in?',
      'Orders belong to an account, so the store can show your own order '
          'history and delivery details.',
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
          'Help & support',
          style: context.type.headlineMedium?.copyWith(letterSpacing: -0.4),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: AppRadius.brXl,
                boxShadow: AppShadows.accentGlow,
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: AppRadius.brXs,
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'How can we help?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Quick answers first, then our email if you still '
                          'need a hand.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Common questions',
              style: context.type.titleLarge?.copyWith(fontSize: 15),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.brLg,
                border: Border.all(color: AppColors.outlineSoft),
                boxShadow: AppShadows.card,
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: <Widget>[
                  for (int index = 0; index < _questions.length; index++) ...<
                    Widget
                  >[
                    if (index > 0)
                      const Divider(height: 1, indent: AppSpacing.md),
                    Theme(
                      data: Theme.of(
                        context,
                      ).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          0,
                          AppSpacing.md,
                          AppSpacing.md,
                        ),
                        iconColor: AppColors.accent,
                        collapsedIconColor: AppColors.textSecondary,
                        title: Text(
                          _questions[index].$1,
                          style: context.type.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        children: <Widget>[
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _questions[index].$2,
                              style: context.type.bodySmall?.copyWith(
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Still stuck?',
              style: context.type.titleLarge?.copyWith(fontSize: 15),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.brLg,
                border: Border.all(color: AppColors.outlineSoft),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.oceanSoft,
                          borderRadius: AppRadius.brXs,
                        ),
                        child: const Icon(
                          Icons.mail_outline_rounded,
                          color: AppColors.ocean,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Email the FreshCart team',
                              style: context.type.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              supportEmail,
                              style: context.type.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 44,
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accentDeep,
                        backgroundColor: AppColors.accentSoft,
                        side: const BorderSide(color: AppColors.outlineSoft),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.brXs,
                        ),
                      ),
                      onPressed: () async {
                        await Clipboard.setData(
                          const ClipboardData(text: supportEmail),
                        );
                        if (!context.mounted) return;
                        showAppSnack(
                          context,
                          'Support email copied.',
                          tone: AppSnackTone.success,
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 17),
                      label: const Text(
                        'Copy support email',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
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
}
