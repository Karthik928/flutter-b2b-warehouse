import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:b2b/presentation/providers/cart_provider.dart';
import 'package:b2b/presentation/widgets/product_tile.dart';
import '../../domain/models/product.dart';
import '../../domain/models/category.dart';
import '../providers/categories_provider.dart';
import '../providers/product_search_provider.dart';
import '../providers/products_by_category_provider.dart';
import '../providers/products_by_subcategory_provider.dart';
import '../providers/selected_category_provider.dart';

/// HomeScreen: main products listing screen with search & category chips.
/// This file contains many inline comments explaining purpose and how things work.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Controller for text field used for searching products
  late final TextEditingController _searchController;

  // FocusNode used to observe focus state of the search TextField
  late final FocusNode _searchFocusNode;

  // Subscription to the productSearchProvider so we can keep the TextEditingController
  // in sync when the provider value changes elsewhere.
  ProviderSubscription<String>? _searchSubscription;

  static const Color themeColor = Color(0xFFFE9F43);

  @override
  void initState() {
    super.initState();

    // Initialize controller with current provider value (so search persists across navigation)
    _searchController = TextEditingController(
      text: ref.read(productSearchProvider),
    );

    // Create FocusNode and add a listener to rebuild when focus changes (for UI tweaks)
    _searchFocusNode = FocusNode()..addListener(_handleFocusChange);

    // Subscribe manually to provider changes and update controller text when provider changes.
    // This keeps controller and provider in sync without feedback loops.
    _searchSubscription = ref.listenManual<String>(productSearchProvider, (
      previous,
      next,
    ) {
      if (_searchController.text != next) {
        _searchController.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    });
  }

  // Called when the search field focus changes (true/false). We call setState
  // to update any UI that depends on focus like showing/hiding a clear button or suggestions.
  void _handleFocusChange() {
    setState(() {});
  }

  @override
  void dispose() {
    // Close the provider subscription. Depending on Riverpod version this may be .close() or .cancel().
    // If your Riverpod version throws an error, replace .close() with .cancel().
    _searchSubscription?.close();

    // Dispose FocusNode and controller to avoid memory leaks.
    _searchFocusNode.removeListener(_handleFocusChange);
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Riverpod state
    final selectedCategoryId = ref.watch(selectedCategoryProvider);
    final searchQuery = ref.watch(productSearchProvider);

    // URL params (deep linking)
    final uri = GoRouterState.of(context).uri;
    final subcategoryIdParam = uri.queryParameters['subcategory_id'];
    final categoryIdFromRoute = uri.queryParameters['category_id'];

    final effectiveCategoryId = categoryIdFromRoute != null
        ? int.tryParse(categoryIdFromRoute)
        : selectedCategoryId;

    final parsedSubcategoryId = subcategoryIdParam == null
        ? null
        : int.tryParse(subcategoryIdParam);

    final asyncProducts =
        (parsedSubcategoryId != null && effectiveCategoryId != null)
        ? ref.watch(
            productsByCategoryAndSubcategoryProvider(
              {
                    'category_id': effectiveCategoryId,
                    'subcategory_id': parsedSubcategoryId,
                  }
                  as CategorySubcategoryKey,
            ),
          )
        : ref.watch(productsByCategoryProvider(effectiveCategoryId));

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: CustomScrollView(
        slivers: [
          /// =======================
          /// APP BAR (LOGO + SEARCH)
          /// =======================
          SliverAppBar(
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            flexibleSpace: Container(color: themeColor.withValues(alpha: 0.95)),

            title: const Text(
              'b2b SEALS',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {
                  context.push('/home/products/search');
                },
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: _CategoryChipsSection(searchQuery: searchQuery),
          ),

          /// =======================
          /// PRODUCTS
          /// =======================
          asyncProducts.when(
            data: (products) {
              final filteredProducts = _applyProductSearch(
                products,
                searchQuery,
              );

              if (filteredProducts.isEmpty) {
                return SliverFillRemaining(
                  child: _EmptyState(
                    title: 'No products found',
                    message: searchQuery.isEmpty
                        ? 'There are no products in this category yet.'
                        : 'Try refining your search keywords.',
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 78),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (itemContext, index) {
                      final product = filteredProducts[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: HomeProductCard(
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
                                final messenger = ScaffoldMessenger.of(
                                  this.context,
                                );

                                messenger
                                    .clearSnackBars(); // 👈 clear previous SnackBars first

                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Added $qty × ${product.productName}',
                                    ),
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
                                    content: Text('Failed to add to cart: $e'),
                                    backgroundColor: themeColor,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      );
                    },
                    childCount: filteredProducts.length,

                    // 🔥 important performance flags
                    addAutomaticKeepAlives: false,
                    addRepaintBoundaries: true,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: themeColor,
                ),
              ),
            ),
            error: (err, _) => SliverFillRemaining(
              child: _EmptyState(
                title: 'Could not load products',
                message: err.toString(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper to apply simple search across product fields
  List<Product> _applyProductSearch(List<Product> products, String query) {
    if (query.isEmpty) return products;
    final normalized = query.toLowerCase();
    return products
        .where(
          (product) =>
              product.productName.toLowerCase().contains(normalized) ||
              product.categoryName.toLowerCase().contains(normalized) ||
              product.productCode.toLowerCase().contains(normalized) ||
              product.sku.toLowerCase().contains(normalized),
        )
        .toList(growable: false);
  }
}

/// Horizontal category chips list. Uses categoriesProvider to fetch categories.
/// Shows first 9 categories (plus "All" and "More" pill).
class _CategoryChipsSection extends ConsumerWidget {
  const _CategoryChipsSection({required this.searchQuery});

  final String searchQuery;
  static const Color themeColor = Color(0xFFFE9F43);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedCategoryId = ref.watch(selectedCategoryProvider);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return const SizedBox.shrink();
        }

        // Filter categories by search query; show up to 9 visible categories
        final visibleCategories = _filterCategories(categories, searchQuery);
        final hasMore = categories.length > visibleCategories.length;

        // Container with fixed height to hold chips
        return SizedBox(
          height: 100, // chip area height (adjust if you want larger chips)
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemBuilder: (context, index) {
              // index == 0 => "All" chip
              if (index == 0) {
                return _CategoryChip(
                  label: 'All',
                  icon: Icons.all_inbox_sharp,
                  selected: selectedCategoryId == null,
                  onTap: () {
                    // Select "All" by setting selectedCategoryProvider to null
                    ref.read(selectedCategoryProvider.notifier).select(null);
                  },
                );
              }

              // If we have more categories than visible, show "More" pill at the end
              if (hasMore && index == visibleCategories.length + 1) {
                return _CategoryChip(
                  label: 'More',
                  icon: Icons.more_horiz,
                  selected: false,
                  onTap: () {
                    // Navigate to full categories screen
                    context.go('/home/categories');
                  },
                );
              }

              // Otherwise map the visible category - note the -1 offset because index 0 is "All"
              final category = visibleCategories[index - 1];
              return _CategoryChip(
                label: category.name,
                imageUrl: category.imageUrl,
                selected: selectedCategoryId == category.categoryId,
                onTap: () {
                  // When tapping a category, update the selectedCategoryProvider
                  ref
                      .read(selectedCategoryProvider.notifier)
                      .select(category.categoryId);
                },
              );
            },
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemCount: visibleCategories.length + 1 + (hasMore ? 1 : 0),
          ),
        );
      },

      // Loading: small placeholder spinner in chip area
      loading: () => const SizedBox(
        height: 100,
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 3, color: themeColor),
          ),
        ),
      ),

      // Error: hide the chip area for now
      error: (err, _) => const SizedBox.shrink(),
    );
  }

  // Filter categories by query and limit to 9 items for visible list.
  List<Category> _filterCategories(List<Category> categories, String query) {
    if (query.isEmpty) {
      // Show first 9 categories (so list shows "All" + 9 categories = 10 pills total)
      return categories.take(9).toList(growable: false);
    }
    final normalized = query.toLowerCase();
    final filtered = categories
        .where((category) => category.name.toLowerCase().contains(normalized))
        .take(9)
        .toList(growable: false);

    // If filter returns empty, fall back to first 9 categories so user still sees options.
    return filtered.isEmpty
        ? categories.take(9).toList(growable: false)
        : filtered;
  }
}

