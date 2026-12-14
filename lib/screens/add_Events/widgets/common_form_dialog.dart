import 'package:cavalink_web/widgets/common_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/button_widget.dart';

Future<void> showCommonFormDialog({
  required BuildContext context,
  required String title,
  required GlobalKey<FormState> formKey,
  required bool isLoading,
  required Future<void> Function(BuildContext context) onSubmit,
  required List<Widget> formFields,
}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: gBlackColor.withAlpha(115),
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, __, ___) {
      return const SizedBox.shrink();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curvedAnimation =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);

      return FadeTransition(
        opacity: curvedAnimation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: ScaleTransition(
            scale:
                Tween<double>(begin: 0.97, end: 1.0).animate(curvedAnimation),
            child: CommonFormDialog(
              title: title,
              formKey: formKey,
              isLoading: isLoading,
              onSubmit: onSubmit,
              formFields: formFields,
            ),
          ),
        ),
      );
    },
  );
}

class CommonFormDialog extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final bool isLoading;
  final Future<void> Function(BuildContext context)? onSubmit;
  final List<Widget> formFields;

  const CommonFormDialog({
    super.key,
    required this.title,
    required this.formKey,
    required this.isLoading,
    required this.onSubmit,
    required this.formFields,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);

    return Material(
      color: Colors.transparent,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: responsive.isMobile || responsive.isTablet ? 90.w : 35.w,
          constraints: BoxConstraints(maxHeight: 85.h),
          // padding: EdgeInsets.all(responsive.isMobile || responsive.isTablet ? 5.w : 24),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  cavaLinkAccentColor.withAlpha(AlphaHelper.fromOpacity(0.15)),
            ),
            boxShadow: [
              BoxShadow(
                color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.12)),
                blurRadius: 30,
                spreadRadius: 2,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: cavaLinkAccentColor.withAlpha(
                            AlphaHelper.fromOpacity(0.10),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.add_circle_outline_rounded,
                          color: cavaLinkAccentColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            color: gBlackColor,
                            fontSize: fontSize15,
                            fontFamily: fontMedium,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: "Close",
                        onPressed:
                            isLoading ? null : () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: gHintTextColor,
                        ),
                      ),
                    ],
                  ),
                ),

                CommonDivider(verticalMargin: 0,color: borderColor,),
                SizedBox(height: 2.h),
                // FORM FIELDS
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: formFields,
                    ),
                  ),
                ),

                SizedBox(height: 4.h),

                CommonDivider(verticalMargin: 0,color: borderColor,),
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ButtonWidget(
                        text: "Cancel",
                        onPressed: isLoading
                            ? null
                            : () => Navigator.of(context).pop(),
                        color: gBgColor,
                        borderClr: borderColor,
                        textColor: gBlackColor,
                      ),
                      SizedBox(width: 1.w),
                      ButtonWidget(
                        text: "Add",
                        onPressed: isLoading
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) {
                                  return;
                                }

                                await onSubmit?.call(context);
                              },
                        color: cavaLinkAccentColor,
                        isLoading: isLoading,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
