import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../controllers/models/club_models/events_model.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/common_empty_state.dart';
import '../../widgets/date_formatter.dart';
import 'event_details_screen.dart';

class EventListPage extends StatefulWidget {
  final UserDetails? userDetails;
  final List<Event> events;
  final String backRoute;

  const EventListPage({
    super.key,
    required this.events,
    required this.backRoute,
    this.userDetails,
  });

  @override
  State<EventListPage> createState() => _EventListPageState();
}

class _EventListPageState extends State<EventListPage> {
  final List<String> horseImages = [
    'assets/images/race3.jpg',
    'assets/images/race4.jpg',
    'assets/images/race2.jpg',
    'assets/images/race5.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: gBgColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.events.isEmpty)
            const Expanded(
              child: CommonEmptyState(
                icon: Icons.event_available_rounded,
                title: "No Events Found",
                subText: "There are no events available at the moment.",
              ),
            )
          else
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 6 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 3.h),
                  itemCount: widget.events.length,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) {
                    final event = widget.events[index];
                    return _buildEventRow(event, index);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEventRow(Event event, int index) {
    final String eventImage = horseImages[index % horseImages.length];

    return _AnimatedEventCard(
      event: event,
      eventImage: eventImage,
      userDetails: widget.userDetails,
      backRoute: widget.backRoute,
    );
  }
}

class _AnimatedEventCard extends StatefulWidget {
  final Event event;
  final String eventImage;
  final UserDetails? userDetails;
  final String backRoute;
  const _AnimatedEventCard({
    required this.event,
    required this.eventImage,
    this.userDetails,
    required this.backRoute,
  });

  @override
  State<_AnimatedEventCard> createState() => _AnimatedEventCardState();
}

