import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';

class DonorApiService {
  final DioClient dioClient;

  DonorApiService({
    required this.dioClient,
  });

  // Donor list API
  Future<Response<dynamic>> getDonors({
    int page = 1,
  }) async {
    final response = await dioClient.dio.get(
      'blood-finder',
      queryParameters: {
        'page': page,
      },
    );

    return response;
  }

  // Blood Finder Resources API
  Future<Response<dynamic>> getBloodFinderResources() async {
    final response = await dioClient.dio.get(
      'blood-finder-resources',
    );

    return response;
  }
}
