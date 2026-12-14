import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'controllers/models/club_models/events_model.dart';
import 'controllers/models/dashboard_model.dart';
import 'controllers/providers/auth_provider.dart';
import 'utils/app_config.dart';
import 'utils/constants.dart';
import 'utils/opacity_to_alpha.dart';
import 'utils/responsive_helper.dart';
import 'widgets/button_widget.dart';
import 'widgets/exit_widget.dart';
import 'widgets/iamge_picker_widget/thumbnail_view.dart';
import 'widgets/loading_indicator.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AuthProvider>(context, listen: false);
      provider.fetchDashboard(context);
    });
  }

  Future<bool> _onWillPop() async {
    AppConfig().showSheet(context, const ExitWidget(),
        bottomSheetHeight: 45.h, isDismissible: true);
    return false;
  }

  void onClick() {
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = Provider.of<AuthProvider>(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _onWillPop();
        }
      },
      child: Scaffold(
        backgroundColor: responsive.isMobile ? gBgColor : bgColor,
        body: provider.isDashboardLoading
            ? const LoadingIndicator()
            : responsive.isMobile
                ? _buildMobileView(provider, responsive)
                : _buildWebView(provider, responsive),
      ),
    );
  }

  Widget _buildMobileView(AuthProvider provider, ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _animatedEntry(index: 0, child: buildHeader(responsive)),
          SizedBox(height: 1.h),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(bottom: 2.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _animatedEntry(
                    index: 1,
                    child: buildGroup("Upcoming", provider.myEventsUpcomingList,
                        Colors.blue, responsive),
                  ),
                  SizedBox(height: 1.h),
                  _animatedEntry(
                    index: 2,
                    child: buildGroup("Ongoing", provider.myEventsOngoingList,
                        Colors.orange, responsive),
                  ),
                  SizedBox(height: 1.h),
                  _animatedEntry(
                    index: 3,
                    child: buildGroup(
                        "Completed",
                        provider.myEventsCompletedList,
                        Colors.green,
                        responsive),
                  ),
                  SizedBox(height: 1.h),
                  _animatedEntry(
                    index: 4,
                    child: buildNewsSection(provider.newsList, responsive),
                  ),
                  SizedBox(height: 1.h),
                  _animatedEntry(
                    index: 5,
                    child: buildAlertsSection(provider.alertsList, responsive),
                  ),
                  SizedBox(height: 1.h),
                  _animatedEntry(
                    index: 6,
                    child: buildGuidelinesSection(
                        provider.guideLinesList, responsive),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebView(AuthProvider provider, ResponsiveHelper responsive) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 9,
          child: Container(
            margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 1.5.w),
            padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 1.5.h),
            decoration: buildBoxDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _animatedEntry(index: 0, child: buildHeader(responsive)),
                SizedBox(height: 1.h),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _animatedEntry(
                          index: 1,
                          child: buildGroup(
                              "Upcoming",
                              provider.myEventsUpcomingList,
                              Colors.blue,
                              responsive),
                        ),
                        SizedBox(height: 1.h),
                        _animatedEntry(
                          index: 2,
                          child: buildGroup(
                              "Ongoing",
                              provider.myEventsOngoingList,
                              Colors.orange,
                              responsive),
                        ),
                        SizedBox(height: 1.h),
                        _animatedEntry(
                          index: 3,
                          child: buildGroup(
                              "Completed",
                              provider.myEventsCompletedList,
                              Colors.green,
                              responsive),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 7,
          child: Container(
            margin: EdgeInsets.only(top: 2.h, bottom: 2.h, right: 1.5.w),
            padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
            decoration: buildBoxDecoration(),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  _animatedEntry(
                    index: 4,
                    child: buildNewsSection(provider.newsList, responsive),
                  ),
                  SizedBox(height: 1.h),
                  _animatedEntry(
                    index: 5,
                    child: buildAlertsSection(provider.alertsList, responsive),
                  ),
                  SizedBox(height: 1.h),
                  _animatedEntry(
                    index: 6,
                    child: buildGuidelinesSection(
                        provider.guideLinesList, responsive),
                  ),
                  SizedBox(height: 1.h),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _animatedEntry({required Widget child, required int index}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Widget buildHeader(ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.only(
        left: responsive.isMobile ? 2.w : 0,
        right: responsive.isMobile ? 2.w : 0,
        top: responsive.isMobile ? 2.h : 0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Image.asset(
              "assets/images/logo1.png",
              height: responsive.isMobile ? 5.h : 6.h,
              alignment: Alignment.centerLeft,
            ),
          ),
          ButtonWidget(onPressed: onClick, text: "Login / Sign Up"),
        ],
      ),
    );
  }

  Widget buildGroup(String title, List<Event> list, Color color,
      ResponsiveHelper responsive) {
    if (list.isEmpty) {
      return const SizedBox.shrink();
    }

    final limitedList = list.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 0.5.w, bottom: 2.h),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              SizedBox(width: 0.8.w),
              Text(
                title,
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: responsive.isMobile ? fontSize12 : fontSize13,
                  color: cavaLinkPrimaryColor,
                ),
              ),
              SizedBox(width: 0.7.w),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withAlpha(AlphaHelper.fromOpacity(0.12)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${list.length}',
                  style: TextStyle(
                    fontFamily: fontMedium,
                    fontSize: fontSize09,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...List.generate(
          limitedList.length,
          (index) {
            return TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: Duration(milliseconds: 350 + (index * 100)),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 12 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: eventCard(limitedList[index], color, responsive),
            );
          },
        ),
      ],
    );
  }

  Widget eventCard(Event e, Color color, ResponsiveHelper responsive) {
    return _DashboardEventCard(
        event: e, color: color, responsive: responsive, onTap: onClick);
  }

  Widget buildNewsSection(List<Alerts> list, ResponsiveHelper responsive) {
    return buildBlock(
      responsive,
      title: "News",
      color: Colors.blue,
      icon: Icons.newspaper_rounded,
      items: list,
    );
  }

  Widget buildAlertsSection(List<Alerts> list, ResponsiveHelper responsive) {
    return buildBlock(
      responsive,
      title: "Alerts",
      color: Colors.red,
      icon: Icons.notifications_active_rounded,
      items: list,
    );
  }

  Widget buildGuidelinesSection(
      List<Alerts> list, ResponsiveHelper responsive) {
    return buildBlock(
      responsive,
      title: "Guidelines",
      color: Colors.green,
      icon: Icons.menu_book_rounded,
      items: list,
    );
  }

  Widget buildBlock(
    ResponsiveHelper responsive, {
    required String title,
    required Color color,
    required IconData icon,
    required List<Alerts> items,
  }) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(responsive.isMobile ? 3.w : 1.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withAlpha(AlphaHelper.fromOpacity(0.12)),
            color.withAlpha(AlphaHelper.fromOpacity(0.035)),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withAlpha(AlphaHelper.fromOpacity(0.12)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
               padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withAlpha(AlphaHelper.fromOpacity(0.14)),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 14),
              ),
              SizedBox(width: 0.8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: fontMedium,
                    fontSize: responsive.isMobile ? fontSize12 : fontSize13,
                    color: color,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withAlpha(AlphaHelper.fromOpacity(0.12)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${items.length}',
                  style: TextStyle(
                    fontFamily: fontMedium,
                    fontSize: fontSize09,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.5.h),
          for (var item in items) buildItem(item, responsive, color),
        ],
      ),
    );
  }

  Widget buildItem(Alerts data, ResponsiveHelper responsive, Color color) {
    return _DashboardInfoCard(data: data, color: color, responsive: responsive);
  }

  BoxDecoration buildBoxDecoration() {
    return BoxDecoration(
      color: gWhiteColor,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.06)),
      ),
      boxShadow: [
        BoxShadow(
          color: gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.08)),
          blurRadius: 15,
          spreadRadius: 1,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }
}

