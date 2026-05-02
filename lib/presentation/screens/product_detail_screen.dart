import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/products_provider.dart';
import '../providers/cart_provider.dart';
import '../../domain/models/product.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  bool _showSticky = false;
  int _selectedQuantity = 1;
  static const Color themeColor = Color(0xFFFE9F43);

  // NEW: local mock cart for demo (productId -> quantity)
  final Map<int, int> _localCart = {};

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  // Show sticky if user scrolled far OR current product is in cart.
  // NOTE: sticky should NOT appear because of scrolling any more.
  // It will only show when the item is in cart or when _addToCart() sets it.
  void _handleScroll() {
    // keep the listener (if you want to use scroll for other things later),
    // but do NOT let scroll change _showSticky.
    final inCart = _localCart.containsKey(widget.productId);
    if (inCart != _showSticky) {
      // only toggle sticky when cart membership changes
      setState(() => _showSticky = inCart);
    }
  }

  // Add product to cart using API
  Future<void> _addToCart(Product p) async {
    if (p.quantity <= 0) {
      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);

        messenger.clearSnackBars(); // 👈 clear previous SnackBars first

        messenger.showSnackBar(
          SnackBar(
            content: Text('Notify request placed for ${p.productName}'),
            backgroundColor: themeColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    final quantity = _selectedQuantity.clamp(1, p.quantity);

    try {
      await ref.read(
        addToCartProvider({
          'product_id': p.productId,
          'quantity': quantity,
        }).future,
      );

      // Update local cart state
      _localCart[p.productId] = quantity;
      setState(() {
        _showSticky = true;
      });

      // Invalidate cart provider to refresh cart data
      ref.invalidate(cartProvider);

      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);

        messenger.clearSnackBars(); // 👈 clear previous SnackBars first

        messenger.showSnackBar(
          SnackBar(
            content: Text('Added $quantity × ${p.productName} to cart'),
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
            content: Text('Failed to add to cart: ${e.toString()}'),
            backgroundColor: themeColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Navigate to cart
  void _goToCart() {
    context.go('/home/cart');
  }

  @override
  void dispose() {
    try {
      _scrollController.removeListener(_handleScroll);
    } catch (_) {}
    _scrollController.dispose();
    super.dispose();
  }

  // helper: safe textStyle builder (avoids null copyWith crashes)

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsListProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'Product Details',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 42, // <- new
        systemOverlayStyle: SystemUiOverlayStyle.light,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(color: themeColor.withValues(alpha: 0.85)),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      //      backgroundColor: Colors.white,
      body: Stack(
        children: [
          productsAsync.when(
            data: (products) {
              Product? product;
              try {
                product = products.firstWhere(
                  (p) => p.productId == widget.productId,
                );
              } catch (_) {
                product = null;
              }

              if (product == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Product not found (id: ${widget.productId})',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              // ensure _selectedQuantity is within bounds for this product (post-frame to avoid setState-in-build)
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                final int newQty;
                if (product!.quantity > 0) {
                  newQty = (_selectedQuantity < 1)
                      ? 1
                      : (_selectedQuantity > product.quantity
                            ? product.quantity
                            : _selectedQuantity);
                } else {
                  // out of stock -> show 0 to indicate none selectable
                  newQty = 0;
                }
                // if item already in mock cart, ensure sticky is shown
                final inCart = _localCart.containsKey(product.productId);
                if (newQty != _selectedQuantity || inCart != _showSticky) {
                  setState(() {
                    _selectedQuantity = newQty;
                    if (inCart) _showSticky = true;
                  });
                }
              });

              final gallery = product.galleryImages;
              final mainImage = product.imageUrl.isNotEmpty
                  ? product.imageUrl
                  : (gallery.isNotEmpty ? gallery.first : product.image);

              // Wrap the scrollable content and the sticky bottom bar in a Stack so
              // the bottom bar can have access to `product`.
              return SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildImageCard(
                            context,
                            mainImage,
                            product.productId,
                          ),
                          const SizedBox(height: 18),
                          _buildInfoCard(context, product),
                          const SizedBox(height: 120),
                        ],
                      ),
                    ),

                    // Sticky bottom action bar (now has access to `product`)
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      bottom: _showSticky ? 0 : -110,
                      left: 0,
                      right: 0,
                      child: _buildBottomBar(context, product),
                    ),
                  ],
                ),
              );
            },

            loading: () => const Center(
              child: CircularProgressIndicator(
                color: themeColor,
                strokeWidth: 3,
              ),
            ),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Error loading product: $e',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // NEW: bottom bar receives current product so it can show quantity controls & work with stock
  Widget _buildBottomBar(BuildContext context, Product product) {
    final inCart = _localCart.containsKey(product.productId);

    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.surface,
                themeColor.withValues(alpha: 0.08),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: themeColor.withValues(alpha: 0.12),

                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.shopping_cart_checkout_outlined,
                  color: themeColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${product.price.toStringAsFixed(2)} • ${product.quantity} available',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.tonalIcon(
                onPressed: inCart ? _goToCart : () => _addToCart(product),
                icon: Icon(
                  inCart
                      ? Icons.shopping_cart
                      : Icons.add_shopping_cart_rounded,
                ),
                label: Text(
                  inCart
                      ? 'View Cart'
                      : (product.quantity > 0 ? 'Add to Cart' : 'Notify Me'),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  backgroundColor: themeColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageCard(BuildContext context, String imageUrl, int heroId) {
    final radius = BorderRadius.circular(22);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, themeColor.withValues(alpha: 0.08)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Center(
          child: Hero(
            tag: 'product-image-$heroId',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: imageUrl.isEmpty
                  ? Container(
                      height: 280,
                      color: Colors.grey.shade200,
                      alignment: Alignment.center,
                      child: const Icon(Icons.image_not_supported, size: 56),
                    )
                  : Image.network(
                      imageUrl,
                      fit: BoxFit.cover,

                      height: 220,
                      width: 220,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return SizedBox(
                          height: 200,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: themeColor,
                              value: progress.expectedTotalBytes != null
                                  ? progress.cumulativeBytesLoaded /
                                        progress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => Container(
                        height: 280,
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Icon(Icons.broken_image, size: 48),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  // Widget _buildInfoCard(BuildContext context, Product p) {
  //   final textTheme = Theme.of(context).textTheme;
  //   final cs = Theme.of(context).colorScheme;
  //   const forcedBlack = Colors.black;

  //   final titleStyle = _safe(
  //     textTheme.titleLarge,
  //     weight: FontWeight.bold,
  //     color: forcedBlack,
  //   );
  //   final priceStyle = _safe(
  //     textTheme.titleLarge,
  //     weight: FontWeight.w700,
  //     color: forcedBlack,
  //   );
  //   final bodyStyle = _safe(textTheme.bodyMedium, color: forcedBlack);
  //   final labelStyle = _safe(
  //     textTheme.bodySmall,
  //     weight: FontWeight.w600,
  //     color: forcedBlack,
  //   );

  //   final rawShort = ((p.shortDescription).isNotEmpty)
  //       ? p.shortDescription
  //       : (((p.description).isNotEmpty) ? _snippet(p.description, 220) : '');
  //   final hasAnyDescription =
  //       ((p.shortDescription).isNotEmpty) || ((p.description).isNotEmpty);

  //   return Column(
  //     children: [
  //       // Title card
  //       _grayCard(
  //         child: SizedBox(
  //           width: double.infinity,
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               // Title (Amazon / Flipkart style) + Price + Stock Info
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   // Product title — slightly bolder, tight line spacing
  //                   Text(
  //                     p.productName,
  //                     style: titleStyle.copyWith(
  //                       fontSize: 22,
  //                       fontWeight: FontWeight.w700,
  //                       height: 1.2,
  //                       color: Colors.black87,
  //                     ),
  //                     maxLines: 2,
  //                     overflow: TextOverflow.ellipsis,
  //                   ),
  //                   const SizedBox(height: 10),

  //                   // Price row — dominant color and clear price visibility
  //                   Row(
  //                     crossAxisAlignment: CrossAxisAlignment.center,
  //                     children: [
  //                         Text(
  //                           '₹${p.price.toStringAsFixed(2)}',
  //                         style: priceStyle.copyWith(
  //                           fontSize: 24,
  //                           fontWeight: FontWeight.w800,
  //                           color: Colors.green.shade700,
  //                           letterSpacing: -0.3,
  //                         ),
  //                       ),
  //                       const SizedBox(width: 8),
  //                       Text(
  //                         'Inclusive of all taxes',
  //                         style: textTheme.bodySmall?.copyWith(
  //                           color: Colors.grey[700],
  //                           fontSize: 12.5,
  //                         ),
  //                       ),
  //                       const Spacer(),
  //                     ],
  //                   ),

  //                   const SizedBox(height: 8),

  //                   // Stock chip + micro info (delivery / availability)
  //                   Row(
  //                     children: [
  //                       Chip(
  //                         label: Text(
  //                           p.quantity > 0 ? 'In stock' : 'Out of stock',
  //                           style: textTheme.bodySmall?.copyWith(
  //                             color: p.quantity > 0
  //                                 ? themeColor
  //                                 : Colors.red.shade800,
  //                             fontWeight: FontWeight.w600,
  //                           ),
  //                         ),
  //                         backgroundColor: p.quantity > 0
  //                             ? themeColor.withValues(alpha: 0.15)
  //                             : Colors.red.shade50,
  //                         visualDensity: VisualDensity.compact,
  //                         materialTapTargetSize:
  //                             MaterialTapTargetSize.shrinkWrap,
  //                       ),
  //                     ],
  //                   ),

  //                   const SizedBox(height: 12),

  //                   // Category & subcategory chips (compact)
  //                   Wrap(
  //                     spacing: 6,
  //                     runSpacing: 4,
  //                     children: [
  //                       if (p.categoryName.isNotEmpty)
  //                         Chip(
  //                           label: Text(
  //                             p.categoryName,
  //                             style: textTheme.bodySmall?.copyWith(
  //                               color: Colors.black87,
  //                               fontWeight: FontWeight.w500,
  //                             ),
  //                           ),
  //                           backgroundColor: Colors.grey.shade100,
  //                           visualDensity: VisualDensity.compact,
  //                           materialTapTargetSize:
  //                               MaterialTapTargetSize.shrinkWrap,
  //                         ),
  //                       if (p.subcategoryName.isNotEmpty)
  //                         Chip(
  //                           label: Text(
  //                             p.subcategoryName,
  //                             style: textTheme.bodySmall?.copyWith(
  //                               color: Colors.black87,
  //                               fontWeight: FontWeight.w500,
  //                             ),
  //                           ),
  //                           backgroundColor: Colors.grey.shade100,
  //                           visualDensity: VisualDensity.compact,
  //                           materialTapTargetSize:
  //                               MaterialTapTargetSize.shrinkWrap,
  //                         ),
  //                     ],
  //                   ),

  //                   const SizedBox(height: 12),
  //                   // Locations / stock information (if provided by API)
  //                   if (p.locations != null && p.locations!.isNotEmpty)
  //                     Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         const SizedBox(height: 8),
  //                         Text(
  //                           'Locations',
  //                           style: _safe(textTheme.titleMedium,
  //                               weight: FontWeight.w600, color: forcedBlack),
  //                         ),
  //                         const SizedBox(height: 8),
  //                         ...p.locations!.map((loc) => Card(
  //                               margin: const EdgeInsets.symmetric(vertical: 6),
  //                               child: Padding(
  //                                 padding: const EdgeInsets.all(12.0),
  //                                 child: Column(
  //                                   crossAxisAlignment:
  //                                       CrossAxisAlignment.start,
  //                                   children: [
  //                                     Text(
  //                                       'Warehouse: ${loc.warehouseName} (ID: ${loc.warehouseId})',
  //                                       style: textTheme.bodyMedium,
  //                                     ),
  //                                     const SizedBox(height: 4),
  //                                     Text(
  //                                       'Rack: ${loc.rackName} • Shelf: ${loc.shelfName}',
  //                                       style: textTheme.bodySmall,
  //                                     ),
  //                                     const SizedBox(height: 6),
  //                                     Text(
  //                                       'Quantity: ${loc.quantity}',
  //                                       style: textTheme.bodySmall?.copyWith(
  //                                         fontWeight: FontWeight.w600,
  //                                       ),
  //                                     ),
  //                                   ],
  //                                 ),
  //                               ),
  //                             ))
  //                       ],
  //                     ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),

  //       // bottom CTAs card
  //       const SizedBox(height: 14),
  //       // bottom CTAs card — ALWAYS visible on the page (quantity + Add to Cart)
  //       // ---------- REPLACE the bottom CTAs card with this ALWAYS-visible main CTA ----------
  //       _buildActionRow(context, p),

  //       const SizedBox(height: 12),

  //       // Description card
  //       _grayCard(
  //         child: SizedBox(
  //           width: double.infinity,
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 'Description',
  //                 style: _safe(
  //                   textTheme.titleMedium,
  //                   weight: FontWeight.w600,
  //                   color: forcedBlack,
  //                 ),
  //               ),
  //               const SizedBox(height: 6),
  //               AnimatedSize(
  //                 duration: const Duration(milliseconds: 250),
  //                 child: ConstrainedBox(
  //                   constraints: _expanded
  //                       ? const BoxConstraints()
  //                       : const BoxConstraints(maxHeight: 120),
  //                   child: Text(
  //                     _expanded
  //                         ? ((p.description)).isNotEmpty
  //                               ? (p.description)
  //                               : rawShort
  //                         : rawShort,
  //                     style: bodyStyle,
  //                   ),
  //                 ),
  //               ),
  //               const SizedBox(height: 8),
  //               if (hasAnyDescription)
  //                 Row(
  //                   children: [
  //                     SizedBox(
  //                       width: 120,
  //                       height: 40,
  //                       child: ElevatedButton(
  //                         onPressed: () =>
  //                             setState(() => _expanded = !_expanded),
  //                         style: ElevatedButton.styleFrom(
  //                           backgroundColor: themeColor,

  //                           foregroundColor: Colors.white,
  //                           padding: const EdgeInsets.symmetric(horizontal: 8),
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(8),
  //                           ),
  //                         ),
  //                         child: Row(
  //                           mainAxisAlignment: MainAxisAlignment.center,
  //                           children: [
  //                             Icon(
  //                               _expanded
  //                                   ? Icons.expand_less
  //                                   : Icons.expand_more,
  //                               size: 18,
  //                             ),
  //                             const SizedBox(width: 6),
  //                             Text(_expanded ? 'View less' : 'View more'),
  //                           ],
  //                         ),
  //                       ),
  //                     ),
  //                     const SizedBox(width: 10),
  //                     SizedBox(
  //                       height: 40,
  //                       child: OutlinedButton(
  //                         onPressed: () =>
  //                             setState(() => _specExpanded = !_specExpanded),
  //                         style: OutlinedButton.styleFrom(
  //                           padding: const EdgeInsets.symmetric(
  //                             horizontal: 12,
  //                             vertical: 8,
  //                           ),
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(8),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           _specExpanded
  //                               ? 'Hide specifications'
  //                               : 'Show specifications',
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //             ],
  //           ),
  //         ),
  //       ),

  //       const SizedBox(height: 10),

  //       // specifications
  //       AnimatedSwitcher(
  //         duration: const Duration(milliseconds: 250),
  //         child: _specExpanded
  //             ? _grayCard(
  //                 key: const ValueKey('specs'),
  //                 child: SizedBox(
  //                   width: double.infinity,
  //                   child: _buildSpecifications(
  //                     context,
  //                     p,
  //                     labelStyle,
  //                     bodyStyle,
  //                   ),
  //                 ),
  //               )
  //             : const SizedBox.shrink(),
  //       ),

  //       //const SizedBox(height: 14),
  //     ],
  //   );
  // }

  Widget _buildInfoCard(BuildContext context, Product p) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        // PRODUCT NAME
        _grayCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Name
              Text(
                p.productName,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: Colors.black87,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              // PRICE ROW
              if (p.price > 0) ...[
                const SizedBox(height: 10),
                Text(
                  'Price: ₹${p.price.toStringAsFixed(2)}',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.green.shade700,
                  ),
                ),
              ],

              // QUANTITY ROW
              if (p.quantity > 0) ...[
                const SizedBox(height: 6),
                Text(
                  'Available Stock: ${p.quantity}',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: themeColor,
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 🔥 LOCATIONS SECTION (MAIN FEATURE)
        if (p.locations != null && p.locations!.isNotEmpty)
          _grayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available Locations',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: themeColor,
                  ),
                ),
                const SizedBox(height: 12),

                ...p.locations!.map(
                  (loc) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: themeColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: themeColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warehouse, color: themeColor),
                        const SizedBox(width: 10),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Warehouse: ${loc.warehouseName}',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Rack: ${loc.rackName}',
                                style: textTheme.bodySmall,
                              ),
                              Text(
                                'Box: ${loc.shelfName}',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: loc.quantity > 0
                                ? Colors.green.withValues(alpha: 0.15)
                                : Colors.red.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Qty: ${loc.quantity}',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: loc.quantity > 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 14),

        // ACTION ROW (Quantity + Add/Notify)
        //_buildActionRow(context, p),
      ],
    );
  }

  // --- Modern Product Action Row (always visible) ---

  Widget _grayCard({required Widget child, Key? key}) {
    // IMPORTANT: wrap card content into a finite-width SizedBox so Rows inside have a bounded width
    return Card(
      key: key,
      margin: EdgeInsets.zero,
      color: Colors.grey.shade50,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
