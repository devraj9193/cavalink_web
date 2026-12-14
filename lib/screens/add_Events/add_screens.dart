import 'package:cavalink_web/controllers/providers/add_event_provider.dart';
import 'package:cavalink_web/screens/add_Events/add_age_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/loading_indicator.dart';
import 'add_category.dart';
import 'add_fences.dart';

class AddScreen extends StatefulWidget {
  final UserDetails? userDetails;

  const AddScreen({super.key, this.userDetails});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = Provider.of<AddEventProvider>(context, listen: false);
      provider.fetchClubCategories(context, widget.userDetails?.clubId ?? 0);
      provider.fetchClubAgeGroups(context, widget.userDetails?.clubId ?? 0);
      provider.fetchClubFences(context, widget.userDetails?.clubId ?? 0);
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);

    final provider = Provider.of<AddEventProvider>(context);

    if (provider.isGetAgeGroupsLoading ||
        provider.isGetCategoriesLoading ||
        provider.isGetFencesLoading) {
      return const LoadingIndicator();
    }

    return responsive.isMobile || responsive.isTablet
        ? buildMobileView(provider, responsive)
        : buildWebView(provider, responsive);
  }

  // ============================================================
  // COMMON ANIMATION
  // ============================================================

  Widget _animatedSection({required Widget child, int delay = 0}) {
    return SmoothAnimatedWidget(delay: delay, child: child);
  }

  // ============================================================
  // WEB VIEW
  // ============================================================

  Widget buildWebView(AddEventProvider provider, ScreenSizeHelper responsive) {
    return Container(
      color: gBgColor,
      padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _animatedSection(
                delay: 40, child: AddCategory(userDetails: widget.userDetails)),
          ),
          SizedBox(width: 1.w),
          Expanded(
            child: _animatedSection(
                delay: 80, child: AddAgeGroup(userDetails: widget.userDetails)),
          ),
          SizedBox(width: 1.w),
          Expanded(
            child: _animatedSection(
                delay: 160, child: AddFences(userDetails: widget.userDetails)),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MOBILE VIEW
  // ============================================================

  Widget buildMobileView(
      AddEventProvider provider, ScreenSizeHelper responsive) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: gWhiteColor,
            border: Border(
              bottom: BorderSide(
                color: kLineColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
                width: 1,
              ),
            ),
          ),
          child: TabBar(
            controller: tabController,
            labelColor: gBlackColor,
            unselectedLabelColor: mainColor,
            tabAlignment: TabAlignment.start,
            labelStyle: TextStyle(fontFamily: fontMedium, fontSize: fontSize14),
            unselectedLabelStyle:
                TextStyle(fontFamily: fontBook, fontSize: fontSize12),
            indicatorColor: mainColor,
            dividerColor: Colors.transparent,
            isScrollable: true,
            tabs: const [
              Tab(text: "Categories"),
              Tab(text: "Age Groups"),
              Tab(text: "Age Fences"),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: gBgColor,
            padding: const EdgeInsets.all(8),
            child: TabBarView(
              controller: tabController,
              children: [
                _animatedSection(
                    child: AddCategory(userDetails: widget.userDetails)),
                _animatedSection(
                    child: AddAgeGroup(userDetails: widget.userDetails)),
                _animatedSection(
                    child: AddFences(userDetails: widget.userDetails)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ================================================================
// SMOOTH ANIMATION WIDGET
// ================================================================

class SmoothAnimatedWidget extends StatefulWidget {
  final Widget child;
  final int delay;

  const SmoothAnimatedWidget({super.key, required this.child, this.delay = 0});

  @override
  State<SmoothAnimatedWidget> createState() => SmoothAnimatedWidgetState();
}

class SmoothAnimatedWidgetState extends State<SmoothAnimatedWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  late Animation<double> fadeAnimation;
  late Animation<double> scaleAnimation;
  late Animation<Offset> slideAnimation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    fadeAnimation =
        CurvedAnimation(parent: controller, curve: Curves.easeOutCubic);

    scaleAnimation = Tween<double>(begin: 0.97, end: 1.0).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOutCubic),
    );

    slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.025), end: Offset.zero).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOutCubic),
    );

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    if (widget.delay > 0) {
      await Future.delayed(Duration(milliseconds: widget.delay));
    }

    if (!mounted) return;

    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fadeAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: ScaleTransition(scale: scaleAnimation, child: widget.child),
      ),
    );
  }
}