class _DashboardEventCard extends StatefulWidget {
  final Event event;
  final Color color;
  final ResponsiveHelper responsive;
  final VoidCallback onTap;

  const _DashboardEventCard({
    required this.event,
    required this.color,
    required this.responsive,
    required this.onTap,
  });

  @override
  State<_DashboardEventCard> createState() => _DashboardEventCardState();
}

class _DashboardEventCardState extends State<_DashboardEventCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final responsive = widget.responsive;
    final color = widget.color;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (!responsive.isMobile) {
          setState(() {
            isHovered = true;
          });
        }
      },
      onExit: (_) {
        if (!responsive.isMobile) {
          setState(() {
            isHovered = false;
          });
        }
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.only(bottom: 1.5.h),
          transform: Matrix4.identity()..translate(0.0, isHovered ? -3.0 : 0.0),
          padding: EdgeInsets.all(responsive.isMobile ? 2.5.w : 0.8.w),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: color
                  .withAlpha(AlphaHelper.fromOpacity(isHovered ? 0.35 : 0.12)),
            ),
            boxShadow: [
              BoxShadow(
                color: color.withAlpha(
                  AlphaHelper.fromOpacity(isHovered ? 0.16 : 0.06),
                ),
                blurRadius: isHovered ? 18 : 8,
                offset: Offset(0, isHovered ? 8 : 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withAlpha(AlphaHelper.fromOpacity(0.30)),
                      color.withAlpha(AlphaHelper.fromOpacity(0.06)),
                    ],
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Image.asset(
                    "assets/images/race1.jpg",
                    height: responsive.isMobile ? 8.h : 7.5.h,
                    width: responsive.isMobile ? 19.w : 5.w,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.event.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: fontSize12,
                        fontFamily: fontBold,
                        color: cavaLinkPrimaryColor,
                      ),
                    ),
                    SizedBox(height: 0.6.h),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          size: 12,
                          color: color,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            widget.event.eventStartDate ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: fontSize10,
                              fontFamily: fontMedium,
                              color: gHintTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 0.4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 12,
                          color: color,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            widget.event.location ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: fontSize10,
                              fontFamily: fontBook,
                              color: gHintTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // AnimatedContainer(
              //   duration: const Duration(
              //     milliseconds: 200,
              //   ),
              //   width: 32,
              //   height: 32,
              //   decoration: BoxDecoration(
              //     color: color.withAlpha(
              //       AlphaHelper.fromOpacity(
              //         isHovered ? 0.18 : 0.08,
              //       ),
              //     ),
              //     shape: BoxShape.circle,
              //   ),
              //   child: Icon(
              //     Icons.arrow_forward_ios_rounded,
              //     size: 13,
              //     color: color,
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardInfoCard extends StatefulWidget {
  final Alerts data;
  final Color color;
  final ResponsiveHelper responsive;

  const _DashboardInfoCard({
    required this.data,
    required this.color,
    required this.responsive,
  });

  @override
  State<_DashboardInfoCard> createState() => _DashboardInfoCardState();
}

class _DashboardInfoCardState extends State<_DashboardInfoCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final responsive = widget.responsive;
    final color = widget.color;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (!responsive.isMobile) {
          setState(() {
            isHovered = true;
          });
        }
      },
      onExit: (_) {
        if (!responsive.isMobile) {
          setState(() {
            isHovered = false;
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.all(responsive.isMobile ? 2.5.w : 10),
        transform: Matrix4.identity()..translate(0.0, isHovered ? -2.0 : 0.0),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color
                .withAlpha(AlphaHelper.fromOpacity(isHovered ? 0.25 : 0.08)),
          ),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(
                AlphaHelper.fromOpacity(isHovered ? 0.12 : 0.04),
              ),
              blurRadius: isHovered ? 12 : 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // THUMBNAIL
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                color: color.withAlpha(AlphaHelper.fromOpacity(0.10)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: ThumbnailView(
                  context: context,
                  imageUrl: widget.data.thumbnail ?? '',
                  height: responsive.isMobile ? 8.h : 7.h,
                  width: responsive.isMobile ? 18.w : 5.w,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.data.title ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontSize12,
                      fontFamily: fontBold,
                      color: cavaLinkPrimaryColor,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    widget.data.comments ?? '',
                    maxLines: responsive.isMobile ? 4 : 5,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontSize10,
                      fontFamily: fontBook,
                      color: gHintTextColor,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
