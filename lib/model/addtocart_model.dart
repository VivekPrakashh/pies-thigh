class AddtocartModel {
  final int id;
  final int user;
  final List<CartItem> cartItems;
  final String createdAt;
  final String updatedAt;

  AddtocartModel({
    required this.id,
    required this.user,
    required this.cartItems,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AddtocartModel.fromJson(Map<String, dynamic> json) {
    return AddtocartModel(
      id: json['id'],
      user: json['user'],
      cartItems: List<CartItem>.from(
        json['cart_items'].map((item) => CartItem.fromJson(item)),
      ),
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class CartItem {
  final Product product;
  int quantity;
  final String size;
  final double price;
  final double discountPrice;

  CartItem({
    required this.product,
    required this.quantity,
    required this.size,
    required this.price,
    required this.discountPrice,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product']),
      quantity: json['quantity'],
      size: json['size'],
      price: _parseDouble(json['price']),
      discountPrice: _parseDouble(json['discount_price']),
    );
  }
}

double _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

class Product {
  final int id;
  final String name;
  final int category;
  final int categoryId;
  final String description;
  final String ingredients;
  final String allergenInfo;
  final String stockStatus;
  final int totalStock;
  final int reorderLevel;
  final String? weight;
  final String cakeSize;
  final String flavorVariants;
  final String? addOns;
  final List<String> productImagesBase64Output;
  final String calories;
  final String nutritionFacts;
  final String? prepTime;
  final String? deliveryOption;
  final String? shelfLife;
  final String tags;
  final String reviews;
  final String relatedProducts;
  final int totalSales;
  final bool status;
  final String createdAt;
  final String updatedAt;
  final List<ServingSize> servingSizes;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.categoryId,
    required this.description,
    required this.ingredients,
    required this.allergenInfo,
    required this.stockStatus,
    required this.totalStock,
    required this.reorderLevel,
    required this.weight,
    required this.cakeSize,
    required this.flavorVariants,
    required this.addOns,
    required this.productImagesBase64Output,
    required this.calories,
    required this.nutritionFacts,
    required this.prepTime,
    required this.deliveryOption,
    required this.shelfLife,
    required this.tags,
    required this.reviews,
    required this.relatedProducts,
    required this.totalSales,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.servingSizes,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      categoryId: json['category_id'],
      description: json['description'],
      ingredients: json['ingredients'],
      allergenInfo: json['allergen_info'],
      stockStatus: json['stock_status'],
      totalStock: json['total_stock'],
      reorderLevel: json['reorder_level'],
      weight: json['weight'],
      cakeSize: json['cake_size'],
      flavorVariants: json['flavor_variants'],
      addOns: json['add_ons'],
      productImagesBase64Output: List<String>.from(
        json['product_images_base64_output'],
      ),
      calories: json['calories'],
      nutritionFacts: json['nutrition_facts'],
      prepTime: json['prep_time'],
      deliveryOption: json['delivery_option'],
      shelfLife: json['shelf_life'],
      tags: json['tags'],
      reviews: json['reviews'],
      relatedProducts: json['related_products'],
      totalSales: json['total_sales'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      servingSizes: List<ServingSize>.from(
        json['serving_sizes'].map((e) => ServingSize.fromJson(e)),
      ),
    );
  }
}

class ServingSize {
  final String size;
  final String price;
  final String discountPrice;

  ServingSize({
    required this.size,
    required this.price,
    required this.discountPrice,
  });

  factory ServingSize.fromJson(Map<String, dynamic> json) {
    return ServingSize(
      size: json['size'],
      price: json['price'],
      discountPrice: json['discount_price'],
    );
  }
}
