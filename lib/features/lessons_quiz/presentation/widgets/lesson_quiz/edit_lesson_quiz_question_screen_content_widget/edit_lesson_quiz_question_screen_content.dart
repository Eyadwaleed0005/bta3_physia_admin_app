import 'dart:io';

import 'package:bta3_physia_admin/core/helper/app_validator.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_dialogs/lesson_dialogs.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_image_file.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/args/lesson_quiz_args.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/edit_lesson_quiz_question_cubit.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/edit_lesson_quiz_question_state.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/edit_lesson_quiz_question_screen_content_widget/edit_lesson_quiz_question_form.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_dialogs/lesson_quiz_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const int _choiceCount = 4;

class EditLessonQuizQuestionScreenContent extends StatefulWidget {
  const EditLessonQuizQuestionScreenContent({super.key, required this.args});

  final LessonQuizQuestionEditArgs args;

  @override
  State<EditLessonQuizQuestionScreenContent> createState() =>
      _EditLessonQuizQuestionScreenContentState();
}

class _EditLessonQuizQuestionScreenContentState
    extends State<EditLessonQuizQuestionScreenContent> {
  late final LessonQuizQuestionEntity _question;

  late final String _initialQuestionText;
  late final List<String> _initialChoices;
  late final String _initialDegree;
  late final String _initialImageUrl;

  late String _questionText;
  late String _degreeText;
  late List<String> _choices;

  LessonAttachment? _pickedImage;
  bool _removeExistingImage = false;

  bool get _hasExistingImage {
    return _initialImageUrl.trim().isNotEmpty && !_removeExistingImage;
  }

  bool get _hasImage {
    return _pickedImage != null || _hasExistingImage;
  }

  String get _displayedImageUrl {
    return _pickedImage?.path ?? (_hasExistingImage ? _initialImageUrl : '');
  }

  bool get _hasChanges {
    if (_questionText != _initialQuestionText) return true;
    if (_degreeText.trim() != _initialDegree.trim()) return true;
    if (_pickedImage != null || _removeExistingImage) return true;

    for (int index = 0; index < _choices.length; index++) {
      if (_choices[index] != _initialChoices[index]) return true;
    }

    return false;
  }

  @override
  void initState() {
    super.initState();

    _question = widget.args.question;
    _initialQuestionText = _question.questionText;
    _initialChoices = List<String>.generate(
      _choiceCount,
      (int index) =>
          index < _question.choices.length ? _question.choices[index] : '',
    );
    _initialDegree = _question.degree.toString();
    _initialImageUrl = _question.imageUrl ?? '';

    _questionText = _initialQuestionText;
    _choices = List<String>.of(_initialChoices);
    _degreeText = _initialDegree;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<
      EditLessonQuizQuestionCubit,
      EditLessonQuizQuestionState
    >(
      listener: (context, state) {
        if (state is EditLessonQuizQuestionSuccess) {
          showAppToast(context, message: 'تم تحديث السؤال');
          Navigator.of(context).pop();
          return;
        }

        if (state is EditLessonQuizQuestionFailure) {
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
                  title: 'تعديل سؤال',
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

  Widget _buildBody(EditLessonQuizQuestionState state) {
    return EditLessonQuizQuestionForm(
      initialQuestionText: _initialQuestionText,
      initialChoices: _initialChoices,
      initialDegree: _initialDegree,
      imageUrl: _displayedImageUrl,
      hasImage: _hasImage,
      isBusy: state is EditLessonQuizQuestionLoading,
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
      _removeExistingImage = false;
    });
  }

  Future<void> _removeImage() async {
    final bool confirmed = await showLessonQuizQuestionImageRemoveDialog(
      context,
    );

    if (!confirmed || !mounted) return;

    setState(() {
      if (_pickedImage != null) {
        _pickedImage = null;
      } else {
        _removeExistingImage = true;
      }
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

    context.read<EditLessonQuizQuestionCubit>().updateQuestion(
      lessonId: _question.lessonId,
      questionId: _question.questionId,
      questionText: _questionText.trim(),
      degree: int.tryParse(_degreeText.trim()) ?? 0,
      choices: _choices
          .map((String choice) => choice.trim())
          .toList(growable: false),
      newImage: image,
      removeCurrentImage: _removeExistingImage,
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
