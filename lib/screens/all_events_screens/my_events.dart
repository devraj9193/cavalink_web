import 'package:cavalink_web/controllers/providers/fence_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/loading_indicator.dart';
import 'event_list_page.dart';

class MyEvents extends StatefulWidget {
  final UserDetails? userDetails;
  final bool isAllEvents;
  final int initialIndex;

  const MyEvents(
      {super.key,
      this.userDetails,
      this.isAllEvents = false,
      this.initialIndex = 0});

  @override
  State<MyEvents> createState() => _MyEventsState();
}

class _MyEventsState extends State<MyEvents>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  int? _lastRouteIndex;

  @override
  void initState() {
    super.initState();
    final int safeInitialIndex = widget.initialIndex.clamp(0, 2);
    tabController =
        TabController(length: 3, vsync: this, initialIndex: safeInitialIndex);
    _lastRouteIndex = safeInitialIndex;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = Provider.of<FenceProvider>(context, listen: false);
      provider.fetchEvents(context, widget.userDetails?.clubId ?? 0);
    });
    tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (!mounted) return;

    setState(() {});

    if (tabController.indexIsChanging) {
      return;
    }

    final int index = tabController.index;

    if (_lastRouteIndex == index) {
      return;
    }

    _lastRouteIndex = index;
    _updateRoute(index);
  }

  void _updateRoute(int index) {
    const List<String> tabs = ['ongoing', 'upcoming', 'completed'];

    if (index < 0 || index >= tabs.length) {
      return;
    }

    final String tabName = tabs[index];

    final String route =
        widget.isAllEvents ? '/all-events/$tabName' : '/my-events/$tabName';

    if (GoRouterState.of(context).uri.toString() == route) {
      return;
    }

    context.go(route);
  }

  @override
  void dispose() {
    tabController.removeListener(_onTabChanged);
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FenceProvider>(context);

    return provider.isEventsLoading
        ? const LoadingIndicator()
        : Column(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: kLineColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
                      width: 2,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(width: 1.w),
                    _buildCustomTab("Ongoing", 0),
                    _buildCustomTab("Upcoming", 1),
                    _buildCustomTab("Completed", 2),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: tabController,
                  children: [
                    EventListPage(
                      events: widget.isAllEvents
                          ? provider.otherOngoing
                          : provider.myOngoing,
                      userDetails: widget.userDetails,
                      backRoute: widget.isAllEvents
                          ? '/all-events/ongoing'
                          : '/my-events/ongoing',
                    ),
                    EventListPage(
                      events: widget.isAllEvents
                          ? provider.otherUpcoming
                          : provider.myUpcoming,
                      userDetails: widget.userDetails,
                      backRoute: widget.isAllEvents
                          ? '/all-events/upcoming'
                          : '/my-events/upcoming',
                    ),
                    EventListPage(
                      events: widget.isAllEvents
                          ? provider.otherCompleted
                          : provider.myCompleted,
                      userDetails: widget.userDetails,
                      backRoute: widget.isAllEvents
                          ? '/all-events/completed'
                          : '/my-events/completed',
                    ),
                  ],
                ),
              ),
            ],
          );
  }

  Widget _buildCustomTab(String text, int index) {
    final bool isSelected = tabController.index == index;

    return _HoverTab(
      text: text,
      isSelected: isSelected,
      onTap: () {
        tabController.animateTo(index);
      },
    );
  }
}

class _HoverTab extends StatefulWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const _HoverTab(
      {required this.text, required this.isSelected, required this.onTap});

  @override
  State<_HoverTab> createState() => _HoverTabState();
}

class _HoverTabState extends State<_HoverTab> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool showHover = isHovered && !widget.isSelected;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          isHovered = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? cavaLinkPrimaryButtonColor
                : showHover
                    ? mainColor.withAlpha(AlphaHelper.fromOpacity(0.12))
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            widget.text,
            style: TextStyle(
              fontFamily: widget.isSelected ? fontMedium : fontBook,
              fontSize: widget.isSelected ? fontSize13 : fontSize11,
              color: widget.isSelected ? gWhiteColor : gHintTextColor,
            ),
          ),
        ),
      ),
    );
  }
}
