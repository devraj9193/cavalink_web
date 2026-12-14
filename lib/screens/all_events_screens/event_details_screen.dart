import 'package:carousel_slider/carousel_slider.dart';
import 'package:cavalink_web/utils/navigation_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../utils/constants.dart';
import '../../controllers/models/auth_models/login_model.dart';
import '../../controllers/models/club_models/categories_model.dart';
import '../../controllers/models/club_models/events_model.dart';
import '../../controllers/models/club_models/paricipants_model.dart';
import '../../controllers/providers/fence_providers.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/common_empty_state.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../widgets/loading_indicator.dart';

class EventDetailsScreen extends StatefulWidget {
  final UserDetails? userDetails;
  final Event event;
  final String backRoute;

  const EventDetailsScreen(
      {super.key,
      required this.event,
      this.userDetails,
      required this.backRoute});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen>
    with SingleTickerProviderStateMixin {
  final List<String> horseImages = [
    'assets/images/race3.jpg',
    'assets/images/race4.jpg',
    'assets/images/race2.jpg',
    'assets/images/race5.jpg',
  ];

  int currentImageIndex = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Provider.of<FenceProvider>(context, listen: false)
          .fetchCategories(context, widget.event.id ?? 0);
    });
  }

  PreferredSizeWidget buildCategoryHeader(
      FenceProvider provider, ResponsiveHelper responsive) {
    final bool isMobile = responsive.isMobile;
    final bool isTablet = responsive.isTablet;

    return PreferredSize(
      preferredSize: Size.fromHeight(responsive.isMobile ? 68 : 72),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
            horizontal: isMobile
                ? 3.w
                : isTablet
                    ? 2.w
                    : 1.2.w,
            vertical: isMobile ? 2.h : 1.5.h),
        decoration: BoxDecoration(
          color: gWhiteColor,
          border: Border(bottom: BorderSide(color: borderColor, width: 1)),
        ),
        child: Row(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                mouseCursor: SystemMouseCursors.click,
                borderRadius: BorderRadius.circular(8),
                onTap: () => NavigationHelper.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: borderColor
                            .withAlpha(AlphaHelper.fromOpacity(0.7))),
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: isMobile ? 14 : 16,
                    color: gBlackColor,
                  ),
                ),
              ),
            ),
            SizedBox(width: isMobile ? 2.5.w : 1.w),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.event.name?.trim().isNotEmpty == true
                        ? widget.event.name!
                        : "Event",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontBold,
                      fontSize: isMobile
                          ? fontSize13
                          : isTablet
                              ? fontSize14
                              : fontSize15,
                      color: cavaLinkPrimaryColor,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  if (widget.event.location?.trim().isNotEmpty == true)
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: isMobile ? 13 : 14,
                          color: cavaLinkAccentColor,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            widget.event.location!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: fontBook,
                              fontSize: isMobile ? fontSize09 : fontSize10,
                              color: gHintTextColor,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = Provider.of<FenceProvider>(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        appBar: buildCategoryHeader(provider, responsive),
        body: provider.isCategoriesLoading
            ? const LoadingIndicator()
            : _buildResponsiveBody(provider, responsive),
      ),
    );
  }

  Widget _buildResponsiveBody(
      FenceProvider provider, ResponsiveHelper responsive) {
    if (responsive.isMobile) {
      return _buildMobileBody(provider, responsive);
    }
    return _buildDesktopBody(provider, responsive);
  }

  Widget _buildMobileBody(FenceProvider provider, ResponsiveHelper responsive) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _animatedItem(
            index: 0,
            child: _buildResponsiveImage(responsive),
          ),
          SizedBox(height: 2.h),
          _animatedItem(
            index: 1,
            child: _buildMobileInfoCard(
              icon: Icons.calendar_month_rounded,
              title: "Time & Date",
              value: widget.event.eventStartDate ?? "",
              color: Colors.orange,
            ),
          ),
          SizedBox(height: 1.5.h),
          _animatedItem(
            index: 2,
            child: _buildMobileInfoCard(
              icon: Icons.location_on_rounded,
              title: "Location",
              value: widget.event.location ?? "",
              color: Colors.teal,
            ),
          ),
          SizedBox(height: 1.5.h),
          _animatedItem(
            index: 3,
            child: _buildAboutCard(),
          ),
          SizedBox(height: 2.h),
          _animatedItem(
            index: 4,
            child: _buildEventDetailImages(provider, responsive),
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildDesktopBody(
      FenceProvider provider, ResponsiveHelper responsive) {
    final bool isTablet = responsive.isTablet;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 2.w : 1.5.w, vertical: 2.h),
      child: Column(
        children: [
          _animatedItem(
            index: 0,
            child: _buildDesktopEventCard(responsive),
          ),
          SizedBox(height: 2.h),
          _animatedItem(
            index: 1,
            child: _buildEventDetailImages(provider, responsive),
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildDesktopEventCard(ResponsiveHelper responsive) {
    final bool isTablet = responsive.isTablet;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 1.5.w : 1.2.w),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: cavaLinkAccentColor.withAlpha(AlphaHelper.fromOpacity(0.12)),
        ),
        boxShadow: [
          BoxShadow(
            color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.06)),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: isTablet ? 3 : 4,
            child: _buildResponsiveImage(responsive),
          ),
          SizedBox(width: isTablet ? 2.w : 1.5.w),
          Expanded(
            flex: isTablet ? 5 : 4,
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 0.5.w : 0.8.w, vertical: 0.8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoSection(
                    icon: Icons.calendar_month_rounded,
                    title: "Time & Date",
                    value: widget.event.eventStartDate ?? "",
                    color: Colors.orange,
                    responsive: responsive,
                  ),
                  SizedBox(height: 2.h),
                  _buildInfoSection(
                    icon: Icons.location_on_rounded,
                    title: "Location",
                    value: widget.event.location ?? "",
                    color: Colors.teal,
                    responsive: responsive,
                  ),
                  SizedBox(height: 2.h),
                  _buildInfoSection(
                    icon: Icons.info_rounded,
                    title: "About",
                    value: "The ${widget.event.name} brings together "
                        "top jockeys and champion horses for a "
                        "thrilling showcase of speed, skill, and "
                        "style. Join us for an unforgettable day!",
                    color: Colors.deepPurple,
                    responsive: responsive,
                    isAbout: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveImage(ResponsiveHelper responsive) {
    final bool isMobile = responsive.isMobile;
    final bool isTablet = responsive.isTablet;

    final double aspectRatio = isMobile
        ? 1.45
        : isTablet
            ? 1.65
            : 1.75;

    return ClipRRect(
      borderRadius: BorderRadius.circular(isMobile ? 16 : 18),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CarouselSlider.builder(
              itemCount: horseImages.length,
              itemBuilder: (context, index, realIndex) {
                return Image(
                  image: AssetImage(horseImages[index]),
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                );
                ThumbnailView(
                  context: context,
                  imageUrl: horseImages[index],
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                );
              },
              options: CarouselOptions(
                viewportFraction: 1,
                height: double.infinity,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 4),
                enableInfiniteScroll: true,
                enlargeCenterPage: false,
                onPageChanged: (index, reason) {
                  if (!mounted) return;
                  setState(() {
                    currentImageIndex = index;
                  });
                },
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 12.h,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.45)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.55)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${currentImageIndex + 1}/${horseImages.length}",
                  style: TextStyle(
                    color: gWhiteColor,
                    fontFamily: fontMedium,
                    fontSize: fontSize09,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: horseImages.asMap().entries.map(
                  (entry) {
                    final bool selected = currentImageIndex == entry.key;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: selected ? 20 : 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: selected
                            ? gWhiteColor
                            : gWhiteColor
                                .withAlpha(AlphaHelper.fromOpacity(0.45)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    );
                  },
                ).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: color.withAlpha(AlphaHelper.fromOpacity(0.16))),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(AlphaHelper.fromOpacity(0.07)),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(AlphaHelper.fromOpacity(0.12)),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: fontMedium,
                    fontSize: fontSize13,
                    color: gBlackColor,
                  ),
                ),
                SizedBox(height: 0.7.h),
                Text(
                  value.trim().isEmpty ? "Not available" : value,
                  style: TextStyle(
                    fontFamily: fontBook,
                    fontSize: fontSize11,
                    color: gHintTextColor,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(
      {required IconData icon,
      required String title,
      required String value,
      required Color color,
      required ResponsiveHelper responsive,
      bool isAbout = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withAlpha(AlphaHelper.fromOpacity(0.12)),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: color, size: 17),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: responsive.isTablet ? fontSize12 : fontSize13,
                  color: gBlackColor,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 0.8.h),
        if (isAbout)
          Text(
            value,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: fontBook,
              fontSize: responsive.isTablet ? fontSize10 : fontSize11,
              color: gHintTextColor,
              height: 1.45,
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.1.h),
            decoration: BoxDecoration(
              color: color.withAlpha(AlphaHelper.fromOpacity(0.05)),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: color.withAlpha(AlphaHelper.fromOpacity(0.12))),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color, size: 17),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    value.trim().isEmpty ? "Not available" : value,
                    style: TextStyle(
                      fontFamily: fontBook,
                      fontSize: responsive.isTablet ? fontSize10 : fontSize11,
                      color: gHintTextColor,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildAboutCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.deepPurple.withAlpha(AlphaHelper.fromOpacity(0.16)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withAlpha(AlphaHelper.fromOpacity(0.06)),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.deepPurple.withAlpha(
                AlphaHelper.fromOpacity(0.12),
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(Icons.info_rounded,
                color: Colors.deepPurple, size: 20),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "About",
                  style: TextStyle(
                    fontFamily: fontMedium,
                    fontSize: fontSize13,
                    color: gBlackColor,
                  ),
                ),
                SizedBox(height: 0.7.h),
                Text(
                  "The ${widget.event.name} brings together "
                  "top jockeys and champion horses for a "
                  "thrilling showcase of speed, skill, and "
                  "style. Join us for an unforgettable day!",
                  style: TextStyle(
                    fontFamily: fontBook,
                    fontSize: fontSize11,
                    color: gHintTextColor,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventDetailImages(
      FenceProvider provider, ResponsiveHelper responsive) {
    final categories = provider.categories ?? [];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 3.w : 1.5.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color:
                cavaLinkAccentColor.withAlpha(AlphaHelper.fromOpacity(0.12))),
        boxShadow: [
          BoxShadow(
            color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.05)),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: categories.isEmpty
          ? _buildNoCategories()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            cavaLinkPrimaryColor,
                            cavaLinkAccentColor,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.list_alt_rounded,
                        color: gWhiteColor,
                        size: 19,
                      ),
                    ),
                    SizedBox(width: 1.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Event Details",
                            style: TextStyle(
                              fontFamily: fontBold,
                              fontSize: fontSize13,
                              color: cavaLinkPrimaryColor,
                            ),
                          ),
                          Text(
                            "${categories.length} categor${categories.length == 1 ? 'y' : 'ies'} available",
                            style: TextStyle(
                              fontFamily: fontBook,
                              fontSize: fontSize09,
                              color: gHintTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final double width = constraints.maxWidth;
                    final int columns;
                    if (responsive.isMobile) {
                      columns = 1;
                    } else if (width < 700) {
                      columns = 2;
                    } else if (width < 1000) {
                      columns = 3;
                    } else {
                      columns = 4;
                    }
                    const double spacing = 12;
                    final double cardWidth = columns == 1
                        ? width
                        : (width - ((columns - 1) * spacing)) / columns;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: List.generate(
                        categories.length,
                        (index) {
                          final category = categories[index];
                          return SizedBox(
                            width: cardWidth,
                            child: _animatedCategoryCard(
                                category, index, responsive),
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }

  Widget _animatedCategoryCard(
      Category category, int index, ResponsiveHelper responsive) {
    final colors = [
      Colors.deepPurple,
      Colors.orange,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.green,
    ];

    final Color color = colors[index % colors.length];

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.90, end: 1.0),
      duration: Duration(milliseconds: 350 + (index * 80)),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          mouseCursor: SystemMouseCursors.click,
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            showSubCategoryPopup(category, index, responsive);
          },
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: responsive.isMobile ? 3.w : 12,
              vertical: responsive.isMobile ? 1.5.h : 12,
            ),
            decoration: BoxDecoration(
              color: color.withAlpha(AlphaHelper.fromOpacity(0.07)),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: color.withAlpha(AlphaHelper.fromOpacity(0.20)),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withAlpha(AlphaHelper.fromOpacity(0.14)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.flag_rounded, color: color, size: 19),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    category.categoryName ?? "Category",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontMedium,
                      fontSize: responsive.isMobile ? fontSize11 : fontSize12,
                      color: gBlackColor,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: color, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoCategories() {
    return CommonEmptyState(
      icon: Icons.category_outlined,
      title: "No Categories Available",
      subText: "There are no categories available for this event.",
    );
  }

  void showSubCategoryPopup(
      Category category, int index, ResponsiveHelper responsive) {
    final ageGroups = category.ageGroups ?? [];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: gWhiteColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          insetPadding: EdgeInsets.symmetric(
            vertical: 2.h,
            horizontal: responsive.isMobile
                ? 4.w
                : responsive.isTablet
                    ? 12.w
                    : 25.w,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.80,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                  vertical: 1.5.h, horizontal: responsive.isMobile ? 4.w : 2.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: cavaLinkAccentColor
                              .withAlpha(AlphaHelper.fromOpacity(0.12)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.flag_rounded,
                            color: cavaLinkAccentColor, size: 19),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          category.categoryName ?? "Category",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: fontBold,
                            color: gBlackColor,
                            fontSize: fontSize15,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: "Close",
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: Icon(
                          Icons.close_rounded,
                          color: gBlackColor,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  Divider(
                      color:
                          kLineColor.withAlpha(AlphaHelper.fromOpacity(0.3))),
                  SizedBox(height: 1.h),
                  if (ageGroups.isEmpty)
                    Expanded(child: Center(child: _buildNoAgeGroups()))
                  else
                    Expanded(
                      child: ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: ageGroups.length,
                        separatorBuilder: (_, __) => SizedBox(height: 1.2.h),
                        itemBuilder: (context, i) {
                          final sub = ageGroups[i];
                          return _animatedAgeGroupCard(sub, i);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _animatedAgeGroupCard(AgeGroups sub, int index) {
    final colors = [
      Colors.deepPurple,
      Colors.orange,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
    ];

    final color = colors[index % colors.length];

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 250 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 15 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color: color.withAlpha(AlphaHelper.fromOpacity(0.055)),
          borderRadius: BorderRadius.circular(15),
          border:
              Border.all(color: color.withAlpha(AlphaHelper.fromOpacity(0.18))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withAlpha(AlphaHelper.fromOpacity(0.13)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child:
                      Icon(Icons.emoji_events_rounded, color: color, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    sub.ageGroupName ?? "Age Group",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontSize13,
                      fontFamily: fontMedium,
                      color: gBlackColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 0.8.h),
              decoration: BoxDecoration(
                  color: gWhiteColor, borderRadius: BorderRadius.circular(10)),
              child: Column(
                children: [
                  _detailRow("Table", sub.ageGroupTable),
                  _detailRow("Max Penalty", sub.maxPenalty),
                  _detailRow("Height", sub.height),
                  _detailRow("Speed", sub.speed),
                  _detailRow("Length", sub.length),
                  _detailRow("Time Allowed", sub.timeAllowed),
                  _detailRow("Time Limit", sub.timeLimit),
                  _detailRow("Obstacles", sub.obstacle),
                  _detailRow("Efforts", sub.efforts),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoAgeGroups() {
    return CommonEmptyState(
      icon: Icons.layers_clear_rounded,
      title: "No Age Groups Available",
      subText: "There are no age groups available for this category.",
    );
  }

  Widget _detailRow(String label, String? value) {
    final String displayValue =
        value?.trim().isNotEmpty == true ? value!.trim() : "-";

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(
                fontSize: fontSize11,
                fontFamily: fontBook,
                color: gHintTextColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Text(
              displayValue,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: fontSize11,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _animatedItem({required int index, required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index * 100)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
