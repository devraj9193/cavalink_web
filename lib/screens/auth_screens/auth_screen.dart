import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../controllers/providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formKey = GlobalKey<FormState>();

  bool passwordVisible = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuthProvider>();
    final responsive = ScreenSizeHelper(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        body: SafeArea(
          child: Stack(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: responsive.isMobile
                                ? 5.w
                                : responsive.isTablet
                                    ? 12.w
                                    : 2.w,
                            right: responsive.isMobile
                                ? 5.w
                                : responsive.isTablet
                                    ? 12.w
                                    : 2.w,
                            top: 8.h,
                            bottom: responsive.isMobile ? 4.h : 5.h,
                          ),
                          child: _buildAnimatedLoginCard(provider, responsive),
                        ),
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    mouseCursor: SystemMouseCursors.click,
                    borderRadius: BorderRadius.circular(30),
                    onTap: () {
                      debugPrint("Going Back To Dash");
                      context.go('/dash');
                    },
                    child: Container(
                     padding: EdgeInsets.all(6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: gWhiteColor,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: gBlackColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedLoginCard(
      AuthProvider provider, ScreenSizeHelper responsive) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: Transform.scale(
              scale: 0.97 + (0.03 * value),
              child: child,
            ),
          ),
        );
      },
      child: Container(
        width: responsive.isMobile
            ? double.infinity
            : responsive.isTablet
                ? 520
                : 440,
        padding: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 6.w : 35,
          vertical: responsive.isMobile ? 4.h : 35,
        ),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: cavaLinkAccentColor.withAlpha(AlphaHelper.fromOpacity(0.15)),
          ),
          boxShadow: [
            BoxShadow(
              color: cavaLinkPrimaryButtonColor
                  .withAlpha(AlphaHelper.fromOpacity(0.08)),
              blurRadius: 30,
              spreadRadius: 2,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAnimatedLogo(),
            SizedBox(height: 3.h),
            _buildTitle(),
            SizedBox(height: 4.h),
            _buildForm(provider, responsive),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedLogo() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.85, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Image.asset("assets/images/logo1.png", height: 8.h),
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        Text(
          "Welcome Back 👋",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: fontSize18,
            fontFamily: fontBold,
            color: cavaLinkPrimaryColor,
          ),
        ),
        SizedBox(height: 0.8.h),
        Text(
          "Sign in to continue to Cavalink",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: fontSize11,
            fontFamily: fontBook,
            color: gHintTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildForm(AuthProvider provider, ScreenSizeHelper responsive) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel("Email", Icons.person_outline_rounded),
          CustomTextField(
            controller: provider.emailController,
            hintText: "Enter your Email",
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            borderType: TextFieldBorderType.full,
            prefixIcon: Icons.person_outline_rounded,
            suffixWidget: _usernameSuffix(provider),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your Email';
              }
              if (!RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$")
                  .hasMatch(value)) {
                return 'Please enter a valid Email';
              }
              return null;
            },
          ),
          SizedBox(height: 3.h),
          _fieldLabel("Password", Icons.lock_outline_rounded),
          CustomTextField(
            controller: provider.passwordController,
            hintText: "Enter your password",
            textInputAction: TextInputAction.done,
            obscureText: !passwordVisible,
            borderType: TextFieldBorderType.full,
            prefixIcon: Icons.lock_outline_rounded,
            suffixWidget: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                setState(() {
                  passwordVisible = !passwordVisible;
                });
              },
              child: Icon(
                passwordVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: passwordVisible ? cavaLinkAccentColor : gHintTextColor,
              ),
            ),
            onFieldSubmitted: (_) async {
              if (formKey.currentState!.validate()) {
                await provider.login(context);
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Please enter your password";
              }

              if (value.length < 6) {
                return "Password must be at least 6 characters";
              }

              return null;
            },
          ),
          SizedBox(height: 6.h),
          Center(
            child: SizedBox(
              width: double.infinity,
              child: ButtonWidget(
                text: "Login",
                isLoading: provider.isLoading,
                onPressed: provider.isLoading
                    ? null
                    : () async {
                        if (formKey.currentState!.validate()) {
                          await provider.login(context);
                        }
                      },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String title, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(left: 0.5.w, bottom: 1.h),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: cavaLinkAccentColor,
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontFamily: fontMedium,
              color: gBlackColor,
              fontSize: fontSize12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _usernameSuffix(AuthProvider provider) {
    final text = provider.emailController.text.trim();

    if (text.isEmpty) {
      return const SizedBox.shrink();
    }

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        provider.emailController.clear();
        setState(() {});
      },
      child: Icon(
        Icons.close_rounded,
        color: gHintTextColor,
        size: 18.dp,
      ),
    );
  }
}
