class BannerListModel {
  final bool success;
  final int page;
  final int pageSize;
  final int totalRecords;
  final int totalPages;
  final List<BannerData> data;

  BannerListModel({
    required this.success,
    required this.page,
    required this.pageSize,
    required this.totalRecords,
    required this.totalPages,
    required this.data,
  });

  factory BannerListModel.fromJson(Map<String, dynamic> json) {
    return BannerListModel(
      success: json['success'],
      page: json['page'],
      pageSize: json['pageSize'],
      totalRecords: json['totalRecords'],
      totalPages: json['totalPages'],
      data: List<BannerData>.from(
        json['data'].map((item) => BannerData.fromJson(item)),
      ),
    );
  }
}

class BannerData {
  final String id;
  final String heading;
  final String link;
  final dynamic price; // null or dynamic type
  final String image;
  final String status;
  final String createdAt;
  final String updatedAt;

  BannerData({
    required this.id,
    required this.heading,
    required this.link,
    required this.price,
    required this.image,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BannerData.fromJson(Map<String, dynamic> json) {
    return BannerData(
      id: json['id'],
      heading: json['heading'] ?? '',
      link: json['link'],
      price: json['price'],
      image: json['image'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
