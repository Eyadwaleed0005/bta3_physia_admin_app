import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditLessonFormFields extends StatefulWidget {
  const EditLessonFormFields({
    super.key,
    required this.initialTitle,
    required this.initialSubtitle,
    required this.initialYoutubeUrl,
    required this.enabled,
    required this.onTitleChanged,
    required this.onSubtitleChanged,
    required this.onYoutubeChanged,
  });

  final String initialTitle;
  final String initialSubtitle;
  final String initialYoutubeUrl;

  final bool enabled;

  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onSubtitleChanged;
  final ValueChanged<String> onYoutubeChanged;

  @override
  State<EditLessonFormFields> createState() => _EditLessonFormFieldsState();
}

class _EditLessonFormFieldsState extends State<EditLessonFormFields> {
  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _youtubeController;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.initialTitle);
    _subtitleController = TextEditingController(text: widget.initialSubtitle);
    _youtubeController = TextEditingController(text: widget.initialYoutubeUrl);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _youtubeController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomTextFormField(
          controller: _titleController,
          hintText: 'اسم الحصة',
          labelText: 'اسم الحصة',
          isRequired: true,
          enabled: widget.enabled,
          onChanged: widget.onTitleChanged,
          fillColor: ColorPalette.fieldFill,
          borderColor: ColorPalette.fieldBorder,
          focusedBorderColor: ColorPalette.teal200,
          textStyle: AppTextStyle.font14CreamRegularTajawal(),
          hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
          labelStyle: AppTextStyle.font13TextLightSemiBoldTajawal(),
          cursorColor: ColorPalette.accent,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 16.h,
          ),
        ),
        verticalSpace(14),
        CustomTextFormField(
          controller: _subtitleController,
          hintText: 'اكتب وصف الحصة',
          labelText: 'وصف الحصة',
          isRequired: true,
          enabled: widget.enabled,
          maxLines: 3,
          onChanged: widget.onSubtitleChanged,
          fillColor: ColorPalette.fieldFill,
          borderColor: ColorPalette.fieldBorder,
          focusedBorderColor: ColorPalette.teal200,
          textStyle: AppTextStyle.font14CreamRegularTajawal(),
          hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
          labelStyle: AppTextStyle.font13TextLightSemiBoldTajawal(),
          cursorColor: ColorPalette.accent,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 16.h,
          ),
        ),
        verticalSpace(14),
        CustomTextFormField(
          controller: _youtubeController,
          hintText: 'https://...',
          labelText: 'رابط الفيديو',
          isRequired: true,
          enabled: widget.enabled,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.left,
          keyboardType: TextInputType.url,
          onChanged: widget.onYoutubeChanged,
          fillColor: ColorPalette.fieldFill,
          borderColor: ColorPalette.fieldBorder,
          focusedBorderColor: ColorPalette.teal200,
          textStyle: AppTextStyle.font14CreamRegularTajawal(),
          hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
          labelStyle: AppTextStyle.font13TextLightSemiBoldTajawal(),
          cursorColor: ColorPalette.accent,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 16.h,
          ),
        ),
        verticalSpace(6),
        Text(
          'رابط YouTube أساسي. تحقق من صلاحية الفيديو قبل نشر الحصة.',
          textAlign: TextAlign.start,
          style: AppTextStyle.font11TextMutedRegularTajawal(),
        ),
      ],
    );
  }
}
