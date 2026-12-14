import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/date_formatter.dart';

class IconNameCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isRider;
  final String? efiId;
  final String? dob;
  final String? gender;
  final String? color;

  const IconNameCard({
    super.key,
    required this.icon,
    required this.title,
    this.isRider = false,
    this.efiId,
    this.dob,
    this.gender,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        bottom: responsive.isMobile ? 1.h : 0.8.h,
      ),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: gHintTextColor.withAlpha(
            AlphaHelper.fromOpacity(0.12),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: gBlackColor.withAlpha(
              AlphaHelper.fromOpacity(0.035),
            ),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 3.w : 1.w,
          vertical: responsive.isMobile ? 1.4.h : 1.1.h,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildIcon(responsive),

            SizedBox(
              width: responsive.isMobile ? 2.5.w : 0.8.w,
            ),

            Expanded(
              child: isRider
                  ? _buildRiderContent(responsive)
                  : _buildSimpleContent(),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ICON
  // ============================================================

  Widget _buildIcon(ResponsiveHelper responsive) {
    return Container(
      width: responsive.isMobile ? 40 : 34,
      height: responsive.isMobile ? 40 : 34,
      decoration: BoxDecoration(
        color: cavaLinkAccentColor.withAlpha(
          AlphaHelper.fromOpacity(0.09),
        ),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: responsive.isMobile ? 19 : 17,
        color: cavaLinkAccentColor,
      ),
    );
  }

  // ============================================================
  // SIMPLE CARD
  // ============================================================

  Widget _buildSimpleContent() {
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: gBlackColor,
        fontSize: fontSize12,
        fontFamily: fontMedium,
      ),
    );
  }

  // ============================================================
  // RIDER / HORSE CONTENT
  // ============================================================

  Widget _buildRiderContent(ResponsiveHelper responsive) {
    final hasMeta =
        _notEmpty(dob) ||
            _notEmpty(gender) ||
            _notEmpty(color);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // NAME + EFI
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: gBlackColor,
                  fontSize: fontSize12,
                  fontFamily: fontMedium,
                ),
              ),
            ),

            if (_notEmpty(efiId)) ...[
              SizedBox(
                width: responsive.isMobile ? 2.w : 0.8.w,
              ),
              _buildEfiBadge(),
            ],
          ],
        ),

        if (hasMeta) ...[
          SizedBox(
            height: responsive.isMobile ? 0.7.h : 0.5.h,
          ),

          Wrap(
            spacing: responsive.isMobile ? 2.w : 1.w,
            runSpacing: 0.5.h,
            children: [
              if (_notEmpty(dob))
                _buildMeta(
                  icon: Icons.calendar_month_outlined,
                  text: DateFormatter.toReadableDate(dob!),
                  color: const Color(0xFF7652C7),
                ),

              if (_notEmpty(gender))
                _buildMeta(
                  icon: _genderIcon(gender!),
                  text: gender!,
                  color: _genderColor(gender!),
                ),

              if (_notEmpty(color))
                _buildMeta(
                  icon: Icons.palette_outlined,
                  text: color!,
                  color: const Color(0xFF159A8A),
                ),
            ],
          ),
        ],
      ],
    );
  }

  // ============================================================
  // EFI BADGE
  // ============================================================

  Widget _buildEfiBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: gBgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: gHintTextColor.withAlpha(
            AlphaHelper.fromOpacity(0.18),
          ),
        ),
      ),
      child: Text(
        "EFI ID : $efiId",
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: gHintTextColor,
          fontSize: fontSize08,
          fontFamily: fontMedium,
        ),
      ),
    );
  }

  // ============================================================
  // META
  // ============================================================

  Widget _buildMeta({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 13,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: fontSize09,
            fontFamily: fontBook,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // HELPERS
  // ============================================================

  bool _notEmpty(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  IconData _genderIcon(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
        return Icons.male_rounded;
      case 'female':
        return Icons.female_rounded;
      default:
        return Icons.transgender_rounded;
    }
  }

  Color _genderColor(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
        return Colors.blue;
      case 'female':
        return Colors.pink;
      default:
        return Colors.deepPurple;
    }
  }
}