import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/consumer/booking/data/models/salon_service_item.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';

/// Displays the full list of barbers and stylists for a salon,
/// reachable from the "View All" action beside "Meet Our Barbers".
class SalonBarbersView extends StatelessWidget {
  const SalonBarbersView({
    super.key,
    this.barbers = const <BarberProfile>[],
    this.studio,
    this.services = const <SalonServiceItem>[],
    this.selectedServices = const <SalonServiceItem>[],
  });

  final List<BarberProfile> barbers;
  final SalonStudio? studio;
  final List<SalonServiceItem> services;
  final List<SalonServiceItem> selectedServices;

  List<BarberProfile> _resolveBarbers() {
    if (barbers.isNotEmpty) return barbers;
    final args = Get.arguments;
    if (args is List) {
      return args.whereType<BarberProfile>().toList(growable: false);
    }
    if (args is Map && args['barbers'] is List) {
      return (args['barbers'] as List)
          .whereType<BarberProfile>()
          .toList(growable: false);
    }
    return const <BarberProfile>[];
  }

  SalonStudio? _resolveStudio() {
    if (studio != null) return studio;
    final args = Get.arguments;
    if (args is Map && args['studio'] is SalonStudio) {
      return args['studio'] as SalonStudio;
    }
    return null;
  }

  List<SalonServiceItem> _resolveServices() {
    if (services.isNotEmpty) return services;
    final args = Get.arguments;
    if (args is Map && args['services'] is List) {
      return (args['services'] as List)
          .whereType<SalonServiceItem>()
          .toList(growable: false);
    }
    return const <SalonServiceItem>[];
  }

  List<SalonServiceItem> _resolveSelectedServices() {
    if (selectedServices.isNotEmpty) return selectedServices;
    final args = Get.arguments;
    if (args is Map && args['selectedServices'] is List) {
      return (args['selectedServices'] as List)
          .whereType<SalonServiceItem>()
          .toList(growable: false);
    }
    return const <SalonServiceItem>[];
  }

  @override
  Widget build(BuildContext context) {
    final resolvedBarbers = _resolveBarbers();
    final resolvedStudio = _resolveStudio();
    final resolvedServices = _resolveServices();
    final resolvedSelectedServices = _resolveSelectedServices();
    final studioName = resolvedStudio?.name.trim() ?? '';

    return Scaffold(
      backgroundColor: AppColorConstants.sandBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(studioName),
            Expanded(
              child: resolvedBarbers.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 24.h),
                      itemCount: resolvedBarbers.length,
                      separatorBuilder: (_, _) => SizedBox(height: 12.h),
                      itemBuilder: (_, index) {
                        final barber = resolvedBarbers[index];
                        return _BarberListCard(
                          barber: barber,
                          onTap: () => Get.toNamed<void>(
                            AppRoutes.customerBarberProfile,
                            arguments: {
                              'barber': barber,
                              'studio': resolvedStudio,
                              'services': resolvedServices,
                              'selectedServices': resolvedSelectedServices,
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(String studioName) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 12.h),
      child: Row(
        children: [
          Material(
            color: AppColorConstants.creamBadge,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => Get.back<void>(),
              customBorder: const CircleBorder(),
              child: Tooltip(
                message: 'Back',
                child: SizedBox(
                  width: 38.r,
                  height: 38.r,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 21.r,
                    color: AppColorConstants.espresso,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Barbers & Stylists',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                if (studioName.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    studioName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 50.r),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Text(
          'Stylists will be assigned at check-in.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppFontSizes.body.sp,
            color: AppColorConstants.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _BarberListCard extends StatelessWidget {
  const _BarberListCard({
    required this.barber,
    required this.onTap,
  });

  final BarberProfile barber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cleanRole = barber.roleDesignation?.trim() ?? '';
    final cleanSpecialty = (barber.specialty?.trim().isNotEmpty ?? false)
        ? barber.specialty!.trim()
        : 'Studio Stylist';
    final cleanAvatar = barber.avatarUrl?.trim() ?? '';
    final initial = barber.name.trim().isNotEmpty
        ? barber.name.trim()[0].toUpperCase()
        : 'B';
    final hasRating = barber.rating > 0;
    final hasExperience =
        barber.experienceYears != null && barber.experienceYears! > 0;

    return Material(
      color: AppColorConstants.cardSurface,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColorConstants.border),
            boxShadow: [
              BoxShadow(
                color: AppColorConstants.shadowLight,
                blurRadius: 8.r,
                offset: Offset(0, 3.h),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26.r,
                backgroundColor: AppColorConstants.secondaryContainer,
                backgroundImage: cleanAvatar.startsWith('http')
                    ? NetworkImage(cleanAvatar)
                    : null,
                child: cleanAvatar.startsWith('http')
                    ? null
                    : Text(
                        initial,
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.espresso,
                        ),
                      ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            barber.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ),
                        if (barber.isVerified) ...[
                          SizedBox(width: 4.w),
                          Icon(
                            Icons.verified_rounded,
                            size: 15.r,
                            color: AppColorConstants.primary,
                          ),
                        ],
                      ],
                    ),
                    if (cleanRole.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        cleanRole,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    ],
                    SizedBox(height: 2.h),
                    Text(
                      cleanSpecialty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    if (hasRating || hasExperience || barber.isOnFloor) ...[
                      SizedBox(height: 6.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 4.h,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (hasRating)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 14.r,
                                  color: AppColorConstants.accent,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  barber.reviewCount > 0
                                      ? '${barber.rating.toStringAsFixed(1)} (${barber.reviewCount})'
                                      : barber.rating.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontSize: AppFontSizes.caption.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColorConstants.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          if (hasExperience)
                            Text(
                              '${barber.experienceYears} yrs exp',
                              style: TextStyle(
                                fontSize: AppFontSizes.caption.sp,
                                color: AppColorConstants.textSecondary,
                              ),
                            ),
                          if (barber.isOnFloor)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColorConstants.creamBadge,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                'Available',
                                style: TextStyle(
                                  fontSize: AppFontSizes.caption.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColorConstants.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.r,
                color: AppColorConstants.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
