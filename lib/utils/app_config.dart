import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

class AppConfig {
  static AppConfig? instance;
  factory AppConfig() => instance ??= AppConfig._();
  AppConfig._();

  SharedPreferences? preferences;

  static const String isLogin = "is_login";
  static const String isToken = "is_token";

  ///user details
  static const String isUser = "is_user";
  static const String deviceToken = "deviceToken";

  static const String userId = "userId";
  static const String userName = "userName";
  static const String userEmail = "userEmail";
  static const String userMobile = "userMobile";
  static const String userAge = "userAge";
  static const String userAddress = "userAddress";
  static const String userSosNumber = "userSosNumber";

  static String networkErrorText =
      "No Internet. Please Check Your Network Connection";
  static String oopsMessage = "OOps ! Something went wrong.";

  showTopToast(BuildContext context, String message,
      {int? duration,
      bool? isError,
      SnackBarAction? action,
      double? bottomPadding}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: (isError == null || isError == false)
            ? cavaLinkErrorColor
            : cavaLinkPrimaryColor,
        content: Text(
          message,
          style: const TextStyle(color: gWhiteColor, fontSize: 16),
        ),
        margin: (bottomPadding != null)
            ? EdgeInsets.only(bottom: bottomPadding)
            : null,
        duration: Duration(seconds: duration ?? 3),
        action: action,
      ),
    );
  }

  OverlayEntry? _overlayEntry;
  void showSnackBar(BuildContext context, String message,
      {bool isError = false}) {
    _overlayEntry?.remove();
    _overlayEntry = null;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 40,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isError ? cavaLinkErrorColor : cavaLinkPrimaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              message,
              style: TextStyle(
                  color: gWhiteColor,
                  fontSize: fontSize12,
                  fontFamily: fontMedium),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);

    Future.delayed(const Duration(seconds: 3)).then((_) {
      _overlayEntry?.remove();
      _overlayEntry = null;
    });
  }

  showSheet(BuildContext context, Widget viewWidget,
      {double? bottomSheetHeight, bool isDismissible = false}) {
    return showModalBottomSheet(
        isScrollControlled: true,
        isDismissible: isDismissible,
        enableDrag: false,
        context: context,
        backgroundColor: Colors.transparent,
        // shape: const RoundedRectangleBorder(
        //   borderRadius: BorderRadius.vertical(
        //     top: Radius.circular(30),
        //   ),
        // ),
        builder: (BuildContext context) {
          return AnimatedPadding(
            padding: MediaQuery.of(context).viewInsets,
            // EdgeInsets. only(bottom: MediaQuery.of(context).viewInsets),
            duration: const Duration(milliseconds: 100),
            child: Container(
              decoration: BoxDecoration(
                color: gWhiteColor,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              height: bottomSheetHeight ?? 40.h,
              child: viewWidget,
            ),
          );
        });
  }
}
