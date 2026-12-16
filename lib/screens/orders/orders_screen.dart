import 'package:flutter/material.dart';

import '../../data/api_service.dart';
import '../../data/order_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/product_image.dart';
import '../../widgets/state_views.dart';

/// The shopper's orders, straight from `GET /api/order/user`.
///
/// The endpoint is guarded by the `token` cookie the store sets at sign-in, so
/// the screen has three honest states besides the list: not signed in, no
/// orders yet, and the request failed. Nothing here is mocked.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late Future<List<OrderModel>> _orders;

  @override
  void initState() {
    super.initState();
    _orders = ApiService().getOrders();
  }

  void _reload() {
    setState(() {
      _orders = ApiService().getOrders();
    });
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
          'Your orders',
          style: context.type.headlineMedium?.copyWith(letterSpacing: -0.4),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<OrderModel>>(
          future: _orders,
          builder: (
            BuildContext context,
            AsyncSnapshot<List<OrderModel>> snapshot,
          ) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const AppSkeletonGrid(itemCount: 3, aspectRatio: 2.4);
            }

            if (snapshot.hasError) {
              final Object error = snapshot.error!;
              if (error is NotSignedInException) return _signedOut(context);
              return AppStateView(
                icon: Icons.wifi_off_rounded,
                title: 'We could not load your orders',
                message: friendlyError(error.toString()),
                tone: AppStateTone.danger,
                actionLabel: 'Try again',
                onAction: _reload,
              );
            }

            final List<OrderModel> orders = snapshot.data ?? <OrderModel>[];
            if (orders.isEmpty) {
              return AppStateView(
                icon: Icons.receipt_long_rounded,
                title: 'No orders yet',
                message:
                    'Orders you place with this account will appear here, '
                    'newest first.',
                tone: AppStateTone.neutral,
                actionLabel: 'Browse the shop',
                onAction: () =>
                    Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              physics: const BouncingScrollPhysics(),
              itemCount: orders.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (BuildContext context, int index) =>
                  _OrderCard(order: orders[index]),
            );
          },
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 3,
        onTap: (int index) {
          if (index == 0) {
            Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
          }
          if (index == 1) Navigator.pushNamed(context, '/favorite');
          if (index == 2) Navigator.pushNamed(context, '/cart');
          if (index == 3) return;
          if (index == 4) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }

  Widget _signedOut(BuildContext context) {
    return AppStateView(
      icon: Icons.lock_outline_rounded,
      title: 'Sign in to see your orders',
      message:
          'Orders are tied to the account you signed in with. Sign in and this '
          'page loads them from the store.',
      tone: AppStateTone.accent,
      actionLabel: 'Sign in',
      onAction: () => Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (Route<dynamic> route) => false,
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final String placed = order.createdAt == null
        ? 'Date unavailable'
        : '${order.createdAt!.day}/${order.createdAt!.month}/${order.createdAt!.year}';

    return Container(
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
              Expanded(
                child: Text(
                  'Order #${(order.id ?? '').length > 6 ? order.id!.substring(order.id!.length - 6).toUpperCase() : (order.id ?? '')}',
                  style: context.type.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: AppRadius.brPill,
                ),
                child: Text(
                  order.status,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$placed · ${order.paymentType}${order.isPaid ? ' · paid' : ''}',
            style: context.type.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11.5,
            ),
          ),
          if (order.items.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: order.items.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (BuildContext context, int index) {
                  final OrderItem item = order.items[index];
                  return Row(
                    children: <Widget>[
                      SizedBox(
                        width: 52,
                        height: 52,
                        child: ProductImage(
                          source: item.image ?? '',
                          borderRadius: AppRadius.brXs,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          SizedBox(
                            width: 110,
                            child: Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.bodySmall?.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            'x${item.quantity}',
                            style: context.type.bodySmall?.copyWith(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Text(
                '${order.items.length} ${order.items.length == 1 ? 'item' : 'items'}',
                style: context.type.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
              const Spacer(),
              Text(
                money(order.amount),
                style: context.type.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