class _AnimatedEventCardState extends State<_AnimatedEventCard>
    with SingleTickerProviderStateMixin {
  bool isHovered = false;

  late AnimationController animationController;
  late Animation<double> fadeAnimation;
  late Animation<Offset> slideAnimation;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeOut,
    );

    slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    animationController.forward();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  void _openEvent() {
    context.push(
      '/category/${widget.event.id}',
      extra: {
        'event': widget.event,
        'userDetails': widget.userDetails,
        'backRoute': widget.backRoute,
      },
    );
    // NavigationHelper.push(
    //   context,
    //   CategoryScreen(
    //     event: widget.event,
    //     userDetails: widget.userDetails,
    //     backRoute: widget.backRoute,
    //   ),
    // );
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final responsive = ScreenSizeHelper(context);

    final bool isActive = event.status?.toLowerCase() == 'active';

    final bool isCompleted = event.status?.toLowerCase() == 'completed';

    final Color statusColor = isCompleted
        ? Colors.green
        : isActive
            ? Colors.green
            : cavaLinkAccentColor;

    return FadeTransition(
      opacity: fadeAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: MouseRegion(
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
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            transform: Matrix4.identity()
              ..translate(0.0, isHovered ? -3.0 : 0.0),
            child: GestureDetector(
              onTap: _openEvent,
              child: Card(
                elevation: isHovered ? 6 : 1,
                color: gWhiteColor,
                margin: EdgeInsets.only(bottom: 2.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: isHovered
                        ? cavaLinkAccentColor
                            .withAlpha(AlphaHelper.fromOpacity(0.35))
                        : gHintTextColor
                            .withAlpha(AlphaHelper.fromOpacity(0.1)),
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: isHovered ? 7 : 5,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                cavaLinkPrimaryButtonColor,
                                cavaLinkAccentColor,
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal:
                                    responsive.isMobile || responsive.isTablet
                                        ? 3.w
                                        : 1.5.w,
                                vertical: 2.h),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ==========================
                                // LEFT CONTENT
                                // ==========================
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // STATUS
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 9, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: statusColor.withAlpha(
                                                  AlphaHelper.fromOpacity(
                                                      0.10)),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                color: statusColor.withAlpha(
                                                    AlphaHelper.fromOpacity(
                                                        0.25)),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  width: 6,
                                                  height: 6,
                                                  decoration: BoxDecoration(
                                                    color: statusColor,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  event.status?.toUpperCase() ??
                                                      "EVENT",
                                                  style: TextStyle(
                                                    color: statusColor,
                                                    fontFamily: fontBold,
                                                    fontSize: fontSize08,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (event.categories != null &&
                                              event.categories!.isNotEmpty) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4),
                                              decoration: BoxDecoration(
                                                color: cavaLinkAccentColor,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                "${event.categories!.length} Categories",
                                                style: TextStyle(
                                                  color: gWhiteColor,
                                                  fontFamily: fontMedium,
                                                  fontSize: fontSize08,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),

                                      SizedBox(height: 1.5.h),

                                      // EVENT NAME
                                      Text(
                                        event.name ?? '',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: gBlackColor,
                                          fontSize: fontSize14,
                                          fontFamily: fontBold,
                                        ),
                                      ),

                                      if (event.clubName != null &&
                                          event.clubName!.isNotEmpty) ...[
                                        SizedBox(height: 0.4.h),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.shield_outlined,
                                              size: 15,
                                              color: cavaLinkAccentColor,
                                            ),
                                            const SizedBox(width: 5),
                                            Expanded(
                                              child: Text(
                                                event.clubName!,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: cavaLinkPrimaryColor,
                                                  fontSize: fontSize12,
                                                  fontFamily: fontMedium,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],

                                      SizedBox(height: 0.8.h),

                                      // LOCATION
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.location_on_outlined,
                                            color: cavaLinkAccentColor,
                                            size: responsive.isMobile
                                                ? 2.h
                                                : 2.3.h,
                                          ),
                                          SizedBox(
                                            width: responsive.isMobile
                                                ? 1.w
                                                : 0.5.w,
                                          ),
                                          Expanded(
                                            child: Text(
                                              event.location ?? '',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: cavaLinkPrimaryColor,
                                                fontSize: fontSize11,
                                                fontFamily: fontMedium,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      SizedBox(height: 0.8.h),

                                      // DATE
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.event_outlined,
                                            color: cavaLinkAccentColor,
                                            size: responsive.isMobile
                                                ? 2.h
                                                : 2.3.h,
                                          ),
                                          SizedBox(
                                            width: responsive.isMobile
                                                ? 1.w
                                                : 0.5.w,
                                          ),
                                          Expanded(
                                            child: Text(
                                              DateFormatter.toReadableDate(
                                                event.eventStartDate ?? '',
                                              ),
                                              style: TextStyle(
                                                color: cavaLinkPrimaryColor,
                                                fontSize: fontSize11,
                                                fontFamily: fontBook,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      SizedBox(
                                        height: responsive.isMobile ? 3.h : 4.h,
                                      ),

                                      // VIEW BUTTON
                                      ButtonWidget(
                                        text: "View Details",
                                        onPressed: () {
                                          NavigationHelper.push(
                                            context,
                                            EventDetailsScreen(
                                              event: event,
                                              userDetails: widget.userDetails,
                                              backRoute: widget.backRoute,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),

                                SizedBox(
                                  width: responsive.isMobile ? 2.w : 1.w,
                                ),

                                // ==========================
                                // EVENT IMAGE
                                // ==========================
                                GestureDetector(
                                  onTap: _openEvent,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Stack(
                                      children: [
                                        Image(
                                          image: AssetImage(widget.eventImage),
                                          height:
                                              responsive.isMobile ? 18.h : 20.h,
                                          width:
                                              responsive.isMobile ? 25.w : 15.w,
                                          fit: BoxFit.cover,
                                        ),
                                        // ThumbnailView(
                                        //   context: context,
                                        //   imageUrl: widget.eventImage,
                                        //   enablePreview: false,
                                        //   height:
                                        //   responsive.isMobile ? 18.h : 20.h,
                                        //   width:
                                        //   responsive.isMobile ? 25.w : 15.w,
                                        //   fit: BoxFit.cover,
                                        // ),

                                        // IMAGE GRADIENT
                                        Positioned(
                                          left: 0,
                                          right: 0,
                                          bottom: 0,
                                          height: 45,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.bottomCenter,
                                                end: Alignment.topCenter,
                                                colors: [
                                                  Colors.black.withAlpha(
                                                    AlphaHelper.fromOpacity(
                                                      0.45,
                                                    ),
                                                  ),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),

                                        Positioned(
                                          right: 8,
                                          top: 8,
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: gWhiteColor.withAlpha(
                                                AlphaHelper.fromOpacity(
                                                  0.9,
                                                ),
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 15,
                                              color: cavaLinkPrimaryButtonColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
