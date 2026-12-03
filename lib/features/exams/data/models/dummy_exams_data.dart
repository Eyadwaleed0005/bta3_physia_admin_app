import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_attempt_model.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:bta3_physia_admin/features/students/data/models/dummy_students_data.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:dartz/dartz.dart';

enum DummyExamsScenario { success, empty, failure }

const DummyExamsScenario kDummyExamsScenario = DummyExamsScenario.success;

abstract final class DummyExamsData {
  const DummyExamsData._();

  static const Duration simulatedLatency = Duration(milliseconds: 550);

  static const AppErrorModel _unavailableError = AppErrorModel(
    code: 'exams_unavailable',
    message: 'تعذّر تحميل الامتحانات. تأكد من الاتصال بالإنترنت وأعد المحاولة.',
    type: AppErrorType.unknown,
    isRetryable: true,
  );

  static const AppErrorModel _notFoundError = AppErrorModel(
    code: 'exam_not_found',
    message:
        'تعذّر العثور على بيانات الامتحان. ارجع إلى القائمة وحاول مرة أخرى.',
    type: AppErrorType.notFound,
    isRetryable: false,
  );

  static const AppErrorModel _saveError = AppErrorModel(
    code: 'exam_save_failed',
    message: 'تعذّر حفظ بيانات الامتحان. تحقق من الاتصال ثم حاول مرة أخرى.',
    type: AppErrorType.unknown,
    isRetryable: true,
  );

  static const AppErrorModel _editLockedError = AppErrorModel(
    code: 'exam_edit_locked',
    message: 'لا يمكن تعديل الامتحان بعد بدء أول محاولة.',
    type: AppErrorType.conflict,
    isRetryable: false,
  );

  static const AppErrorModel _deleteBlockedError = AppErrorModel(
    code: 'exam_delete_blocked',
    message: 'لا يمكن حذف الامتحان أثناء وجود محاولة لم تنتهِ.',
    type: AppErrorType.conflict,
    isRetryable: false,
  );

  static List<ExamModel>? _examsCache;
  static Map<String, List<ExamAttemptModel>>? _attemptsCache;

  static List<ExamModel> get _exams => _examsCache ??= _buildExams();

  static Map<String, List<ExamAttemptModel>> get _attempts =>
      _attemptsCache ??= _buildAttempts();

  static String newExamId() => 'exam_${DateTime.now().microsecondsSinceEpoch}';

  static String newQuestionId() =>
      'exam_question_${DateTime.now().microsecondsSinceEpoch}';

  static Future<Either<AppErrorModel, List<ExamModel>>> load() async {
    await Future<void>.delayed(simulatedLatency);

    return switch (kDummyExamsScenario) {
      DummyExamsScenario.success => Right<AppErrorModel, List<ExamModel>>(
        List<ExamModel>.of(_exams),
      ),
      DummyExamsScenario.empty => const Right<AppErrorModel, List<ExamModel>>(
        <ExamModel>[],
      ),
      DummyExamsScenario.failure => const Left<AppErrorModel, List<ExamModel>>(
        _unavailableError,
      ),
    };
  }

  static Future<Either<AppErrorModel, ExamModel>> loadExam(
    String examId,
  ) async {
    await Future<void>.delayed(simulatedLatency);

    if (kDummyExamsScenario == DummyExamsScenario.failure) {
      return const Left<AppErrorModel, ExamModel>(_unavailableError);
    }

    final ExamModel? exam = findById(examId);

    if (exam == null) {
      return const Left<AppErrorModel, ExamModel>(_notFoundError);
    }

    return Right<AppErrorModel, ExamModel>(exam);
  }

  static ExamModel? findById(String examId) {
    for (final ExamModel exam in _exams) {
      if (exam.id == examId) return exam;
    }

    return null;
  }

  static List<ExamAttemptModel> attemptsOf(String examId) {
    return List<ExamAttemptModel>.unmodifiable(
      _attempts[examId] ?? const <ExamAttemptModel>[],
    );
  }

