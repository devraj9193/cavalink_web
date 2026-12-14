import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:sidebarx/sidebarx.dart';

import '../../utils/constants.dart';
import '../controllers/models/auth_models/login_model.dart';
import '../utils/app_config.dart';
import '../utils/opacity_to_alpha.dart';
import '../utils/responsive_helper.dart';
import '../widgets/app_bar_widgets/dashboard_app_bar.dart';
import '../widgets/common_divider.dart';
import 'add_Events/add_event_screen.dart';
import 'add_Events/add_horse_rider_screen.dart';
import 'add_Events/add_screens.dart';
import 'all_events_screens/my_events.dart';
import 'profile_screens/logout_screens/logout_screen.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  final int? tapIndex;

  const HomeScreen({super.key, this.initialIndex = 0, this.tapIndex});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SidebarXController? _controller;
  final _key = GlobalKey<ScaffoldState>();
  UserDetails? userDetails;
  final pref = AppConfig().preferences;

  @override
  void initState() {
    super.initState();
    loadUser();
    _controller =
        SidebarXController(selectedIndex: widget.initialIndex, extended: false);
    _controller!.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> loadUser() async {
    final prefs = pref;
    final userString = prefs?.getString(AppConfig.isUser);
    if (userString == null) return;
    try {
      final Map<String, dynamic> userMap =
          jsonDecode(userString) as Map<String, dynamic>;
      userDetails = UserDetails.fromJson(userMap);
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint("User parse error: $e");
    }
  }

  final List<String> dashboardTitles = [
    'My Events',
    'All Events',
    'Add Category / Age Group',
    'Add Rider/ Horse',
    'Add Event',
    'Logout',
  ];

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return MyEvents(
            userDetails: userDetails, initialIndex: widget.tapIndex ?? 0);
      case 1:
        return MyEvents(
            userDetails: userDetails,
            isAllEvents: true,
            initialIndex: widget.tapIndex ?? 0);
      case 2:
        return AddScreen(userDetails: userDetails);
      case 3:
        return AddHorseRiderScreen(userDetails: userDetails);
      case 4:
        return AddEventScreen(userDetails: userDetails);
      case 5:
        return LogoutScreen(userDetails: userDetails);
      default:
        return MyEvents(userDetails: userDetails, initialIndex: 0);
    }
  }

  void _onSidebarItemSelected(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/my-events/ongoing');
        break;
      case 1:
        context.go('/all-events/ongoing');
        break;
      case 2:
        context.go('/add-category');
        break;
      case 3:
        context.go('/add-rider');
        break;
      case 4:
        context.go('/add-event');
        break;
      case 5:
        context.go('/logout');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      key: _key,
      backgroundColor: gWhiteColor,
      appBar: responsive.isMobile
          ? AppBar(
              backgroundColor: gWhiteColor,
              titleSpacing: 0,
              leading: InkWell(
                onTap: () {
                  _key.currentState?.openDrawer();
                },
                child: const Icon(Icons.menu),
              ),
              title: Text(
                dashboardTitles[_controller!.selectedIndex],
                style: TextStyle(
                  fontSize: fontSize15,
                  fontFamily: fontBold,
                  color: gBlackColor,
                ),
              ),
            )
          : null,
      drawer: responsive.isMobile
          ? ExampleSidebarX(
              titles: dashboardTitles,
              controller: _controller!,
              onItemSelected: () {
                Navigator.of(context).pop();
              },
              onNavigate: (index) {
                _onSidebarItemSelected(context, index);
              },
            )
          : null,
      body: responsive.isMobile
          ? Column(
              children: [
                Container(
                  color: gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
                  height: 1.5,
                  width: double.maxFinite,
                ),
                Expanded(
                  child: _buildPage(_controller!.selectedIndex),
                ),
              ],
            )
          : Row(
              children: [
                ExampleSidebarX(
                  controller: _controller!,
                  titles: dashboardTitles,
                  onNavigate: (index) {
                    _onSidebarItemSelected(context, index);
                  },
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: gWhiteColor,
                      border: Border(
                        left: BorderSide(
                          color: kLineColor
                              .withAlpha(AlphaHelper.fromOpacity(0.2)),
                          width: 2,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DashboardAppBar(
                          title: dashboardTitles[_controller!.selectedIndex],
                          isDrawer: true,
                          onDrawerTap: () {
                            _controller?.setExtended(!_controller!.extended);
                          },
                        ),
                        Expanded(
                          child: _buildPage(_controller!.selectedIndex),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class ExampleSidebarX extends StatelessWidget {
  final SidebarXController _controller;
  final VoidCallback? onItemSelected;
  final ValueChanged<int>? onNavigate;
  final List<String> titles;

  const ExampleSidebarX(
      {super.key,
      required SidebarXController controller,
      this.onItemSelected,
      this.onNavigate,
      required this.titles})
      : _controller = controller;

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);

    final mobileDesign = responsive.isMobile || responsive.isTablet;

    final List<IconData> icons = [
      Icons.event_note_outlined,
      Icons.dashboard_outlined,
      Icons.category_outlined,
      Icons.person_add_outlined,
      Icons.add_circle_outline,
      Icons.logout_outlined,
    ];

    return SidebarX(
      controller: _controller,
      theme: SidebarXTheme(
        itemMargin: EdgeInsets.symmetric(vertical: 0.h, horizontal: 1.w),
        selectedItemMargin:
            EdgeInsets.symmetric(vertical: 0.h, horizontal: 1.w),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(mobileDesign ? 8 : 0),
          boxShadow: mobileDesign
              ? [
                  BoxShadow(
                    color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.08)),
                    blurRadius: 12,
                    offset: const Offset(4, 4),
                  ),
                ]
              : [],
        ),
        hoverColor: gBgColor,
        textStyle: TextStyle(
          color: gBlackColor,
          fontSize: fontSize11,
          fontFamily: fontMedium,
          overflow: TextOverflow.ellipsis,
        ),
        selectedTextStyle: TextStyle(
          color: gWhiteColor,
          fontSize: fontSize13,
          fontFamily: fontBold,
          overflow: TextOverflow.ellipsis,
        ),
        hoverTextStyle: TextStyle(
          color: cavaLinkPrimaryButtonColor,
          fontSize: fontSize13,
          fontFamily: fontMedium,
          overflow: TextOverflow.ellipsis,
        ),
        itemTextPadding: EdgeInsets.only(left: 1.w),
        selectedItemTextPadding: EdgeInsets.only(left: 1.w),
        itemDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: gWhiteColor),
        ),
        selectedItemDecoration: BoxDecoration(
          color: cavaLinkPrimaryButtonColor,
          borderRadius: BorderRadius.circular(8),
        ),
        iconTheme: const IconThemeData(color: gBlackColor),
        selectedIconTheme: const IconThemeData(color: gWhiteColor),
      ),
      extendedTheme: SidebarXTheme(width: mobileDesign ? 50.w : 20.w),
      footerDivider: const CommonDivider(),
      headerBuilder: (context, extended) {
        return Padding(
          padding: EdgeInsets.only(top: 2.h, bottom: 3.h),
          child: Image.asset(
            extended ? 'assets/images/logo1.png' : 'assets/images/logo2.png',
            height: extended ? 6.h : 5.h,
          ),
        );
      },
      items: List.generate(
        titles.length,
        (index) {
          return SidebarXItem(
            iconBuilder: (isSelected, isHovered) {
              final color = isSelected
                  ? gWhiteColor
                  : isHovered
                      ? cavaLinkPrimaryButtonColor
                      : gBlackColor;
              Widget iconWidget = Icon(icons[index], color: color, size: 2.5.h);
              if (!_controller.extended) {
                iconWidget = Tooltip(message: titles[index], child: iconWidget);
              }

              return iconWidget;
            },
            label: titles[index],
            onTap: () {
              _controller.selectIndex(index);
              onNavigate?.call(index);
              onItemSelected?.call();
            },
          );
        },
      ),
    );
  }
}
