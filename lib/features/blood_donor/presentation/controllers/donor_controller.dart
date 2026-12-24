import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/donor_page_model.dart';
import '../../data/models/blood_finder_resources_model.dart';

import '../../data/datasources/donor_api_service.dart';
import '../../data/repositories/donor_repository.dart';

import '../../../../core/network/dio_client.dart';


// 1. DioClient Provider
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});


// 2. DonorApiService Provider
final donorApiServiceProvider = Provider<DonorApiService>((ref) {
  final dioClient = ref.watch(dioClientProvider);

  return DonorApiService(
    dioClient: dioClient,
  );
});


// 3. DonorRepository Provider
final donorRepositoryProvider = Provider<DonorRepository>((ref) {
  final apiService = ref.watch(donorApiServiceProvider);

  return DonorRepository(
    apiService: apiService,
  );
});


// 4. DonorController Provider
final donorControllerProvider =
AsyncNotifierProvider<DonorController, DonorPageModel>(
  DonorController.new,
);


// 5. DonorController
class DonorController extends AsyncNotifier<DonorPageModel> {
  bool _isFetchingNextPage = false;

  @override
  Future<DonorPageModel> build() async {
    final repository = ref.watch(donorRepositoryProvider);

    return repository.fetchDonors();
  }

  // Refresh donor list
  Future<void> refreshDonors() async {
    _isFetchingNextPage = false;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(donorRepositoryProvider);

      return repository.fetchDonors(page: 1);
    });
  }

  // Load next page when user scrolls
  Future<void> loadNextPage() async {
    final currentData = state.value;

    if (currentData == null ||
        currentData.nextPageUrl == null ||
        _isFetchingNextPage) {
      return;
    }

    _isFetchingNextPage = true;

    // Show bottom loading indicator
    state = AsyncData(
      DonorPageModel(
        donors: currentData.donors,
        currentPage: currentData.currentPage,
        lastPage: currentData.lastPage,
        perPage: currentData.perPage,
        total: currentData.total,
        nextPageUrl: currentData.nextPageUrl,
        isLoadingMore: true,
      ),
    );

    try {
      final repository = ref.read(donorRepositoryProvider);

      final nextPage = await repository.fetchDonors(
        page: currentData.currentPage + 1,
      );

      // Append new donors to existing list
      final updatedDonors = [
        ...currentData.donors,
        ...nextPage.donors,
      ];

      state = AsyncData(
        DonorPageModel(
          donors: updatedDonors,
          currentPage: nextPage.currentPage,
          lastPage: nextPage.lastPage,
          perPage: nextPage.perPage,
          total: nextPage.total,
          nextPageUrl: nextPage.nextPageUrl,
          isLoadingMore: false,
        ),
      );
    } catch (error, stackTrace) {
      // Keep previously loaded donors if next page fails
      state = AsyncData(
        DonorPageModel(
          donors: currentData.donors,
          currentPage: currentData.currentPage,
          lastPage: currentData.lastPage,
          perPage: currentData.perPage,
          total: currentData.total,
          nextPageUrl: currentData.nextPageUrl,
          isLoadingMore: false,
        ),
      );

      // ignore: avoid_print
      print('Next page loading error: $error');

      // ignore: avoid_print
      print(stackTrace);
    } finally {
      _isFetchingNextPage = false;
    }
  }
}


// 6. Blood Group Controller Provider
final bloodGroupControllerProvider =
AsyncNotifierProvider<BloodGroupController, List<String>>(
  BloodGroupController.new,
);


// 7. Blood Group Controller
class BloodGroupController extends AsyncNotifier<List<String>> {

  @override
  Future<List<String>> build() async {
    final apiService = ref.watch(donorApiServiceProvider);

    final response = await apiService.getBloodFinderResources();

    final resources = BloodFinderResourcesModel.fromJson(
      Map<String, dynamic>.from(response.data),
    );

    return resources.bloodGroups;
  }

  // Refresh Blood Groups from API
  Future<void> refreshBloodGroups() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final apiService = ref.read(donorApiServiceProvider);

      final response = await apiService.getBloodFinderResources();

      final resources = BloodFinderResourcesModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      return resources.bloodGroups;
    });
  }
}
