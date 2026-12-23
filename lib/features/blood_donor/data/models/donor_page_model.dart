import 'donor_model.dart';

class DonorPageModel {
  final List<DonorModel> donors;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final String? nextPageUrl;
  final bool isLoadingMore;

  const DonorPageModel({
    required this.donors,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.nextPageUrl,
    this.isLoadingMore = false,
  });

  factory DonorPageModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final donorList = json['data'] as List<dynamic>? ?? [];

    return DonorPageModel(
      donors: donorList.map((item) {
        return DonorModel.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList(),
      currentPage: int.tryParse(
        json['current_page']?.toString() ?? '',
      ) ??
          1,
      lastPage: int.tryParse(
        json['last_page']?.toString() ?? '',
      ) ??
          1,
      perPage: int.tryParse(
        json['per_page']?.toString() ?? '',
      ) ??
          20,
      total: int.tryParse(
        json['total']?.toString() ?? '',
      ) ??
          0,
      nextPageUrl: json['next_page_url']?.toString(),
    );
  }
}