  static ExamAttemptModel? attemptById(String examId, String attemptId) {
    for (final ExamAttemptModel attempt in attemptsOf(examId)) {
      if (attempt.id == attemptId) return attempt;
    }

    return null;
  }

  static bool hasAnyAttempt(String examId) => attemptsOf(examId).isNotEmpty;

  static bool hasRunningAttempt(String examId) {
    return attemptsOf(examId).any((ExamAttemptModel attempt) {
      return attempt.isRunning;
    });
  }

  /// The in-progress attempt that blocks deleting [studentId], if any.
  static ExamAttemptModel? runningAttemptForStudent(String studentId) {
    for (final List<ExamAttemptModel> attempts in _attempts.values) {
      for (final ExamAttemptModel attempt in attempts) {
        if (attempt.studentId == studentId && attempt.isRunning) {
          return attempt;
        }
      }
    }

    return null;
  }

  static bool hasRunningAttemptForStudent(String studentId) {
    return runningAttemptForStudent(studentId) != null;
  }

  /// Removes every exam attempt made by [studentId]. Called when the student
  /// account is deleted so the student's tile disappears from the exam
  /// management/attempts screens.
  static void removeStudentAttempts(String studentId) {
    for (final String examId in List<String>.of(_attempts.keys)) {
      final List<ExamAttemptModel> attempts = _attempts[examId] ?? const [];
      final List<ExamAttemptModel> remaining = attempts
          .where((ExamAttemptModel attempt) => attempt.studentId != studentId)
          .toList(growable: false);

      if (remaining.isEmpty) {
        _attempts.remove(examId);
      } else {
        _attempts[examId] = remaining;
      }
    }
  }

  static bool canEditExam(String examId) => !hasAnyAttempt(examId);

  static bool canDeleteExam(String examId) => !hasRunningAttempt(examId);

  static Future<Either<AppErrorModel, ExamModel>> saveExam(
    ExamModel exam,
  ) async {
    await Future<void>.delayed(simulatedLatency);

    if (kDummyExamsScenario == DummyExamsScenario.failure) {
      return const Left<AppErrorModel, ExamModel>(_saveError);
    }

    final int index = _exams.indexWhere((ExamModel item) => item.id == exam.id);

    if (index != -1 && hasAnyAttempt(exam.id)) {
      return const Left<AppErrorModel, ExamModel>(_editLockedError);
    }

    if (index == -1) {
      _exams.add(exam);
    } else {
      _exams[index] = exam;
    }

    return Right<AppErrorModel, ExamModel>(exam);
  }

  static Future<Either<AppErrorModel, ExamModel>> setStatus(
    String examId,
    ExamStatus status,
  ) async {
    await Future<void>.delayed(simulatedLatency);

    if (kDummyExamsScenario == DummyExamsScenario.failure) {
      return const Left<AppErrorModel, ExamModel>(_saveError);
    }

    final int index = _exams.indexWhere((ExamModel exam) => exam.id == examId);

    if (index == -1) {
      return const Left<AppErrorModel, ExamModel>(_notFoundError);
    }

    final ExamModel updated = _exams[index].copyWith(status: status);
    _exams[index] = updated;

    return Right<AppErrorModel, ExamModel>(updated);
  }

  static Future<Either<AppErrorModel, Unit>> deleteExam(String examId) async {
    await Future<void>.delayed(simulatedLatency);

    if (kDummyExamsScenario == DummyExamsScenario.failure) {
      return const Left<AppErrorModel, Unit>(_unavailableError);
    }

    if (hasRunningAttempt(examId)) {
      return const Left<AppErrorModel, Unit>(_deleteBlockedError);
    }

    _exams.removeWhere((ExamModel exam) => exam.id == examId);
    _attempts.remove(examId);
    DummyStudentsData.removeExamResults(examId);

    return const Right<AppErrorModel, Unit>(unit);
  }

