import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../controllers/models/auth_models/login_model.dart';
import '../../../controllers/providers/auth_provider.dart';
import '../../../utils/app_config.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/button_widget.dart';

class LogoutScreen extends StatefulWidget {
  final UserDetails? userDetails;

  const LogoutScreen({
    super.key,
    this.userDetails,
  });

  @override
  State<LogoutScreen> createState() => _LogoutScreenState();
}

class _LogoutScreenState extends State<LogoutScreen> {
  final pref = AppConfig().preferences;

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Container(
      color: gBgColor,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(
                  0,
                  14 * (1 - value),
                ),
                child: Transform.scale(
                  scale: 0.96 + (0.04 * value),
                  child: child,
                ),
              ),
            );
          },
          child: Container(
            width: responsive.isMobile ? 90.w : 420,
            padding: EdgeInsets.symmetric(
              horizontal: responsive.isMobile ? 6.w : 35,
              vertical: 4.h,
            ),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: cavaLinkAccentColor.withAlpha(
                  AlphaHelper.fromOpacity(0.15),
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: cavaLinkPrimaryButtonColor.withAlpha(
                    AlphaHelper.fromOpacity(0.08),
                  ),
                  blurRadius: 30,
                  spreadRadius: 2,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ==========================
                // LOGO
                // ==========================
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.90, end: 1.0),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (context, scale, child) {
                    final opacity =
                    ((scale - 0.90) / 0.10).clamp(0.0, 1.0);

                    return Opacity(
                      opacity: opacity,
                      child: Transform.scale(
                        scale: scale,
                        child: child,
                      ),
                    );
                  },
                  child: Image.asset(
                    "assets/images/logo1.png",
                    height: 10.h,
                  ),
                ),

                SizedBox(height: 3.h),

                // ==========================
                // GREETING
                // ==========================
                Text(
                  'Hi ${widget.userDetails?.name ?? ''} 👋',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: fontSize16,
                    fontFamily: fontBold,
                    color: cavaLinkPrimaryColor,
                  ),
                ),

                SizedBox(height: 1.h),

                // ==========================
                // MESSAGE
                // ==========================
                Text(
                  'Are you sure you want to log out from My App?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: fontSize11,
                    fontFamily: fontBook,
                    color: gHintTextColor,
                  ),
                ),

                SizedBox(height: 3.h),

                // ==========================
                // LOGOUT ICON
                // ==========================
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          8 * (1 - value),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cavaLinkAccentColor.withAlpha(
                        AlphaHelper.fromOpacity(0.08),
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: cavaLinkAccentColor.withAlpha(
                          AlphaHelper.fromOpacity(0.12),
                        ),
                      ),
                    ),
                    child: Icon(
                      Icons.logout_rounded,
                      color: cavaLinkAccentColor,
                      size: 26,
                    ),
                  ),
                ),

                SizedBox(height: 3.h),

                // ==========================
                // BUTTONS
                // ==========================
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          8 * (1 - value),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: ButtonWidget(
                          text: "No",
                          onPressed: () {
                            context.go('/my-events/ongoing');
                          },
                          color: gBgColor,
                          borderClr: borderColor,
                          textColor: gBlackColor,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: ButtonWidget(
                          text: "Yes",
                          onPressed: () {
                            Provider.of<AuthProvider>(
                              context,
                              listen: false,
                            ).logout(context);
                          },
                          color: cavaLinkAccentColor,
                        ),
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