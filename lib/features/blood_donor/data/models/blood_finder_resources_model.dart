class BloodFinderResourcesModel {
  final List<String> bloodGroups;

  const BloodFinderResourcesModel({
    required this.bloodGroups,
  });

  factory BloodFinderResourcesModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final data = json['data'] as Map<String, dynamic>? ?? {};

    final bloodGroupList =
        data['blood_groups'] as List<dynamic>? ?? [];

    return BloodFinderResourcesModel(
      bloodGroups: bloodGroupList
          .map((item) {
        return item['blood_group']?.toString().trim() ?? '';
      })
          .where((group) => group.isNotEmpty)
          .toList(),
    );
  }
}
