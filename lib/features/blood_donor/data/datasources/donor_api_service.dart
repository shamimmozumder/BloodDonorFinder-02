import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';

class DonorApiService {
  //constructor Injection
  final DioClient dioClient;

  DonorApiService({
    required this.dioClient,
  });

  // Fetch donors from API
  Future<Response<dynamic>> getDonors() async {
    try {
      final response = await dioClient.dio.get(
        'blood-finder',
      );

      return response;
    } on DioException {
      rethrow;
    }
  }
}
