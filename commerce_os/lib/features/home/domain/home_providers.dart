/// CommerceOS — Home Domain Providers & Models
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/global_providers.dart';
import '../../../core/network/api_constants.dart';

class ProductSummary {
  final String id;
  final String name;
  final double price;
  final String? imageUrl;

  ProductSummary({required this.id, required this.name, required this.price, this.imageUrl});

  factory ProductSummary.fromJson(Map<String, dynamic> json) {
    return ProductSummary(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: json['name'] as String? ?? 'Unknown',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] as String?,
    );
  }
}

final trendingProductsProvider = FutureProvider<List<ProductSummary>>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final response = await api.get(ApiConstants.products);
    final data = response.data;
    if (data is List) {
      return data.map((e) => ProductSummary.fromJson(e as Map<String, dynamic>)).take(10).toList();
    }
    return [];
  } catch (_) {
    return [];
  }
});
