import 'package:flutter/material.dart';
import '../../domain/models/product.dart';

const Color themeColor = Color(0xFFFE9F43);

class HomeProductCard extends StatefulWidget {
  const HomeProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  final Product product;
  final VoidCallback onTap;
  final void Function(int quantity) onAddToCart;

  @override
  State<HomeProductCard> createState() => _HomeProductCardState();
}

class _HomeProductCardState extends State<HomeProductCard> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = widget.product.imageUrl;

    // Permission check
    final bool canTapCard =
        widget.product.locations != null &&
        widget.product.locations!.isNotEmpty;

    return InkWell(
      onTap: canTapCard ? widget.onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.only(
          top: 10,
          left: 10,
          right: 15,
          bottom: 10,
        ),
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
            Opacity(
              opacity: canTapCard ? 1.0 : 0.5,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        cacheWidth: 140,
                        cacheHeight: 140,
                        errorBuilder: (_, __, ___) =>
                            _buildFallbackIcon(size: 70),
                      )
                    : _buildFallbackIcon(size: 70),
              ),
            ),

            const SizedBox(width: 12),

            /// RIGHT SIDE
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,

                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Product Name
                  Text(
                    widget.product.productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),

                  // ✅ Price + Quantity Row (only if any exist)
                  if ((widget.product.price) > 0 ||
                      (widget.product.quantity) > 0) ...[
                    const SizedBox(height: 6),
                    Row(
                      //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if ((widget.product.quantity) > 0)
                          Text(
                            'Stock: ${widget.product.quantity}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: themeColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if ((widget.product.price) > 0 &&
                            (widget.product.quantity) > 0)
                          SizedBox(width: 12),

                        if ((widget.product.price) > 0)
                          Text(
                            'Price: ₹${widget.product.price.toStringAsFixed(2)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.green.shade600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 10),

                  /// Quantity + Add Button Row (tap protected)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {}, // absorbs tap so card onTap won't fire
                    child: Row(
                      children: [
                        _qtyButton(
                          icon: Icons.remove,
                          onTap: () {
                            if (quantity > 1) {
                              setState(() => quantity--);
                            }
                          },
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            quantity.toString(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        _qtyButton(
                          icon: Icons.add,
                          onTap: () {
                            setState(() => quantity++);
                          },
                        ),

                        const Spacer(),

                        SizedBox(
                          width: 90,
                          height: 36,
                          child: ElevatedButton(
                            onPressed: () => widget.onAddToCart(quantity),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: themeColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "Add",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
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
          ],
        ),
      ),
    );
  }

  /// Fallback icon if image fails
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

  /// Quantity button
  Widget _qtyButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 25,
        height: 25,
        decoration: BoxDecoration(
          border: Border.all(color: themeColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: themeColor),
      ),
    );
  }
}
