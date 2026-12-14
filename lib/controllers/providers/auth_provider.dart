import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../utils/api_end_points.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';
import '../models/auth_models/login_model.dart';
import '../models/club_models/events_model.dart';
import '../models/dashboard_model.dart';

class AuthProvider with ChangeNotifier {
  final pref = AppConfig().preferences;

  // -------------------------------------------------------------------
  // DASHBOARD DATA
  // -------------------------------------------------------------------
  bool isDashboardLoading = false;
  List<Event> myEventsUpcomingList = [];
  List<Event> myEventsOngoingList = [];
  List<Event> myEventsCompletedList = [];
  List<Alerts> alertsList = [];
  List<Alerts> guideLinesList = [];
  List<Alerts> newsList = [];

  Future<void> fetchDashboard(BuildContext context) async {
    isDashboardLoading = true;
    notifyListeners();

    try {
      final data = await NetworkService.get(ApiEndpoints.dashboardApiUrl(),
          useToken: false);

      if (data["status"] == true) {
        final model = DashboardModel.fromJson(Map<String, dynamic>.from(data));
        myEventsUpcomingList = model.data?.myEvents?.upcoming ?? [];
        myEventsOngoingList = model.data?.myEvents?.ongoing ?? [];
        myEventsCompletedList = model.data?.myEvents?.completed ?? [];

        alertsList = model.data?.notifications?.alerts ?? [];
        guideLinesList = model.data?.notifications?.guidelines ?? [];
        newsList = model.data?.notifications?.news ?? [];
      } else {
        AppConfig().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    isDashboardLoading = false;
    notifyListeners();
  }

  // -------------------------------------------------------------------
  // LOGIN
  // -------------------------------------------------------------------
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;
  LoginModel? loginModel;

  /// Login Method
  Future<void> login(BuildContext context) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await NetworkService.post(
        ApiEndpoints.loginApiUrl(),
        {
          'email': emailController.text.trim(),
          'password': passwordController.text.trim(),
        },
        useToken: false,
      );
      // Check API status
      if (response['status'] == true) {
        loginModel = LoginModel.fromJson(response);

        final token = loginModel?.data?.token;

        if (token != null && token.isNotEmpty) {
          /// ---- SAVE LOGIN STATUS ---- ///
          await pref?.setBool(AppConfig.isLogin, true);
          await pref?.setString(AppConfig.isToken, token);

          /// ---- SAVE USER DATA ---- ///
          final userData = loginModel?.data?.userDetails;
          if (userData != null) {
            await pref?.setString(
                AppConfig.isUser, jsonEncode(userData.toJson()));
          }

          isLoading = false;
          notifyListeners();

          /// ---- NAVIGATE ---- ///
          if (context.mounted) {
            context.go('/my-events/ongoing');
          }
          return;
        }
      }

      // If reached here = login failed
      isLoading = false;
      notifyListeners();
      AppConfig().showSnackBar(
        context,
        response['message'] ?? "Login failed.",
        isError: true,
      );
    } catch (e) {
      isLoading = false;
      notifyListeners();
      AppConfig().showSnackBar(
        context,
        "Something went wrong! $e",
        isError: true,
      );
    }
  }

  /// Check Login Status on App Launch
  Future<void> checkLoginStatus(BuildContext context) async {
    final bool isLoggedIn = pref?.getBool(AppConfig.isLogin) ?? false;

    if (!context.mounted) return;

    if (isLoggedIn) {
      context.go('/my-events/ongoing');
    } else {
      context.go('/dash');
    }
  }

  /// Logout and clear preferences
  Future<void> logout(BuildContext context) async {
    await pref?.clear();
    clearForm();
    isLoading = false;
    notifyListeners();
    if (context.mounted) {
      context.go('/dash');
    }
  }

  /// Clear the form inputs
  void clearForm() {
    emailController.clear();
    passwordController.clear();
    notifyListeners();
  }

  /// Dispose controllers
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