/// Single category chip. Sized and styled consistently.
/// NOTE: height/width tuned for readability; adjust constants if you want larger or smaller chips.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    this.imageUrl,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String? imageUrl;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const Color themeColor = Color(0xFFFE9F43);

    // InkWell provides tap ripple; Container draws background, border, and sizes.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        // Fixed width to create a grid-like chips look; adjust width to increase/decrease chip size.
        width: 80,
        // Height large enough to accommodate 30px image + label + padding.
        height: 55,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
        decoration: BoxDecoration(
          // Background color changes when selected (uses theme surface colors)
          color: selected
              ? themeColor.withValues(alpha: 0.2)
              : theme.colorScheme.surface,

          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            // Border color is independent of background color; use withOpacity for subtlety.
            color: selected
                ? themeColor
                : theme.colorScheme.outline.withValues(alpha: 0.32),

            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Category image (if provided) or fallback icon.
            if (imageUrl != null && imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  imageUrl!,
                  width: 36, // slightly larger than before for clarity
                  height: 36,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    icon ?? Icons.category_outlined,
                    size: 30,
                    color: selected
                        ? themeColor
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Icon(
                icon ?? Icons.category_outlined,
                size: 35,
                color: selected
                    ? themeColor
                    : theme.colorScheme.onSurfaceVariant,
              ),

            const SizedBox(height: 8),

            // Category label text
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                  fontSize: 11, // slightly larger label for readability
                ),
                textScaler: const TextScaler.linear(0.775),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable empty state widget used across the screen.
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 50,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurfaceVariant,
              ),

              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            //if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}


