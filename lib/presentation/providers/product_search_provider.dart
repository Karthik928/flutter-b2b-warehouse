import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void updateQuery(String value) {
    state = value.trim();
  }

  void clear() {
    state = '';
  }
}

final productSearchProvider =
    NotifierProvider<ProductSearchNotifier, String>(
  ProductSearchNotifier.new,
);

