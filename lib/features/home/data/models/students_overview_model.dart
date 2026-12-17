import 'package:equatable/equatable.dart';

class StudentsOverviewModel extends Equatable {
  const StudentsOverviewModel({
    required this.totalStudents,
    this.includesProvisionedAccounts = true,
  });

  static const StudentsOverviewModel empty = StudentsOverviewModel(
    totalStudents: 0,
  );

  final int totalStudents;
  final bool includesProvisionedAccounts;

  bool get hasStudents => totalStudents > 0;

  @override
  List<Object?> get props => [totalStudents, includesProvisionedAccounts];
}
