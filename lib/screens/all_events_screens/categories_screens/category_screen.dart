import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../controllers/models/auth_models/login_model.dart';
import '../../../controllers/models/club_models/categories_model.dart';
import '../../../controllers/models/club_models/events_model.dart';
import '../../../controllers/models/club_models/paricipants_model.dart';
import '../../../controllers/providers/fence_providers.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/common_empty_state.dart';
import '../../../widgets/loading_indicator.dart';
import 'participants_list_screen.dart';

class CategoryScreen extends StatefulWidget {
  final UserDetails? userDetails;
  final Event event;
  final String backRoute;

  const CategoryScreen({
    super.key,
    required this.event,
    this.userDetails,
    required this.backRoute,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<FenceProvider>(
        context,
        listen: false,
      );

      await provider.fetchCategories(
        context,
        widget.event.id ?? 0,
      );

      if (!mounted) return;

      if (provider.categories != null && provider.categories!.isNotEmpty) {
        _tabController?.dispose();

        _tabController = TabController(
          length: provider.categories!.length,
          vsync: this,
        );

        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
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
        body: provider.isCategoriesLoading || _tabController == null
            ? const LoadingIndicator()
            : provider.categories == null || provider.categories!.isEmpty
                ? CommonEmptyState(
                    icon: Icons.category_outlined,
                    title: "No Categories Available",
                    subText:
                        "There are no categories available for this event.",
                  )
                : _buildContent(provider, responsive),
      ),
    );
  }

  PreferredSizeWidget buildCategoryHeader(
      FenceProvider provider, ResponsiveHelper responsive) {
    final bool isMobile = responsive.isMobile;
    final bool isTablet = responsive.isTablet;

    return PreferredSize(
      preferredSize: Size.fromHeight(
        responsive.isMobile ? 68 : 72,
      ),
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
          border: Border(
            bottom: BorderSide(color: borderColor, width: 1),
          ),
        ),
        child: Row(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                mouseCursor: SystemMouseCursors.click,
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  context.go(widget.backRoute);
                },
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: borderColor.withAlpha(
                        AlphaHelper.fromOpacity(0.7),
                      ),
                    ),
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

  Widget _buildContent(FenceProvider provider, ResponsiveHelper responsive) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Column(
        children: [
          _buildCategoryTabs(provider),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const BouncingScrollPhysics(),
              children: List.generate(
                provider.categories!.length,
                (index) {
                  return _buildAgeGroupView(
                      provider.categories![index], index, responsive);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(FenceProvider provider) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: gWhiteColor,
        border: Border(
          bottom: BorderSide(
            color: kLineColor.withAlpha(
              AlphaHelper.fromOpacity(0.2),
            ),
          ),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: EdgeInsets.only(left: 1.w, right: 1.w),
        labelColor: gWhiteColor,
        unselectedLabelColor: gHintTextColor,
        indicator: const BoxDecoration(),
        dividerColor: Colors.transparent,
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.hovered)) {
              return cavaLinkPrimaryButtonColor.withAlpha(
                AlphaHelper.fromOpacity(0.05),
              );
            }
            return null;
          },
        ),
        tabs: List.generate(
          provider.categories!.length,
          (index) {
            final category = provider.categories![index];
            return AnimatedBuilder(
              animation: _tabController!,
              builder: (context, child) {
                final bool selected = _tabController!.index == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  margin:
                      const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    color: selected ? cavaLinkPrimaryColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: cavaLinkPrimaryButtonColor
                                  .withAlpha(AlphaHelper.fromOpacity(0.1)),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    category.categoryName ?? '',
                    style: TextStyle(
                      fontFamily: selected ? fontMedium : fontBook,
                      fontSize: selected ? fontSize12 : fontSize11,
                      color: selected ? gWhiteColor : gHintTextColor,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildAgeGroupView(
      Category category, int categoryIndex, ResponsiveHelper responsive) {
    final ageGroups = category.ageGroups ?? [];

    if (ageGroups.isEmpty) {
      return CommonEmptyState(
        icon: Icons.groups_2_outlined,
        title: "No Age Groups",
        subText: "No age groups are available for this category.",
      );
    }

    return Container(
      color: gBgColor,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 3.w : 2.w,
          vertical: 2.5.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAgeGroupTitle(category, ageGroups.length),
            SizedBox(height: 2.h),
            Wrap(
              spacing: responsive.isMobile ? 2.w : 1.w,
              runSpacing: 1.5.h,
              children: List.generate(
                ageGroups.length,
                (index) {
                  final ageGroup = ageGroups[index];

                  return _AnimatedAgeGroupCard(
                    index: index,
                    child: _buildAgeGroupCard(
                        category, ageGroup, index, responsive),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgeGroupTitle(Category category, int count) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 25,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                cavaLinkPrimaryButtonColor,
                cavaLinkAccentColor,
              ],
            ),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Age Groups",
                style: TextStyle(
                  fontFamily: fontBold,
                  fontSize: fontSize13,
                  color: cavaLinkPrimaryColor,
                ),
              ),
              Text(
                "$count ${count == 1 ? 'group' : 'groups'} available",
                style: TextStyle(
                  fontFamily: fontBook,
                  fontSize: fontSize10,
                  color: gHintTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAgeGroupCard(
    Category category,
    AgeGroups ageGroup,
    int index,
    ResponsiveHelper responsive,
  ) {

    return GestureDetector(
      onTap: () {
        NavigationHelper.push(
          context,
          ParticipantsListScreen(
            userDetails: widget.userDetails,
            event: widget.event,
            categories: category,
            ageGroups: ageGroup,
            backRoute: widget.backRoute,
          ),
        );
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: responsive.isMobile
              ? double.infinity
              : responsive.isTablet
                  ? 43.w
                  : 28.w,
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: cavaLinkPrimaryColor.withAlpha(AlphaHelper.fromOpacity(0.15)),
            ),
            boxShadow: [
              BoxShadow(
                color: cavaLinkPrimaryColor.withAlpha(AlphaHelper.fromOpacity(0.07)),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.isMobile ? 4.w : 1.2.w,
              vertical: 1.5.h,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        cavaLinkPrimaryColor.withAlpha(
                          AlphaHelper.fromOpacity(0.18),
                        ),
                        cavaLinkPrimaryColor.withAlpha(
                          AlphaHelper.fromOpacity(0.06),
                        ),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.cake_rounded,
                    color: cavaLinkPrimaryColor,
                    size: responsive.isMobile ? 24 : 26,
                  ),
                ),
                SizedBox(width: 1.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ageGroup.ageGroupName ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: fontMedium,
                          fontSize: fontSize12,
                          color: cavaLinkPrimaryColor,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Row(
                        children: [
                          Icon(
                            Icons.height_rounded,
                            size: 14,
                            color: cavaLinkPrimaryColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              ageGroup.height ?? 'N/A',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: fontBook,
                                fontSize: fontSize09,
                                color: gHintTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: cavaLinkPrimaryColor.withAlpha(
                      AlphaHelper.fromOpacity(0.08),
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: cavaLinkPrimaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedAgeGroupCard extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedAgeGroupCard({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + (index * 70)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
