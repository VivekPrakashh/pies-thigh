class ProductModel {
  final bool success;
  final int page;
  final int pageSize;
  final int totalRecords;
  final int totalPages;
  final ProductContainer products;

  ProductModel({
    required this.success,
    required this.page,
    required this.pageSize,
    required this.totalRecords,
    required this.totalPages,
    required this.products,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      success: json['success'] ?? false,
      page: json['page'] ?? 1,
      pageSize: json['pageSize'] ?? 0,
      totalRecords: json['totalRecords'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      products: ProductContainer.fromJson({
        "products": json['products']?['products'] ?? [],
      }),
    );
  }
}

class ProductContainer {
  final List<Product> products;

  ProductContainer({required this.products});

  factory ProductContainer.fromJson(Map<String, dynamic> json) {
    final productsList = json['products'] as List<dynamic>? ?? [];
    return ProductContainer(
      products: productsList.map((e) => Product.fromJson(e)).toList(),
    );
  }
}

class Product {
  final int id;
  final String name;
  final Category category;
  final String description;
  final String ingredients;
  final String allergenInfo;
  final String? price;
  final String? discountPrice;
  final String stockStatus;
  final String? servingSize;
  final List<ServingSize> servingSizes;
  final int totalStock;
  final int reorderLevel;
  final String? weight;
  final String cakeSize;
  final String flavorVariants;
  final List<String> addOns;
  final List<String> productImages;
  final String calories;
  final String nutritionFacts;
  final String? prepTime;
  final String? deliveryOption;
  final String? shelfLife;
  final String tags;
  final String reviews;
  final String relatedProducts;
  final int totalSales;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.ingredients,
    required this.allergenInfo,
    this.price,
    this.discountPrice,
    required this.stockStatus,
    this.servingSize,
    required this.servingSizes,
    required this.totalStock,
    required this.reorderLevel,
    this.weight,
    required this.cakeSize,
    required this.flavorVariants,
    required this.addOns,
    required this.productImages,
    required this.calories,
    required this.nutritionFacts,
    this.prepTime,
    this.deliveryOption,
    this.shelfLife,
    required this.tags,
    required this.reviews,
    required this.relatedProducts,
    required this.totalSales,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      category: Category.fromJson(json['category'] ?? {}),
      description: json['description'] ?? '',
      ingredients: json['ingredients'] ?? '',
      allergenInfo: json['allergen_info'] ?? '',
      price: json['price']?.toString(),
      discountPrice: json['discount_price']?.toString(),
      stockStatus: json['stock_status'] ?? '',
      servingSize: json['serving_size'],
      servingSizes:
          (json['serving_sizes'] as List<dynamic>? ?? [])
              .map((e) => ServingSize.fromJson(e))
              .toList(),
      totalStock: json['total_stock'] ?? 0,
      reorderLevel: json['reorder_level'] ?? 0,
      weight: json['weight']?.toString(),
      cakeSize: json['cake_size'] ?? '',
      flavorVariants: json['flavor_variants'] ?? '',
      addOns:
          (json['add_ons'] as List?)?.map((e) => e.toString()).toList() ?? [],
      productImages:
          (json['product_images'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      calories: json['calories'] ?? '',
      nutritionFacts: json['nutrition_facts'] ?? '',
      prepTime: json['prep_time'],
      deliveryOption: json['delivery_option'],
      shelfLife: json['shelf_life'],
      tags: json['tags'] ?? '',
      reviews: json['reviews'] ?? '0',
      relatedProducts: json['related_products'] ?? '',
      totalSales: json['total_sales'] ?? 0,
      status: json['status'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }
}

class Category {
  final int id;
  final String name;
  final String? parent;

  Category({required this.id, required this.name, this.parent});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      parent: json['parent'],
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
      size: json['size'] ?? '',
      price: json['price'] ?? '0',
      discountPrice: json['discount_price'] ?? '0',
    );
  }
}
