class AdsListModel {
  final bool success;
  final int page;
  final int pageSize;
  final int totalRecords;
  final int totalPages;
  final List<AdsData> data;

  AdsListModel({
    required this.success,
    required this.page,
    required this.pageSize,
    required this.totalRecords,
    required this.totalPages,
    required this.data,
  });

  factory AdsListModel.fromJson(Map<String, dynamic> json) {
    return AdsListModel(
      success: json['success'],
      page: json['page'],
      pageSize: json['pageSize'],
      totalRecords: json['totalRecords'],
      totalPages: json['totalPages'],
      data: List<AdsData>.from(
        json['data'].map((item) => AdsData.fromJson(item)),
      ),
    );
  }
}

class AdsData {
  final String id;
  final String heading;
  final String link;
  final String image;
  final String status;
  final String createdAt;
  final String updatedAt;

  AdsData({
    required this.id,
    required this.heading,
    required this.link,
    required this.image,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AdsData.fromJson(Map<String, dynamic> json) {
    return AdsData(
      id: json['id'],
      heading: json['heading'] ?? '',
      link: json['link'],
      image: json['image'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
