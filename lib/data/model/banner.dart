
class Banner_model {
  //Product image URL 
  final String thumbnail ;
  final String id;
  final String? collectionId;
  final String title;
  final double price;
  final String? description;

  Banner_model(this.collectionId, this.id, this.thumbnail, 
               {this.title = '', this.price = 0.0, this.description});

  // Constructor from new API JSON 
  factory Banner_model.fromNewApiJson(Map<String, dynamic> productJson) {
    String thumbnailUrl = '';
    String productId = '';
    String title = '';
    double price = 0.0;
    String? description;

    // Extract data from  API response format
    if (productJson['images'] != null && productJson['images'] is List && productJson['images'].isNotEmpty) {
      thumbnailUrl = productJson['images'][0] is String ? productJson['images'][0] : '';
    } else if (productJson['image'] != null) {
      thumbnailUrl = productJson['image'] is String ? productJson['image'] : '';
    }

    productId = productJson['id']?.toString() ?? '';

    title = productJson['title'] ?? 'Product';

    // Handle price
    if (productJson['price'] != null) {
      if (productJson['price'] is num) {
        price = productJson['price'].toDouble();
      } else if (productJson['price'] is String) {
        price = double.tryParse(productJson['price']) ?? 0.0;
      }
    }

    description = productJson['description'];

    return Banner_model(
      'products', // collectionId
      productId,
      thumbnailUrl.isNotEmpty ? thumbnailUrl : 'https://via.placeholder.com/300x150?text=No+Image',
      title: title,
      price: price,
      description: description,
    );
  }

  // Keep original constructor for backward compatibility
  factory Banner_model.fromProductJson(Map<String, dynamic> jsonObject) {
    return Banner_model.fromNewApiJson(jsonObject);
  }

  // Original fromJson
  factory Banner_model.fromJson(Map<String, dynamic> jsonObject) {
    return Banner_model.fromNewApiJson(jsonObject);
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'thumbnail': thumbnail,
      'description': description,
      'collectionId': collectionId,
    };
  }
}