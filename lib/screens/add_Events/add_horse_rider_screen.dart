import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../controllers/providers/add_event_provider.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/loading_indicator.dart';
import 'add_club_horse.dart';
import 'add_club_rider.dart';
import 'add_screens.dart';

class AddHorseRiderScreen extends StatefulWidget {
  final UserDetails? userDetails;

  const AddHorseRiderScreen({super.key, this.userDetails});

  @override
  State<AddHorseRiderScreen> createState() => _AddHorseRiderScreenState();
}

class _AddHorseRiderScreenState extends State<AddHorseRiderScreen>
    with SingleTickerProviderStateMixin {
  TabController? tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AddEventProvider>(context, listen: false);
      provider.fetchClubCategories(context, widget.userDetails?.clubId ?? 0);
      provider.fetchClubAgeGroups(context, widget.userDetails?.clubId ?? 0);
      provider.fetchClubRiders(context, widget.userDetails?.clubId ?? 0);
      provider.fetchClubHorses(context, widget.userDetails?.clubId ?? 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);
    final provider = Provider.of<AddEventProvider>(context);

    if (provider.isGetHorsesLoading || provider.isGetRidersLoading) {
      return LoadingIndicator();
    }

    return responsive.isMobile
        ? buildMobileView(provider, responsive)
        : buildWebView(provider, responsive);
  }

  Widget _animatedSection({required Widget child, int delay = 0}) {
    return SmoothAnimatedWidget(delay: delay, child: child);
  }

  // ---------------- WEB VIEW -------------------
  Widget buildWebView(AddEventProvider provider, ScreenSizeHelper responsive) {
    return Container(
      color: gBgColor,
      padding: EdgeInsets.only(left: 1.w, right: 1.w, top: 2.h, bottom: 2.h),
      child: Row(
        children: [
          Expanded(
            child: _animatedSection(
                delay: 40,
                child: AddClubRider(userDetails: widget.userDetails)),
          ),
          Expanded(
            child: _animatedSection(
                delay: 80,
                child: AddClubHorse(userDetails: widget.userDetails)),
          ),
        ],
      ),
    );
  }

  // ---------------- MOBILE VIEW -------------------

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
              Tab(text: "Rider"),
              Tab(text: "Horse"),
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
                    child: AddClubRider(userDetails: widget.userDetails)),
                _animatedSection(
                    child: AddClubHorse(userDetails: widget.userDetails)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
