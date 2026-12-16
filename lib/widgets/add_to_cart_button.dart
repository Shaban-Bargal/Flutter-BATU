import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Add-to-cart control shared by the product grid, the favourites list and the
/// cart screen.
///
/// Two shapes: `compact` is the round button that sits in a product card, the
/// default is the full-width pill. Both animate: a quick squash on tap and an
/// icon swap from cart-plus to check once the product is in the basket.
class AddToCartButton extends StatefulWidget {
  const AddToCartButton({
    super.key,
    required this.onPressed,
    this.inCart = false,
    this.compact = false,
    this.label,
    this.iconOnly = false,
    this.icon,
  });

  final VoidCallback onPressed;
  final bool inCart;
  final bool compact;
  final String? label;
  final bool iconOnly;

  /// Overrides the add/check glyph, for uses like the checkout button.
  final IconData? icon;

  @override
  State<AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<AddToCartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
  );

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _handleTap() {
    _bounce.forward(from: 0);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final bool filled = !widget.inCart;
    final Color background = filled
        ? AppColors.accent
        : AppColors.accentSoft;
    final Color foreground = filled
        ? Colors.white
        : AppColors.accentDeep;

    final Widget icon = AnimatedSwitcher(
      duration: AppDurations.base,
      transitionBuilder: (Widget child, Animation<double> animation) =>
          ScaleTransition(scale: animation, child: child),
      child: Icon(
        widget.icon ??
            (widget.inCart ? Icons.check_rounded : Icons.add_rounded),
        key: ValueKey<Object?>(widget.icon ?? widget.inCart),
        size: widget.compact ? 20 : 18,
        color: foreground,
      ),
    );

    if (widget.compact || widget.iconOnly) {
      final double size = widget.iconOnly ? 38 : 38;
      return AnimatedBuilder(
        animation: _bounce,
        builder: (BuildContext context, Widget? child) {
          final double squash =
              1 - 0.09 * math.sin(_bounce.value * math.pi);
          return Transform.scale(
            scale: squash,
            child: Material(
              color: background,
              shape: const CircleBorder(),
              elevation: 0,
              shadowColor: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _handleTap,
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Center(child: child),
                ),
              ),
            ),
          );
        },
        child: icon,
      );
    }

    return AnimatedBuilder(
      animation: _bounce,
      builder: (BuildContext context, Widget? child) {
        final double squash = 1 - 0.04 * math.sin(_bounce.value * math.pi);
        return Transform.scale(
          scale: squash,
          child: SizedBox(
            height: 52,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: background,
                borderRadius: AppRadius.brSm,
                boxShadow: filled ? AppShadows.accentGlow : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: AppRadius.brSm,
                  onTap: _handleTap,
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          icon,
          const SizedBox(width: AppSpacing.xs),
          Text(
            widget.label ?? (widget.inCart ? 'In basket' : 'Add to basket'),
            style: TextStyle(
              color: foreground,
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
