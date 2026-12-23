import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DioClient {
  late final Dio dio;

  DioClient() {
    final apiToken = dotenv.env['API_TOKEN'];

    if (apiToken == null || apiToken.isEmpty) {
      throw Exception('API Token not found in .env file');
    }

    dio = Dio(
      BaseOptions(
        baseUrl: 'https://hris.sslwireless.com/api/v1/',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiToken',
        },
      ),
    );
  }
}