  static List<ExamModel> _buildExams() {
    return <ExamModel>[
      ExamModel(
        id: 'exam_1',
        title: 'امتحان قوانين نيوتن',
        gradeId: 'secondary_2',
        durationMinutes: 30,
        status: ExamStatus.published,
        questions: const <ExamQuestionModel>[
          ExamQuestionModel(
            id: 'exam_1_q1',
            text: 'ما مقدار تسارع جسم كتلته ٢ كجم تؤثر عليه قوة ١٠ نيوتن؟',
            options: <String>['٢ م/ث²', '٥ م/ث²', '١٠ م/ث²', '٢٠ م/ث²'],
            correctIndex: 1,
            score: 5,
          ),
          ExamQuestionModel(
            id: 'exam_1_q2',
            text: 'ينص قانون نيوتن الثاني على أن القوة تساوي:',
            options: <String>[
              'الكتلة مضروبة في التسارع',
              'الكتلة مضروبة في السرعة',
              'الشغل مقسومًا على الزمن',
              'الوزن مضروبًا في المسافة',
            ],
            correctIndex: 0,
            score: 5,
          ),
          ExamQuestionModel(
            id: 'exam_1_q3',
            text: 'إذا أثرت قوتان متساويتان في الاتجاه نفسه على جسم، فإن القوة المحصلة:',
            options: <String>[
              'تساوي صفرًا',
              'تساوي مجموع القوتين',
              'تساوي الفرق بينهما',
              'تكون عمودية على الحركة',
            ],
            correctIndex: 1,
            score: 5,
          ),
          ExamQuestionModel(
            id: 'exam_1_q4',
            text: 'وحدة قياس القوة في النظام الدولي هي:',
            options: <String>['الجول', 'النيوتن', 'الواط', 'الباسكال'],
            correctIndex: 1,
            score: 5,
          ),
        ],
      ),
    ];
  }

  static Map<String, List<ExamAttemptModel>> _buildAttempts() {
    final Map<String, List<ExamAttemptModel>> attempts =
        <String, List<ExamAttemptModel>>{
          'exam_1': <ExamAttemptModel>[
            ExamAttemptModel(
              id: 'attempt_1',
              examId: 'exam_1',
              studentId: 'student_1',
              studentName: 'نور أحمد',
              studentEmail: 'nour@example.com',
              startedAt: DateTime(2026, 12, 2, 10, 15),
            ),
            ExamAttemptModel(
              id: 'attempt_2',
              examId: 'exam_1',
              studentId: 'student_2',
              studentName: 'ياسين أحمد',
              studentEmail: 'yassin@example.com',
              startedAt: DateTime(2026, 11, 30, 17, 45),
              status: ExamAttemptStatus.completed,
              submittedAt: DateTime(2026, 11, 30, 18, 30),
              score: 18,
            ),
          ],
        };

    _syncCompletedAttemptResults(attempts);

    return attempts;
  }

  /// Mirrors graded attempts into the students feature so a finished attempt is
  /// visible in the student's results record.
  static void _syncCompletedAttemptResults(
    Map<String, List<ExamAttemptModel>> attempts,
  ) {
    for (final MapEntry<String, List<ExamAttemptModel>> entry
        in attempts.entries) {
      final ExamModel? exam = findById(entry.key);

      if (exam == null) continue;

      for (final ExamAttemptModel attempt in entry.value) {
        if (!attempt.isCompleted) continue;

        final String? scoreLabel = attempt.scoreLabel(exam.totalScore);

        if (scoreLabel == null) continue;

        DummyStudentsData.upsertExamResult(
          studentId: attempt.studentId,
          result: StudentExamResultModel(
            examId: exam.id,
            title: exam.title,
            scoreLabel: scoreLabel,
            dateLabel: attempt.submittedDateLabel,
          ),
        );
      }
    }
  }
}
