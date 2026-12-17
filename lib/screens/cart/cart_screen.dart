import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubit/cart_cubit.dart';
import '../../data/api_service.dart';
import '../../data/api_session.dart';
import '../../data/order_model.dart';
import '../../data/product_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/add_to_cart_button.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/delivery_details_sheet.dart';
import '../../widgets/product_image.dart';
import '../../widgets/state_views.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _placing = false;

  Future<void> _checkout() async {
    final CartCubit cubit = context.read<CartCubit>();
    if (cubit.cartItems.isEmpty || _placing) return;

    if (!ApiSession.instance.isSignedIn) {
      showAppSnack(
        context,
        'Sign in to place your order.',
        tone: AppSnackTone.info,
      );
      Navigator.pushNamed(context, '/login');
      return;
    }

    setState(() => _placing = true);
    final ApiService api = ApiService();

    try {
      final Map<String, dynamic>? saved = await api.savedAddress();
      if (!mounted) return;

      final Map<String, dynamic>? details = await showDeliveryDetailsSheet(
        context,
        initial: saved,
      );
      if (details == null) {
        if (mounted) setState(() => _placing = false);
        return;
      }

      final Object? savedId = saved?['_id'];
      final String addressId = savedId != null && _unchanged(saved!, details)
          ? savedId.toString()
          : await api.addAddress(details);

      final OrderModel order = await api.placeOrder(
        items: cubit.cartItems,
        addressId: addressId,
      );
      if (!mounted) return;

      cubit.clear();
      showAppSnack(
        context,
        'Order placed · ${money(order.amount)}',
        tone: AppSnackTone.success,
      );
      Navigator.pushReplacementNamed(context, '/orders');
    } on NotSignedInException {
      if (!mounted) return;
      showAppSnack(
        context,
        'Your session ended. Sign in again to order.',
        tone: AppSnackTone.error,
      );
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } catch (error) {
      if (!mounted) return;
      showAppSnack(
        context,
        friendlyError(error.toString()),
        tone: AppSnackTone.error,
      );
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  bool _unchanged(Map<String, dynamic> saved, Map<String, dynamic> details) {
    for (final String key in details.keys) {
      final String before = (saved[key] ?? '').toString().trim();
      final String after = (details[key] ?? '').toString().trim();
      if (before != after) return false;
    }
    return true;
  }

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
          'Your basket',
          style: context.type.headlineMedium?.copyWith(letterSpacing: -0.4),
        ),
        actions: <Widget>[
          BlocBuilder<CartCubit, CartState>(
            builder: (BuildContext context, CartState state) {
              final int count = context.read<CartCubit>().cartItems.length;
              if (count == 0) return const SizedBox(width: AppSpacing.lg);
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.lg),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: AppRadius.brPill,
                    ),
                    child: Text(
                      '$count ${count == 1 ? 'item' : 'items'}',
                      style: const TextStyle(
                        color: AppColors.accentDeep,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (BuildContext context, CartState state) {
          final CartCubit cubit = context.read<CartCubit>();
          final List<ProductModel> cartItems = cubit.cartItems;

          if (cartItems.isEmpty) {
            return AppStateView(
              icon: Icons.shopping_basket_outlined,
              title: 'Your basket is empty',
              message: 'Add a few fresh things and they will show up here.',
              actionLabel: 'Browse products',
              onAction: () => Navigator.pushReplacementNamed(context, '/'),
            );
          }

          return ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            itemCount: cartItems.length + 1,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              if (index == cartItems.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: CartSummary(
                    totalPrice: cubit.totalPrice,
                    itemCount: cartItems.length,
                    placing: _placing,
                    onCheckout: _checkout,
                  ),
                );
              }
              final ProductModel item = cartItems[index];
              return CartItemWidget(
                product: item,
                onAdd: () => cubit.addToCart(item),
                onRemove: () => cubit.decreaseQuantity(item),
                onDelete: () => cubit.removeFromCart(item),
              );
            },
          );
        },
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 2,
        onTap: (int index) {
          if (index == 0) Navigator.pushReplacementNamed(context, '/');
          if (index == 1) Navigator.pushNamed(context, '/favorite');
          if (index == 2) return;
          if (index == 3) Navigator.pushNamed(context, '/orders');
          if (index == 4) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }
}

class CartItemWidget extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onDelete;

  const CartItemWidget({
    super.key,
    required this.product,
    required this.onAdd,
    required this.onRemove,
    required this.onDelete,
  });

  double get _unitPrice {
    final dynamic raw = product.displayPrice;
    if (raw == null) return 0.0;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString().trim()) ?? 0.0;
  }

  int get _qty => product.quantity ?? 1;

  @override
  Widget build(BuildContext context) {
    final double lineTotal = _unitPrice * _qty;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.outlineSoft),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 82,
            height: 82,
            child: ProductImage(source: product.image ?? ''),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        product.title ?? 'No Name',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: AppRadius.brXs,
                      onTap: onDelete,
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${money(_unitPrice)} each',
                  style: context.type.bodySmall?.copyWith(fontSize: 11.5),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      money(lineTotal),
                      style: context.type.titleLarge?.copyWith(
                        fontSize: 15,
                        color: AppColors.accentDeep,
                      ),
                    ),
                    _QuantityStepper(
                      quantity: _qty,
                      onAdd: onAdd,
                      onRemove: onRemove,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: AppColors.outlineSoft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepButton(
            icon: Icons.remove_rounded,
            onTap: onRemove,
            filled: false,
          ),
          AnimatedSwitcher(
            duration: AppDurations.fast,
            transitionBuilder: (Widget child, Animation<double> animation) =>
                FadeTransition(opacity: animation, child: child),
            child: Padding(
              key: ValueKey<int>(quantity),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(
                '$quantity',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          _StepButton(icon: Icons.add_rounded, onTap: onAdd, filled: true),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.onTap,
    required this.filled,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.accent : AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 26,
          height: 26,
          child: Icon(
            icon,
            size: 15,
            color: filled ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class CartSummary extends StatelessWidget {
  final double totalPrice;
  final int itemCount;
  final bool placing;
  final VoidCallback onCheckout;

  const CartSummary({
    super.key,
    required this.totalPrice,
    required this.onCheckout,
    this.itemCount = 0,
    this.placing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brXl,
        border: Border.all(color: AppColors.outlineSoft),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Delivery ($itemCount ${itemCount == 1 ? 'item' : 'items'})',
                style: context.type.bodyMedium,
              ),
              const Text(
                'Free',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text('Total', style: context.type.titleLarge),
              Text(
                money(totalPrice),
                style: context.type.displaySmall?.copyWith(
                  fontSize: 24,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AddToCartButton(
            label: placing ? 'Placing your order...' : 'Checkout',
            icon: placing ? Icons.hourglass_top_rounded : Icons.arrow_forward_rounded,
            onPressed: placing ? () {} : onCheckout,
          ),
        ],
      ),
    );
  }
}
