/// CommerceOS — Product Domain Layer
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/global_providers.dart';
import '../../../core/network/api_constants.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final String? category;
  final int stockQuantity;

  Product({
    required this.id, required this.name, required this.description,
    required this.price, this.imageUrl, this.category, this.stockQuantity = 0,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: json['name'] as String? ?? 'Unknown',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] as String?,
      category: json['category'] as String?,
      stockQuantity: (json['stockQuantity'] as num?)?.toInt() ?? 0,
    );
  }
}

final productListProvider = FutureProvider<List<Product>>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final res = await api.get(ApiConstants.products);
    if (res.data is List) {
      return (res.data as List).map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  } catch (_) {
    return [];
  }
});

final productDetailProvider = FutureProvider.family<Product?, String>((ref, id) async {
  final api = ref.watch(apiClientProvider);
  try {
    final res = await api.get('${ApiConstants.products}/$id');
    return Product.fromJson(res.data as Map<String, dynamic>);
  } catch (_) {
    return null;
  }
});
