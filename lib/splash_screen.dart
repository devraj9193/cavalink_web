import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import 'controllers/providers/auth_provider.dart';
import 'utils/app_config.dart';
import 'utils/constants.dart';
import 'utils/responsive_helper.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  final pref = AppConfig().preferences!;

  late AnimationController _progressController;

  bool _loginChecked = false;

  @override
  void initState() {
    super.initState();

    _progressController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));

    _progressController.forward();

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_loginChecked) {
        _loginChecked = true;

        debugPrint('🔥 SPLASH SLIDER COMPLETED');

        if (mounted) {
          debugPrint('🔥 CALLING checkLoginStatus');

          Provider.of<AuthProvider>(context, listen: false)
              .checkLoginStatus(context);
        }
      }
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = ScreenSizeHelper(context);

    return Scaffold(
      backgroundColor: cavaLinkPrimaryColor,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo1.png',
                  width: _logoWidth(screen),
                  fit: BoxFit.contain,
                ),
                SizedBox(
                  height: _horseHeight(screen),
                  width: _horseWidth(screen),
                  child: Image.asset(
                    'assets/images/splash_horse.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
                SizedBox(height: _sliderTopSpacing(screen)),
                SizedBox(
                  width: _sliderWidth(screen),
                  height: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 4,
                          color: Colors.white.withValues(alpha: 0.40),
                        ),
                        AnimatedBuilder(
                          animation: _progressController,
                          builder: (context, child) {
                            return FractionallySizedBox(
                              widthFactor: _progressController.value,
                              alignment: Alignment.centerLeft,
                              child: Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: _textSpacing(screen)),
                Text(
                  'Connecting Riders, Stables\n'
                  'and Opportunities',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: fontMedium,
                    color: Colors.white,
                    fontSize: _textSize(screen),
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  double _logoWidth(ScreenSizeHelper screen) {
    if (screen.isMobile) {
      return 58.w;
    }

    if (screen.isTablet) {
      return 34.w;
    }

    if (screen.isLaptop) {
      return 300;
    }

    if (screen.isDesktop) {
      return 320;
    }

    if (screen.isLargeDesktop) {
      return 340;
    }

    return 360;
  }

  double _horseWidth(ScreenSizeHelper screen) {
    if (screen.isMobile) {
      return 72.w;
    }

    if (screen.isTablet) {
      return 42.w;
    }

    if (screen.isLaptop) {
      return 480;
    }

    if (screen.isDesktop) {
      return 520;
    }

    if (screen.isLargeDesktop) {
      return 560;
    }

    return 600;
  }

  double _horseHeight(ScreenSizeHelper screen) {
    if (screen.isMobile) {
      return 35.h;
    }

    if (screen.isTablet) {
      return 38.h;
    }

    if (screen.isLaptop) {
      return 42.h;
    }

    if (screen.isDesktop) {
      return 44.h;
    }

    if (screen.isLargeDesktop) {
      return 46.h;
    }

    return 48.h;
  }

  double _sliderWidth(ScreenSizeHelper screen) {
    if (screen.isMobile) {
      return 24.w;
    }

    if (screen.isTablet) {
      return 18.w;
    }

    return 110;
  }

  double _sliderTopSpacing(ScreenSizeHelper screen) {
    if (screen.isMobile) {
      return 1.h;
    }

    return 12;
  }

  double _textSpacing(ScreenSizeHelper screen) {
    if (screen.isMobile) {
      return 2.h;
    }

    return 18;
  }

  double _textSize(ScreenSizeHelper screen) {
    if (screen.isMobile) {
      return 11.dp;
    }

    if (screen.isTablet) {
      return 13.dp;
    }

    return 14.dp;
  }
}
