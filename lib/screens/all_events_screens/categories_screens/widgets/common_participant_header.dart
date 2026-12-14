import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../../utils/constants.dart';
import '../../../../utils/opacity_to_alpha.dart';
import '../../../../utils/responsive_helper.dart';

class CommonParticipantHeader extends StatelessWidget
    implements PreferredSizeWidget {
  final String eventName;
  final String categoryName;
  final String ageGroupName;

  /// Back action comes from the screen using this common header.
  final VoidCallback onBack;

  /// Optional action widgets.
  /// Keep these here because Participant screen needs them,
  /// while other screens may not.
  final List<Widget> actions;

  const CommonParticipantHeader({
    super.key,
    required this.eventName,
    required this.categoryName,
    required this.ageGroupName,
    required this.onBack,
    this.actions = const [],
  });

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);

    final bool isMobile = responsive.isMobile;
    final bool isTablet = responsive.isTablet;

    final double headerHeight = isMobile
        ? 76
        : isTablet
        ? 78
        : 82;

    return PreferredSize(
      preferredSize: Size.fromHeight(headerHeight),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile
              ? 3.w
              : isTablet
              ? 2.w
              : 1.2.w,
          vertical: isMobile ? 1.5.h : 1.2.h,
        ),
        decoration: BoxDecoration(
          color: gWhiteColor,
          border: Border(
            bottom: BorderSide(
              color: kLineColor.withAlpha(
                AlphaHelper.fromOpacity(0.25),
              ),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: cavaLinkPrimaryButtonColor.withAlpha(
                AlphaHelper.fromOpacity(0.06),
              ),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // =====================================================
            // BACK BUTTON
            // =====================================================

            Material(
              color: Colors.transparent,
              child: InkWell(
                mouseCursor: SystemMouseCursors.click,
                borderRadius: BorderRadius.circular(8),
                onTap: onBack,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: borderColor.withAlpha(
                        AlphaHelper.fromOpacity(0.7),
                      ),
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: isMobile ? 14 : 16,
                    color: gBlackColor,
                  ),
                ),
              ),
            ),

            SizedBox(
              width: isMobile ? 2.5.w : 1.w,
            ),

            // =====================================================
            // EVENT / CATEGORY / AGE GROUP
            // =====================================================

            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // EVENT NAME
                  Text(
                    eventName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontBold,
                      fontSize: isMobile
                          ? fontSize12
                          : isTablet
                          ? fontSize13
                          : fontSize14,
                      color: cavaLinkPrimaryColor,
                    ),
                  ),

                  SizedBox(
                    height: 0.4.h,
                  ),

                  // CATEGORY
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          categoryName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: fontMedium,
                            fontSize: isMobile
                                ? fontSize10
                                : fontSize11,
                            color: gBlackColor,
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      // DOT
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: cavaLinkAccentColor,
                        ),
                      ),

                      const SizedBox(width: 6),

                      // AGE GROUP
                      Flexible(
                        child: Text(
                          ageGroupName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: fontBook,
                            fontSize: isMobile
                                ? fontSize09
                                : fontSize10,
                            color: gHintTextColor,
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      // DOT
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: cavaLinkAccentColor,
                        ),
                      ),

                      const SizedBox(width: 6),

                      // PARTICIPANTS
                      Flexible(
                        child: Text(
                          "Participants",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: fontBook,
                            fontSize: isMobile
                                ? fontSize09
                                : fontSize10,
                            color: gHintTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // =====================================================
            // SCREEN-SPECIFIC ACTIONS
            // =====================================================

            if (actions.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: actions,
              ),
          ],
        ),
      ),
    );
  }
}