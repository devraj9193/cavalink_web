import 'package:cavalink_web/widgets/common_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/button_widget.dart';

class CommonHeaderRow extends StatelessWidget {
  final String title;
  final VoidCallback? onAddPressed;
  final String? buttonText;
  final Widget child;

  const CommonHeaderRow({
    super.key,
    required this.title,
    this.onAddPressed,
    this.buttonText = "Add",
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);

    return Card(
      // elevation: 3,
      color: gWhiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: gHintTextColor
              .withAlpha(AlphaHelper.fromOpacity(0.3)), // border color
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: gBgColor,
              borderRadius: BorderRadius.only(
                  topRight: Radius.circular(8), topLeft: Radius.circular(8)),
            ),
            padding: EdgeInsets.only(
                left: responsive.isMobile || responsive.isTablet ? 3.w : 1.w,
                right: 1.w,
                top: 2.h,
                bottom: 2.h),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: fontSize13,
                        fontFamily: fontBold,
                        color: cavaLinkPrimaryColor,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                          right: responsive.isMobile || responsive.isTablet
                              ? 3.w
                              : 0),
                      child: ButtonWidget(
                        text: buttonText!,
                        onPressed: onAddPressed,
                        isLoading: false,
                        radius: 8,
                        color: cavaLinkAccentColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          CommonDivider(
            color: borderColor,
            verticalMargin: 0,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(
                    vertical: 2.h,
                    horizontal: responsive.isMobile || responsive.isTablet
                        ? 3.w
                        : 1.5.w),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
