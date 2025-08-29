class CatogModel {
  bool success;
  int page;
  int pageSize;
  int totalRecords;
  int totalPages;
  Categories categories;

  CatogModel({
    required this.success,
    required this.page,
    required this.pageSize,
    required this.totalRecords,
    required this.totalPages,
    required this.categories,
  });

  factory CatogModel.fromJson(Map<String, dynamic> json) => CatogModel(
        success: json["success"],
        page: json["page"],
        pageSize: json["pageSize"],
        totalRecords: json["totalRecords"],
        totalPages: json["totalPages"],
        categories: Categories.fromJson(json["categories"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "page": page,
        "pageSize": pageSize,
        "totalRecords": totalRecords,
        "totalPages": totalPages,
        "categories": categories.toJson(),
      };
}

class Categories {
  List<MainCategory> mainCategories;

  Categories({
    required this.mainCategories,
  });

  factory Categories.fromJson(Map<String, dynamic> json) => Categories(
        mainCategories: List<MainCategory>.from(
            json["main_categories"].map((x) => MainCategory.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "main_categories":
            List<dynamic>.from(mainCategories.map((x) => x.toJson())),
      };
}

class MainCategory {
  int id;
  String name;
  String description;
  int status;
  String image;
  DateTime createdAt;
  DateTime updatedAt;
  dynamic parent;

  MainCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.image,
    required this.createdAt,
    required this.updatedAt,
    required this.parent,
  });

  factory MainCategory.fromJson(Map<String, dynamic> json) => MainCategory(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        status: json["status"],
        image: json["image"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        parent: json["parent"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "status": status,
        "image": image,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "parent": parent,
      };
}
