import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/lessons/domain/entities/lesson_entity.dart';

sealed class ViewLessonsState {
  const ViewLessonsState();
}

final class ViewLessonsInitial extends ViewLessonsState {
  const ViewLessonsInitial();
}

final class ViewLessonsLoading extends ViewLessonsState {
  const ViewLessonsLoading();
}

final class ViewLessonsFailure extends ViewLessonsState {
  const ViewLessonsFailure({required this.error});

  final AppErrorModel error;
}

final class ViewLessonsSuccess extends ViewLessonsState {
  const ViewLessonsSuccess({required this.lessons});

  final List<LessonEntity> lessons;

  bool get hasNoLessons {
    return lessons.isEmpty;
  }
}
