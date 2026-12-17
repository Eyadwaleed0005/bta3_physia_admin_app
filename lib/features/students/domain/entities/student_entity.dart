class StudentEntity {
  final String studentId;
  final List<String> activeCourseIds;
  final String name;
  final String email;
  final String phone;
  final String gradeId;
  final bool isLoggedIn;

  String get statusLabel => isLoggedIn ? 'نشط' : 'غير نشط';

  StudentEntity({
    required this.studentId,
    required this.activeCourseIds,
    required this.name,
    required this.email,
    required this.phone,
    required this.gradeId,
    required this.isLoggedIn,
  });

  StudentEntity copyWith({
    String? studentId,
    List<String>? activeCourseIds,
    String? name,
    String? email,
    String? phone,
    String? gradeId,
    bool? isLoggedIn,
  }) {
    return StudentEntity(
      studentId: studentId ?? this.studentId,
      activeCourseIds: activeCourseIds ?? this.activeCourseIds,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gradeId: gradeId ?? this.gradeId,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }
}
