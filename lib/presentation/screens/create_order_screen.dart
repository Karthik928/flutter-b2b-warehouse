import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/products_provider.dart';
import 'package:go_router/go_router.dart';

class CreateOrderScreen extends ConsumerStatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  ConsumerState<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends ConsumerState<CreateOrderScreen> {
  final Map<int, int> _selected = {}; // ✅ int keys for product IDs
  static const Color themeColor = Color(0xFFFE9F43);

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create Order',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        toolbarHeight: 42, // <- new backgroundColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(color: themeColor.withValues(alpha: 0.85)),
          ),
        ),
      ),
      body: productsAsync.when(
        data: (products) => Column(
          children: [
            Expanded(
              child: ListView.separated(
                itemCount: products.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final p = products[i];
                  final qty = _selected[p.productId] ?? 0;

                  return ListTile(
                    title: Text(p.productName),
                    subtitle: Text('SKU: ${p.sku}'),
                    trailing: SizedBox(
                      width: 140,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              size: 28,
                              color: themeColor,
                            ),
                            onPressed: qty > 0
                                ? () => setState(
                                    () => _selected[p.productId] = qty - 1,
                                  )
                                : null,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: themeColor.withValues(alpha: 0.15),
                            ),
                            child: Text(
                              '$qty',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.add_circle_outline,
                              size: 28,
                              color: themeColor,
                            ),
                            onPressed: () => setState(
                              () => _selected[p.productId] = qty + 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _selected.values.any((v) => v > 0)
                          ? () {
                              if (mounted) {
                                final messenger = ScaffoldMessenger.of(context);

                                messenger
                                    .clearSnackBars(); // 👈 clear previous SnackBars first

                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Please use the Cart screen to place orders',
                                    ),
                                    backgroundColor: themeColor,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }

                              context.go('/home/cart');
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeColor,
                      ),

                      child: const Text('Submit Order'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: themeColor, strokeWidth: 3),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
