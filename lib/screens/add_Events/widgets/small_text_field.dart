import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';

class SmallTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final String? Function(String?)? validator;

  const SmallTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: gHintTextColor,
              fontFamily: fontMedium,
              fontSize: fontSize10,
            ),
            children: [
              const TextSpan(
                text: ' *',
                style: TextStyle(color: gSecondaryColor),
              )
            ],
          ),
        ),
        SizedBox(height: 1.h),
        CustomTextField(
          controller: controller,
          hintText: hint,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
          borderType: TextFieldBorderType.full,
          validator: validator ??
                  (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your $hint'; // corrected string interpolation
                }
                return null;
              },
        ),
      ],
    );
  }
}
