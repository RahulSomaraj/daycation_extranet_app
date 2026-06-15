import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:extranet_app/app/theme/app_text_styles.dart';
import 'package:extranet_app/features/QR_Scan/presentation/view/widgets/pass_ticket_decorations.dart';
import 'package:flutter/material.dart';

class PassTicketCard extends StatelessWidget {
  static const _ticketGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.ticketGradient1, AppColors.ticketGradient2],
    stops: [0.0, 0.54],
  );

  const PassTicketCard({
    super.key,
    required this.title,
    required this.groupType,
    required this.totalPasses,
    required this.passSuffix,
    this.passThumbnailUrl,
    this.onTap,
    this.selected = false,
    this.passCheckedIn = false,
    this.height = 90,
    this.titleFontSize = 22,
    this.groupFontSize = 18,
    this.passSuffixFontSize = 34,
    this.totalLabelFontSize = 17,
    this.totalCountFontSize = 38,
    this.innerHorizontalMargin = 50,
    this.innerVerticalMargin = 6,
    this.innerHorizontalPadding = 22,
    this.innerVerticalPadding = 10,
    this.ticketRadius = 16,
    this.innerRadius = 11,
    this.cutoutSize = 24,
    this.cutoutTop = 33,
    this.dottedLineLeftPadding = 30,
    this.dottedLineRightPadding = 20,
    this.dottedLineSegmentCount = 7,
    this.dottedLineSegmentWidth = 1.31,
    this.dottedLineSegmentHeight = 8,
    this.innerRightMargin = 20,
    this.totalCountFontOverride = 25,
    this.checkedInBadgeFontSize = 10,
    this.checkedInBadgeHorizontalPadding = 7,
    this.checkedInBadgeVerticalPadding = 3,
    this.thumbnailWidthFactor = 0.80,
  });

  final String title;
  final String groupType;
  final int totalPasses;
  final String passSuffix;
  final String? passThumbnailUrl;
  final VoidCallback? onTap;
  final bool selected;
  final bool passCheckedIn;

  final double height;
  final double titleFontSize;
  final double groupFontSize;
  final double passSuffixFontSize;
  final double totalLabelFontSize;
  final double totalCountFontSize;
  final double innerHorizontalMargin;
  final double innerVerticalMargin;
  final double innerHorizontalPadding;
  final double innerVerticalPadding;
  final double ticketRadius;
  final double innerRadius;
  final double cutoutSize;
  final double cutoutTop;
  final double dottedLineLeftPadding;
  final double dottedLineRightPadding;
  final int dottedLineSegmentCount;
  final double dottedLineSegmentWidth;
  final double dottedLineSegmentHeight;
  final double innerRightMargin;
  final double totalCountFontOverride;
  final double checkedInBadgeFontSize;
  final double checkedInBadgeHorizontalPadding;
  final double checkedInBadgeVerticalPadding;
  final double thumbnailWidthFactor;

  @override
  Widget build(BuildContext context) {
    final cutoutOffset = -(cutoutSize / 2);
    final textLeftPadding = (innerHorizontalPadding - 12).clamp(
      0.0,
      double.infinity,
    );
    final hasThumbnail =
        passThumbnailUrl != null && passThumbnailUrl!.isNotEmpty;
    final formattedTitle = title.contains(' ')
        ? title.replaceFirst(' ', '\n')
        : title;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(ticketRadius),
                gradient: _ticketGradient,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PassTicketDottedDivider(
                    leftPadding: dottedLineLeftPadding,
                    rightPadding: dottedLineRightPadding,
                    segmentCount: dottedLineSegmentCount,
                    segmentWidth: dottedLineSegmentWidth,
                    segmentHeight: dottedLineSegmentHeight,
                  ),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: innerRightMargin),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(innerRadius),
                        gradient: _ticketGradient,
                      ),
                      padding: const EdgeInsets.all(3),
                      child: Container(
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.passSelectionNameBoxSelected
                              : AppColors.ticketBackground,
                          borderRadius: BorderRadius.circular(innerRadius - 3),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  textLeftPadding,
                                  innerVerticalPadding,
                                  10,
                                  innerVerticalPadding,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      formattedTitle,
                                      maxLines: 2,
                                      softWrap: true,
                                      overflow: TextOverflow.clip,
                                      style: AppTextStyles
                                          .passTicketTitleTextMobile
                                          .copyWith(fontSize: titleFontSize),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: SizedBox(
                                            width: double.infinity,
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                groupType,
                                                maxLines: 1,
                                                style: AppTextStyles
                                                    .groupTypeTextMobile
                                                    .copyWith(
                                                      fontSize: groupFontSize,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (passCheckedIn) ...[
                                          const SizedBox(width: 6),
                                          DecoratedBox(
                                            decoration: BoxDecoration(
                                              color:
                                                  AppColors.passCheckedInBadge,
                                              borderRadius:
                                                  BorderRadius.circular(100),
                                            ),
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal:
                                                    checkedInBadgeHorizontalPadding,
                                                vertical:
                                                    checkedInBadgeVerticalPadding,
                                              ),
                                              child: Text(
                                                'CHECKED-IN',
                                                style: AppTextStyles
                                                    .passCheckedInBadge
                                                    .copyWith(
                                                  fontSize:
                                                      checkedInBadgeFontSize,
                                                  letterSpacing:
                                                      checkedInBadgeFontSize *
                                                          0.05,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(8),
                                bottomRight: Radius.circular(8),
                              ),
                              child: hasThumbnail
                                  ? Image.network(
                                      passThumbnailUrl!,
                                      width: height * thumbnailWidthFactor,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: height * thumbnailWidthFactor,
                                        color: AppColors.ticketGradient2
                                            .withOpacity(0.25),
                                      ),
                                    )
                                  : Container(
                                      width: height * thumbnailWidthFactor,
                                      color: AppColors.ticketGradient2
                                          .withOpacity(0.25),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PassTicketCutout(
              alignmentLeft: true,
              offset: cutoutOffset,
              top: cutoutTop,
              size: cutoutSize,
            ),
            PassTicketCutout(
              alignmentLeft: false,
              offset: cutoutOffset,
              top: cutoutTop,
              size: cutoutSize,
            ),
          ],
        ),
      ),
    );
  }
}
