import '../datasources/donor_api_service.dart';
import '../models/donor_page_model.dart';

class DonorRepository {
  final DonorApiService apiService;

  DonorRepository({
    required this.apiService,
  });

  Future<DonorPageModel> fetchDonors({
    int page = 1,
  }) async {
    final response = await apiService.getDonors(
      page: page,
    );

    final responseData =
    Map<String, dynamic>.from(response.data);

    final paginationData =
    Map<String, dynamic>.from(responseData['data']);

    return DonorPageModel.fromJson(paginationData);
  }
}
