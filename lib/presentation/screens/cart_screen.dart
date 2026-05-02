import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import 'profile_screen.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  bool _isPlacingOrder = false;
  static const Color themeColor = Color(0xFFFE9F43);

  Future<void> _placeOrder(CartData cartData) async {
    if (_isPlacingOrder) return;

    setState(() => _isPlacingOrder = true);

    try {
      // Fetch customer profile to get address
      final customerData = await ref.read(customerDetailsProvider.future);

      // Build customer address from profile
      final address = customerData['address'] ?? '';
      final city = customerData['city'] ?? '';
      final state = customerData['state'] ?? '';
      final country = customerData['country'] ?? '';
      final pincode = customerData['pincode'] ?? '';

      final fullAddress = '$address, $city, $state, $country - $pincode'
          .replaceAll(RegExp(r',\s*,'), ','); // Remove double commas

      // Build order items from cart, applying any pending quantity overrides
      final pending = ref.read(pendingQuantitiesProvider);
      final items = cartData.items.map((item) {
        final qty = pending[item.cartItemId] ?? item.quantity;
        return {
          'product_id': item.productId,
          'quantity': qty,
          'unit_price': item.unitPrice,
        };
      }).toList();

      final orderData = {
        'shipping_address': fullAddress,
        'billing_address': fullAddress,
        'notes': 'Leave at reception',
        'items': items,
      };

      final order = await ref.read(placeOrderProvider(orderData).future);

      if (mounted) {
        // Invalidate cart to refresh
        ref.invalidate(cartProvider);

        // Navigate to orders screen
        context.go('/home/orders');

        final messenger = ScaffoldMessenger.of(context);

        messenger.clearSnackBars(); // 👈 clear previous SnackBars first

        messenger.showSnackBar(
          SnackBar(
            content: Text('Order placed successfully: ${order.orderNumber}'),
            backgroundColor: themeColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);

        messenger.clearSnackBars(); // 👈 clear previous SnackBars first

        messenger.showSnackBar(
          SnackBar(
            content: Text('Failed to place order: ${e.toString()}'),
            backgroundColor: themeColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPlacingOrder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartAsync = ref.watch(cartProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cart',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 1,
        toolbarHeight: 42, // <- new
        backgroundColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(color: themeColor.withValues(alpha: 0.85)),
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: cartAsync.when(
        data: (cartData) {
          if (cartData.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 72,
                      color: themeColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your cart is empty',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Browse the catalogue and add products to view them here.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () => context.go('/home/products'),
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text('Continue Shopping'),
                      style: FilledButton.styleFrom(
                        backgroundColor: themeColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartData.items.length,
                  itemBuilder: (itemContext, index) {
                    final item = cartData.items[index];
                    return _CartItemCard(
                      key: ValueKey(item.cartItemId),
                      item: item,
                      onRemove: () async {
                        try {
                          await ref.read(
                            deleteCartItemProvider(item.cartItemId).future,
                          );
                          // Refresh cart
                          ref.invalidate(cartProvider);
                          if (mounted) {
                            final messenger = ScaffoldMessenger.of(
                              this.context,
                            );

                            messenger
                                .clearSnackBars(); // 👈 clear previous SnackBars first

                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text('Item removed from cart'),
                                backgroundColor: themeColor,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            final messenger = ScaffoldMessenger.of(
                              this.context,
                            );

                            messenger
                                .clearSnackBars(); // 👈 clear previous SnackBars first

                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Failed to remove item: ${e.toString()}',
                                ),
                                backgroundColor: themeColor,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      },
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  border: Border.all(color: themeColor.withValues(alpha: 0.4)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      /// TOTAL ITEMS
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Total Items',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            // Show optimistic total (apply pending overrides)
                            '${cartData.items.fold<int>(0, (sum, item) {
                              final pending = ref.watch(pendingQuantitiesProvider)[item.cartItemId];
                              return sum + (pending ?? item.quantity);
                            })}',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: themeColor,
                            ),
                          ),
                        ],
                      ),

                      const Spacer(), // ✅ now safe (Row has bounded width)
                      /// CHECKOUT BUTTON (give width)
                      SizedBox(
                        width: 150, // ✅ VERY IMPORTANT
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isPlacingOrder
                              ? null
                              : () => _placeOrder(cartData),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 2,
                          ),
                          child: _isPlacingOrder
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Place Order',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(strokeWidth: 3, color: themeColor),
        ),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: themeColor),
                const SizedBox(height: 16),
                Text(
                  'Failed to load cart',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  err.toString(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(cartProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartItemCard extends ConsumerStatefulWidget {
  const _CartItemCard({super.key, required this.item, required this.onRemove});

  final CartItem item;
  final VoidCallback onRemove;

  @override
  ConsumerState<_CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends ConsumerState<_CartItemCard> {
  int _quantity = 0;
  bool _updating = false;
  static const Color themeColor = Color(0xFFFE9F43);

  @override
  void initState() {
    super.initState();
    final pending = ref.read(pendingQuantitiesProvider);
    _quantity = pending[widget.item.cartItemId] ?? widget.item.quantity;
    // If there's a pending override for this item, we consider it updating
    _updating = pending.containsKey(widget.item.cartItemId);
  }

  Future<void> _updateQuantity(int delta) async {
    if (_updating) return; // prevent concurrent updates for this item

    final newQuantity = (_quantity + delta).clamp(1, 9999);
    if (newQuantity == _quantity) return;

    // Optimistically update local UI and pending map
    setState(() => _quantity = newQuantity);
    ref.read(pendingQuantitiesProvider.notifier).update((state) {
      final copy = Map<int, int>.from(state);
      copy[widget.item.cartItemId] = newQuantity;
      return copy;
    });

    _updating = true;

    try {
      await ref.read(
        updateCartItemProvider({
          'cart_item_id': widget.item.cartItemId,
          'delta': delta,
        }).future,
      );

      // refresh cart data from server (final state)
      ref.invalidate(cartProvider);
    } catch (e) {
      // revert local changes on error
      setState(() => _quantity = widget.item.quantity);
      ref.read(pendingQuantitiesProvider.notifier).update((state) {
        final copy = Map<int, int>.from(state);
        copy.remove(widget.item.cartItemId);
        return copy;
      });

      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);

        messenger.clearSnackBars(); // 👈 clear previous SnackBars first

        messenger.showSnackBar(
          SnackBar(
            content: Text('Failed to update quantity: $e'),
            backgroundColor: themeColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      _updating = false;
      // ensure pending map doesn't hold stale value
      ref.read(pendingQuantitiesProvider.notifier).update((state) {
        final copy = Map<int, int>.from(state);
        copy.remove(widget.item.cartItemId);
        return copy;
      });
    }
  }

  @override
  void didUpdateWidget(covariant _CartItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If server-updated quantity changed and there's no pending override, sync local quantity
    final pending = ref.read(pendingQuantitiesProvider);
    if (oldWidget.item.quantity != widget.item.quantity &&
        !pending.containsKey(widget.item.cartItemId)) {
      setState(() => _quantity = widget.item.quantity);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: themeColor.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          /// IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: widget.item.imageUrl.isNotEmpty
                ? Image.network(
                    widget.item.imageUrl,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildFallbackIcon(size: 70),
                  )
                : _buildFallbackIcon(size: 70),
          ),

          const SizedBox(width: 12),

          /// RIGHT SIDE
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Product Name (row 1)
                Text(
                  widget.item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 10),

                /// Quantity + Delete Row (row 2)
                Row(
                  children: [
                    _qtyButton(
                      icon: Icons.remove,
                      onTap: _updating ? null : () => _updateQuantity(-1),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _quantity.toString(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          if (_updating) ...[
                            const SizedBox(width: 6),
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ],
                        ],
                      ),
                    ),

                    _qtyButton(
                      icon: Icons.add,
                      onTap: _updating ? null : () => _updateQuantity(1),
                    ),

                    const Spacer(),

                    SizedBox(
                      width: 80,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: widget.onRemove,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade500,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                      ),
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

  Widget _buildFallbackIcon({double size = 70}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.inventory_2_outlined,
        size: 32,
        color: Colors.grey,
      ),
    );
  }

  Widget _qtyButton({required IconData icon, VoidCallback? onTap}) {
    final disabled = onTap == null;
    return InkWell(
      onTap: disabled ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 25,
        height: 25,
        decoration: BoxDecoration(
          border: Border.all(
            color: disabled ? Colors.grey.shade300 : themeColor,
          ),
          borderRadius: BorderRadius.circular(8),
          color: disabled ? Colors.grey.shade100 : Colors.transparent,
        ),
        child: Icon(icon, size: 18, color: disabled ? Colors.grey : themeColor),
      ),
    );
  }
}
