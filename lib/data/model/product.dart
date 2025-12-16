class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final List<String> images;
  final double? rating;
  final int? reviewCount;
  final bool inStock;
  final String? brand;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.images,
    this.rating,
    this.reviewCount,
    required this.inStock,
    this.brand,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['tcin']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title'] ?? json['product_title'] ?? 'Unknown Product',
      description: json['description'] ?? json['product_description'] ?? '',
      price: _parsePrice(json['price']),
      images: _parseImages(json['images']),
      rating: _parseRating(json['rating']),
      reviewCount: json['review_count'] ?? json['total_reviews'],
      inStock: json['in_stock'] ?? true,
      brand: json['brand'] ?? json['manufacturer'],
    );
  }

  static double _parsePrice(dynamic priceData) {
    if (priceData == null) return 0.0;
    if (priceData is num) return priceData.toDouble();
    if (priceData is String) return double.tryParse(priceData) ?? 0.0;
    if (priceData is Map) {
      return (priceData['current_retail'] ?? 0.0).toDouble();
    }
    return 0.0;
  }

  static List<String> _parseImages(dynamic imagesData) {
    if (imagesData is List) {
      return imagesData.map<String>((image) {
        if (image is String) return image;
        if (image is Map) return image['base_url'] ?? image['url'] ?? '';
        return '';
      }).where((url) => url.isNotEmpty).toList();
    }
    return [];
  }

  static double? _parseRating(dynamic ratingData) {
    if (ratingData == null) return null;
    if (ratingData is num) return ratingData.toDouble();
    if (ratingData is String) return double.tryParse(ratingData);
    return null;
  }
}