import 'dart:io';

import 'package:bta3_physia_admin/core/helper/app_validator.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_dialogs/lesson_dialogs.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_image_file.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/args/lesson_quiz_args.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/add_lesson_quiz_question_cubit.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/add_lesson_quiz_question_state.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/add_lesson_quiz_question_screen_content_widget/add_lesson_quiz_question_form.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_dialogs/lesson_quiz_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddLessonQuizQuestionScreenContent extends StatefulWidget {
  const AddLessonQuizQuestionScreenContent({super.key, required this.args});

  final LessonQuizQuestionCreateArgs args;

  @override
  State<AddLessonQuizQuestionScreenContent> createState() =>
      _AddLessonQuizQuestionScreenContentState();
}

class _AddLessonQuizQuestionScreenContentState
    extends State<AddLessonQuizQuestionScreenContent> {
  String _questionText = '';
  String _degreeText = '';
  final List<String> _choices = List<String>.of(['', '', '', '']);

  LessonAttachment? _pickedImage;

  bool get _hasImage {
    return _pickedImage != null;
  }

  bool get _hasChanges {
    if (_questionText != '') return true;
    if (_degreeText.trim() != '') return true;
    if (_pickedImage != null) return true;

    for (int index = 0; index < _choices.length; index++) {
      if (_choices[index] != '') return true;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddLessonQuizQuestionCubit, AddLessonQuizQuestionState>(
      listener: (context, state) {
        if (state is AddLessonQuizQuestionSuccess) {
          showAppToast(context, message: 'تمت إضافة السؤال');
          Navigator.of(context).pop();
          return;
        }

        if (state is AddLessonQuizQuestionFailure) {
          showAppToast(
            context,
            message: state.error.message,
            icon: Icons.error_outline_rounded,
          );
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (didPop) return;

            _handleBack();
          },
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: CustomScreenHeader(
                  title: 'إضافة سؤال',
                  subtitle: 'اختيار من متعدد',
                  onBack: _handleBack,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                  child: _buildBody(state),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(AddLessonQuizQuestionState state) {
    return AddLessonQuizQuestionForm(
      imageUrl: _pickedImage?.path ?? '',
      hasImage: _hasImage,
      isBusy: state is AddLessonQuizQuestionLoading,
      onQuestionTextChanged: (String value) {
        _questionText = value;
      },
      onChoiceChanged: (int index, String value) {
        _choices[index] = value;
      },
      onDegreeChanged: (String value) {
        _degreeText = value;
      },
      onPickImage: _pickImage,
      onRemoveImage: _removeImage,
      onSave: _submit,
      onCancel: () => Navigator.of(context).pop(),
    );
  }

  Future<void> _handleBack() async {
    if (!_hasChanges) {
      Navigator.of(context).pop();
      return;
    }

    final LessonQuizUnsavedAction? action =
        await showLessonQuizUnsavedChangesDialog(context);

    if (!mounted || action == null) return;

    switch (action) {
      case LessonQuizUnsavedAction.save:
        await _submit();
      case LessonQuizUnsavedAction.discard:
        Navigator.of(context).pop();
      case LessonQuizUnsavedAction.resume:
        break;
    }
  }

  Future<void> _pickImage() async {
    final LessonAttachment? attachment = await showLessonImagePicker(
      context,
      target: LessonImageTarget.questionImage,
    );

    if (attachment == null || !mounted) return;

    setState(() {
      _pickedImage = attachment;
    });
  }

  Future<void> _removeImage() async {
    final bool confirmed = await showLessonQuizQuestionImageRemoveDialog(
      context,
    );

    if (!confirmed || !mounted) return;

    setState(() {
      _pickedImage = null;
    });
  }

  Future<void> _submit() async {
    final String? validationError = _validationError();

    if (validationError != null) {
      showAppToast(
        context,
        message: validationError,
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    final LessonQuizQuestionImageFile? image = await _buildImageFile();

    if (!mounted) return;

    context.read<AddLessonQuizQuestionCubit>().addQuestion(
      lessonId: widget.args.lessonId,
      questionText: _questionText.trim(),
      degree: int.tryParse(_degreeText.trim()) ?? 0,
      choices: _choices
          .map((String choice) => choice.trim())
          .toList(growable: false),
      image: image,
    );
  }

  String? _validationError() {
    final String? textError = AppValidator.LessonQuizQuestionText(
      _questionText,
    );

    if (textError != null) return textError;

    final String? degreeError = AppValidator.LessonQuizQuestionDegree(
      _degreeText,
    );

    if (degreeError != null) return degreeError;

    for (final String choice in _choices) {
      final String? choiceError = AppValidator.LessonQuizQuestionChoice(choice);

      if (choiceError != null) return choiceError;
    }

    return null;
  }

  Future<LessonQuizQuestionImageFile?> _buildImageFile() async {
    final LessonAttachment? pickedImage = _pickedImage;

    if (pickedImage == null) return null;

    return LessonQuizQuestionImageFile(
      name: pickedImage.name,
      sizeInBytes: pickedImage.sizeBytes,
      bytes: await File(pickedImage.path).readAsBytes(),
      path: pickedImage.path,
    );
  }
}
