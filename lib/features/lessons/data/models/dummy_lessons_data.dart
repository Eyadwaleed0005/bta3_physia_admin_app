import 'package:bta3_physia_admin/app/routes/app_images_routes.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_model.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';

/// Seed lessons for a course. Kept beside the lessons models so the courses
/// data source can import the lesson shape without duplicating it.
abstract final class DummyLessonsData {
  const DummyLessonsData._();

  static String newLessonId() =>
      'lesson_${DateTime.now().microsecondsSinceEpoch}';

  static String newExamId() => 'exam_${DateTime.now().microsecondsSinceEpoch}';

  static String newQuestionId() =>
      'question_${DateTime.now().microsecondsSinceEpoch}';

  static List<LessonModel> seedFor(String courseId) {
    if (courseId != 'course_2') return const <LessonModel>[];

    final String cover = AppImage().courseBanner;
    const String video = 'https://www.youtube.com/watch?v=physics-intro';

    return <LessonModel>[
      LessonModel(
        id: 'lesson_2_1',
        title: 'مقدمة عن الحركة',
        description:
            'تعريف الحركة والمسافة والإزاحة مع أمثلة من الحياة اليومية.',
        videoUrl: video,
        coverAsset: cover,
        memoName: 'مذكرة-مقدمة-الحركة.pdf',
        memoPath: 'dummy://lessons/lesson_2_1/memo.pdf',
        status: LessonStatus.published,
        exam: const LessonQuizModel(
          id: 'exam_2_1',
          title: 'تدريب مقدمة الحركة',
          questions: <LessonQuizQuestionModel>[
            LessonQuizQuestionModel(
              id: 'question_2_1_1',
              text: 'ما الفرق بين المسافة والإزاحة؟',
              options: <String>[
                'لا يوجد فرق بينهما',
                'المسافة كمية متجهة والإزاحة قياسية',
                'الإزاحة في اتجاه محدد والمسافة طول المسار',
                'الإزاحة تساوي المسافة دائمًا',
              ],
              correctIndex: 2,
            ),
            LessonQuizQuestionModel(
              id: 'question_2_1_2',
              text: 'أي العبارات صحيحة عن سرعة الجسم؟',
              options: <String>[
                'تقاس بالمتر',
                'تقاس بالمتر لكل ثانية',
                'لا تعتمد على الزمن',
                'تساوي المسافة مضروبة في الزمن',
              ],
              correctIndex: 1,
            ),
          ],
        ),
      ),
      LessonModel(
        id: 'lesson_2_2',
        title: 'القياس والأدوات',
        description: 'أدوات القياس المستخدمة في المعمل وكيفية قراءتها.',
        coverAsset: cover,
        status: LessonStatus.unpublished,
      ),
      LessonModel(
        id: 'lesson_2_3',
        title: 'تمارين على السرعة',
        description: 'مسائل تدريبية على السرعة المتوسطة واللحظية.',
        videoUrl: video,
        coverAsset: cover,
        status: LessonStatus.published,
      ),
    ];
  }
}
