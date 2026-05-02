// lib/presentation/screens/products_screen.dart
import 'dart:ui';

import 'package:b2b/presentation/providers/cart_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/product.dart';
import '../providers/products_provider.dart'; // productsListProvider -> all products
import '../providers/products_by_category_provider.dart'; // productsByCategoryProvider(...)
import '../providers/products_by_subcategory_provider.dart';
import '../widgets/product_tile.dart'; // optional: we also provide inline card to match Home UI

const Color themeColor = Color(0xFFFE9F43);

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key, this.categoryId, this.subcategoryId});

  final int? categoryId;
  final int? subcategoryId;

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  late final TextEditingController _controller;
  late final TextEditingController _listSearchController;

  late final FocusNode _focusNode;

  /// Ensure autofocus only once per navigation into search mode
  bool _didAutoFocus = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _listSearchController = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _listSearchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _ensureFocusOnce(bool isSearchMode) {
    if (!isSearchMode) {
      _didAutoFocus = false;
      return;
    }
    if (_didAutoFocus) return;
    _didAutoFocus = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
      if (_listSearchController.text.isNotEmpty) {
        _listSearchController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final uri = GoRouterState.of(context).uri;

    // mode detection
    final isSearchMode = uri.pathSegments.contains('search');
    final isListMode =
        uri.pathSegments.contains('list') ||
        uri.queryParameters.containsKey('category_id') ||
        uri.queryParameters.containsKey('subcategory_id');

    // parse query params
    final parsedCategoryId = uri.queryParameters['category_id'] != null
        ? int.tryParse(uri.queryParameters['category_id']!)
        : null;

    final parsedSubcategoryId = uri.queryParameters['subcategory_id'] != null
        ? int.tryParse(uri.queryParameters['subcategory_id']!)
        : null;

    _ensureFocusOnce(isSearchMode);

    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        automaticallyImplyLeading: true,
        elevation: 0,
        toolbarHeight: 56,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(color: themeColor.withValues(alpha: 0.85)),
          ),
        ),
        title: isSearchMode
            ? _buildSearchField()
            : const Text('Products', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          padding: EdgeInsets.zero,
          onPressed: () {
            try {
              if (GoRouter.of(context).canPop()) {
                context.pop();
                return;
              }
            } catch (_) {}
            context.go('/home/account');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
            onPressed: () => context.go('/home/cart'),
          ),
        ],
      ),
      body: SafeArea(
        top: true,
        child: Container(
          color: const Color(0xFFFFFFFF), // white background
          // subtle background matching other screens
          // decoration: BoxDecoration(
          //   gradient: LinearGradient(
          //     colors: [themeColor.withValues(alpha: 0.06), Colors.white],
          //     begin: Alignment.topCenter,
          //     end: Alignment.bottomCenter,
          //   ),
          // ),
          padding: EdgeInsets.fromLTRB(
            12,
            MediaQuery.of(context).padding.top - 20,
            12,
            12,
          ),
          child: Builder(
            builder: (context) {
              // ------------------ SEARCH MODE ------------------
              if (isSearchMode) {
                final query = _controller.text.trim();

                // initially show no products until user types
                if (query.isEmpty) {
                  return Center(
                    child: Text(
                      'Start typing to search products',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  );
                }

                // fetch all products and filter client-side (per your note)
                final allAsync = ref.watch(productsListProvider);

                return allAsync.when(
                  data: (products) {
                    final q = query.toLowerCase();
                    final filtered = products
                        .where((p) {
                          final name = (p.productName).toLowerCase();
                          final code = (p.productCode).toLowerCase();
                          final slug = (p.slug).toLowerCase();
                          final sku = (p.sku).toLowerCase();
                          final cat = (p.categoryName).toLowerCase();
                          return name.contains(q) ||
                              code.contains(q) ||
                              slug.contains(q) ||
                              sku.contains(q) ||
                              cat.contains(q);
                        })
                        .toList(growable: false);

                    return _buildProductsGrid(filtered);
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: themeColor,
                      strokeWidth: 3,
                    ),
                  ),
                  error: (err, _) => _buildError(
                    context,
                    () => ref.invalidate(productsListProvider),
                    err.toString(),
                  ),
                );
              }

              // ------------------ CATEGORY / SUBCATEGORY MODE ------------------
              if (isListMode) {
                if (parsedCategoryId != null && parsedSubcategoryId != null) {
                  final provider = productsByCategoryAndSubcategoryProvider(
                    CategorySubcategoryKey(
                      categoryId: parsedCategoryId,
                      subcategoryId: parsedSubcategoryId,
                    ),
                  );

                  final async = ref.watch(provider);
                  return async.when(
                    data: (items) {
                      if (items.isEmpty) {
                        return Center(
                          child: Text(
                            'No products found in this subcategory',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: Colors.black54),
                          ),
                        );
                      }
                      final q = _listSearchController.text.trim().toLowerCase();

                      final filtered = q.isEmpty
                          ? items
                          : items.where((p) {
                              return p.productName.toLowerCase().contains(q) ||
                                  p.productCode.toLowerCase().contains(q) ||
                                  p.sku.toLowerCase().contains(q);
                            }).toList();

                      return Column(
                        children: [
                          _buildListSearchField(),
                          Expanded(child: _buildProductsGrid(filtered)),
                        ],
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: themeColor,
                        strokeWidth: 3,
                      ),
                    ),
                    error: (err, _) => _buildError(
                      context,
                      () => ref.invalidate(provider),
                      err.toString(),
                    ),
                  );
                }

                if (parsedCategoryId != null) {
                  final async = ref.watch(
                    productsByCategoryProvider(parsedCategoryId),
                  );
                  return async.when(
                    data: (items) {
                      if (items.isEmpty) {
                        return Center(
                          child: Text(
                            'No products found in this category',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: Colors.black54),
                          ),
                        );
                      }
                      final q = _listSearchController.text.trim().toLowerCase();

                      final filtered = q.isEmpty
                          ? items
                          : items.where((p) {
                              return p.productName.toLowerCase().contains(q) ||
                                  p.productCode.toLowerCase().contains(q) ||
                                  p.sku.toLowerCase().contains(q);
                            }).toList();

                      return Column(
                        children: [
                          _buildListSearchField(),
                          Expanded(child: _buildProductsGrid(filtered)),
                        ],
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: themeColor,
                        strokeWidth: 3,
                      ),
                    ),
                    error: (err, _) => _buildError(
                      context,
                      () => ref.invalidate(
                        productsByCategoryProvider(parsedCategoryId),
                      ),
                      err.toString(),
                    ),
                  );
                }

                return Center(
                  child: Text(
                    'Invalid category parameters',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                );
              }

              // ------------------ DEFAULT: show ALL PRODUCTS ------------------
              final allAsync = ref.watch(productsListProvider);
              return allAsync.when(
                data: (items) => _buildProductsGrid(items),
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: themeColor,
                    strokeWidth: 3,
                  ),
                ),
                error: (err, _) => _buildError(
                  context,
                  () => ref.invalidate(productsListProvider),
                  err.toString(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildListSearchField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: _listSearchController,
        onChanged: (_) => setState(() {}),
        cursorColor: themeColor,

        // 👇 THIS controls the typed text color
        style: const TextStyle(color: Colors.black, fontSize: 14),

        decoration: InputDecoration(
          hintText: 'Search in this category',
          hintStyle: TextStyle(color: themeColor.withValues(alpha: 0.6)),

          prefixIcon: Icon(Icons.search, color: themeColor),
          suffixIcon: _listSearchController.text.isEmpty
              ? null
              : IconButton(
                  icon: Icon(Icons.clear, color: themeColor),
                  onPressed: () {
                    setState(() => _listSearchController.clear());
                  },
                ),

          isDense: true,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: themeColor.withValues(alpha: 0.4)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: themeColor.withValues(alpha: 0.4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: themeColor, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return SizedBox(
      height: 40, // controls vertical alignment inside AppBar
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        autofocus: false,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        cursorColor: Colors.white,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: 'Search products',
          hintStyle: const TextStyle(color: Colors.white70),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 0,
          ),
          isDense: true,
          suffixIcon: (_controller.text.isEmpty)
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white),
                  onPressed: () {
                    setState(() => _controller.clear());
                  },
                ),
        ),
        onChanged: (v) => setState(() {}),
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildProductsGrid(List<Product> products) {
    if (products.isEmpty) {
      return Center(
        child: Text(
          'No products found',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.black54),
        ),
      );
    }

    return ListView.separated(
      itemCount: products.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = products[index];

        return HomeProductCard(
          product: product,
          onTap: () {
            context.push('/home/products/${product.productId}');
          },
          onAddToCart: (qty) async {
            try {
              await ref.read(
                addToCartProvider({
                  'product_id': product.productId,
                  'quantity': qty,
                }).future,
              );

              // refresh cart data
              ref.invalidate(cartProvider);

              if (mounted) {
                final messenger = ScaffoldMessenger.of(this.context);

                messenger.clearSnackBars(); // 👈 clear previous SnackBars first

                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Added $qty × ${product.productName}'),
                    backgroundColor: themeColor,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                final messenger = ScaffoldMessenger.of(this.context);

                messenger.clearSnackBars(); // 👈 clear previous SnackBars first

                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Failed to add to cart: $e'),
                    backgroundColor: themeColor,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            }
          },
        );
      },
    );
  }

  Widget _buildError(BuildContext context, VoidCallback retry, String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Error: $message'),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(backgroundColor: themeColor),
          ),
        ],
      ),
    );
  }
}

