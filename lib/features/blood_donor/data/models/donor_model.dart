class DonorModel {
  final int id;
  final String name;
  final String companyName;
  final String designation;
  final String employeeId;
  final String department;
  final String dateOfBirth;
  final int? age;
  final String gender;
  final String bloodGroup;
  final String phoneNumber;
  final int? status;

  const DonorModel({
    required this.id,
    required this.name,
    required this.companyName,
    required this.designation,
    required this.employeeId,
    required this.department,
    required this.dateOfBirth,
    this.age,
    required this.gender,
    required this.bloodGroup,
    required this.phoneNumber,
    this.status,
  });

  // Convert API JSON into DonorModel
  factory DonorModel.fromJson(Map<String, dynamic> json) {
    return DonorModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      companyName: json['company_name']?.toString() ?? '',
      designation: json['designation']?.toString() ?? '',
      employeeId: json['emp_id']?.toString() ?? '',
      department: json['department']?.toString() ?? '',
      dateOfBirth: json['date_of_birth']?.toString() ?? '',
      age: int.tryParse(json['age']?.toString() ?? ''),
      gender: json['gender']?.toString() ?? '',
      bloodGroup: json['blood_group']?.toString() ?? '',
      phoneNumber: json['cell_no']?.toString() ?? '',
      status: int.tryParse(json['status']?.toString() ?? ''),
    );
  }
}
