import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/consumer/booking/data/models/salon_service_item.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';

/// Consumer-facing profile view for an individual barber or stylist,
/// reachable from the Salon Detail screen ("Meet Our Barbers").
class BarberProfileView extends StatefulWidget {
  const BarberProfileView({
    super.key,
    this.barber,
    this.studio,
    this.services = const <SalonServiceItem>[],
    this.initialSelectedServices = const <SalonServiceItem>[],
  });

  final BarberProfile? barber;
  final SalonStudio? studio;
  final List<SalonServiceItem> services;
  final List<SalonServiceItem> initialSelectedServices;

  @override
  State<BarberProfileView> createState() => _BarberProfileViewState();
}

class _BarberProfileViewState extends State<BarberProfileView> {
  final Map<String, SalonServiceItem> _selectedServicesById =
      <String, SalonServiceItem>{};
  bool _initializedSelection = false;

  BarberProfile? _resolveBarber() {
    if (widget.barber != null) return widget.barber;
    final args = Get.arguments;
    if (args is BarberProfile) return args;
    if (args is Map && args['barber'] is BarberProfile) {
      return args['barber'] as BarberProfile;
    }
    return null;
  }

  SalonStudio? _resolveStudio() {
    if (widget.studio != null) return widget.studio;
    final args = Get.arguments;
    if (args is Map && args['studio'] is SalonStudio) {
      return args['studio'] as SalonStudio;
    }
    return null;
  }

  List<SalonServiceItem> _resolveServices() {
    if (widget.services.isNotEmpty) return widget.services;
    final args = Get.arguments;
    if (args is Map && args['services'] is List) {
      return (args['services'] as List)
          .whereType<SalonServiceItem>()
          .toList(growable: false);
    }
    return const <SalonServiceItem>[];
  }

  List<SalonServiceItem> _resolveInitialSelectedServices() {
    if (widget.initialSelectedServices.isNotEmpty) {
      return widget.initialSelectedServices;
    }
    final args = Get.arguments;
    if (args is Map && args['selectedServices'] is List) {
      return (args['selectedServices'] as List)
          .whereType<SalonServiceItem>()
          .toList(growable: false);
    }
    return const <SalonServiceItem>[];
  }

  void _syncInitialSelectionIfNeeded() {
    if (_initializedSelection) return;
    _initializedSelection = true;
    for (final service in _resolveInitialSelectedServices()) {
      _selectedServicesById[service.id] = service;
    }
  }

  void _toggleService(SalonServiceItem service) {
    setState(() {
      if (_selectedServicesById.containsKey(service.id)) {
        _selectedServicesById.remove(service.id);
      } else {
        _selectedServicesById[service.id] = service;
      }
    });
  }

  String _formatPrice(double value) {
    return value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  }

  String _firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Stylist';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String _buildBio(BarberProfile barber, SalonStudio? studio) {
    final explicitBio = barber.bio?.trim() ?? '';
    if (explicitBio.isNotEmpty) return explicitBio;

    final role = (barber.roleDesignation?.trim().isNotEmpty ?? false)
        ? barber.roleDesignation!.trim()
        : 'stylist';
    final specialty = barber.specialty?.trim() ?? '';
    final studioPart = studio != null && studio.name.trim().isNotEmpty
        ? ' at ${studio.name.trim()}'
        : '';
    if (specialty.isNotEmpty) {
      return '${barber.name} is a dedicated $role$studioPart specializing in $specialty. Known for precision grooming and attentive consultation.';
    }
    return '${barber.name} is a dedicated $role$studioPart focused on clean finishes, tailored styling, and a comfortable chair experience.';
  }

  @override
  Widget build(BuildContext context) {
    _syncInitialSelectionIfNeeded();
    final barber = _resolveBarber();
    final studio = _resolveStudio();
    final services = _resolveServices();

    if (barber == null) {
      return Scaffold(
        backgroundColor: AppColorConstants.cardSurface,
        appBar: AppBar(
          backgroundColor: AppColorConstants.cardSurface,
          elevation: 0,
          centerTitle: true,
          title: const Text('Stylist Profile'),
        ),
        body: const Center(
          child: Text('Stylist details are unavailable.'),
        ),
      );
    }

    final cleanRole = barber.roleDesignation?.trim() ?? '';
    final cleanSpecialty = barber.specialty?.trim() ?? '';
    final cleanSlot = barber.availableSlot.trim();
    final hasRating = barber.rating > 0;
    final hasExperience =
        barber.experienceYears != null && barber.experienceYears! > 0;
    final bio = _buildBio(barber, studio);

    return Scaffold(
      backgroundColor: AppColorConstants.sandBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(context, barber),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildProfileHeroCard(
                      barber: barber,
                      studio: studio,
                      role: cleanRole,
                      slot: cleanSlot,
                    ),
                    SizedBox(height: 14.h),
                    _buildStatsRow(
                      ratingLabel: hasRating
                          ? barber.rating.toStringAsFixed(1)
                          : 'New',
                      experienceLabel: hasExperience
                          ? '${barber.experienceYears} yrs'
                          : (barber.isVerified ? 'Verified' : 'Pro'),
                      reviewsLabel: '${barber.reviewCount}',
                    ),
                    SizedBox(height: 14.h),
                    _SectionCard(
                      title: 'About',
                      child: Text(
                        bio,
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          color: AppColorConstants.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ),
                    if (cleanSpecialty.isNotEmpty ||
                        cleanSlot.isNotEmpty ||
                        (studio?.address.trim().isNotEmpty ?? false)) ...[
                      SizedBox(height: 14.h),
                      _SectionCard(
                        title: 'Details & Availability',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (cleanSpecialty.isNotEmpty) ...[
                              _InfoRow(
                                icon: Icons.content_cut_rounded,
                                label: 'Specialty',
                                value: cleanSpecialty,
                              ),
                              if (cleanSlot.isNotEmpty ||
                                  (studio?.address.trim().isNotEmpty ?? false))
                                SizedBox(height: 12.h),
                            ],
                            if (cleanSlot.isNotEmpty) ...[
                              _InfoRow(
                                icon: Icons.schedule_rounded,
                                label: 'Next Available',
                                value: cleanSlot,
                              ),
                              if (studio?.address.trim().isNotEmpty ?? false)
                                SizedBox(height: 12.h),
                            ],
                            if (studio?.address.trim().isNotEmpty ?? false)
                              _InfoRow(
                                icon: Icons.location_on_outlined,
                                label: 'Studio',
                                value: studio!.address.trim(),
                              ),
                          ],
                        ),
                      ),
                    ],
                    if (services.isNotEmpty) ...[
                      SizedBox(height: 14.h),
                      _SectionCard(
                        title: 'Services at ${studio?.name ?? 'Studio'}',
                        subtitle:
                            'Optional: pick services to pre-fill your booking',
                        child: Column(
                          children: List.generate(services.length, (index) {
                            final service = services[index];
                            final isSelected = _selectedServicesById
                                .containsKey(service.id);
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: index == services.length - 1 ? 0 : 10.h,
                              ),
                              child: _ServiceSelectTile(
                                service: service,
                                isSelected: isSelected,
                                priceLabel: '₹${_formatPrice(service.price)}',
                                onTap: () => _toggleService(service),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(barber, studio),
    );
  }

  Widget _buildTopBar(BuildContext context, BarberProfile barber) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _HeaderCircleButton(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Back',
            onTap: () => Get.back<void>(),
          ),
          Text(
            'Stylist Profile',
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          _HeaderCircleButton(
            icon: Icons.share_outlined,
            tooltip: 'Share stylist',
            onTap: () async {
              await Clipboard.setData(
                ClipboardData(text: 'https://naiyo.app/stylist/${barber.id}'),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text('Stylist link copied!')),
                  );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeroCard({
    required BarberProfile barber,
    required SalonStudio? studio,
    required String role,
    required String slot,
  }) {
    final avatarPath = barber.avatarUrl?.trim() ?? '';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 96.r,
            height: 96.r,
            padding: EdgeInsets.all(3.r),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColorConstants.cardSurface,
              border: Border.all(
                color: AppColorConstants.primary,
                width: 2.2.r,
              ),
            ),
            child: ClipOval(
              child: _StylistAvatar(name: barber.name, avatarPath: avatarPath),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  barber.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
              if (barber.isVerified) ...[
                SizedBox(width: 6.w),
                Icon(
                  Icons.verified_rounded,
                  size: 18.r,
                  color: AppColorConstants.verifiedGreen,
                ),
              ],
            ],
          ),
          if (role.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              role,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                fontWeight: FontWeight.w600,
                color: AppColorConstants.primary,
              ),
            ),
          ],
          if (studio != null && studio.name.trim().isNotEmpty) ...[
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: AppColorConstants.creamBadge,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.storefront_rounded,
                    size: 14.r,
                    color: AppColorConstants.espresso,
                  ),
                  SizedBox(width: 5.w),
                  Flexible(
                    child: Text(
                      studio.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.espresso,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (barber.isOnFloor || slot.isNotEmpty) ...[
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: barber.isOnFloor
                    ? AppColorConstants.verifiedBg
                    : AppColorConstants.sandBackground,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: barber.isOnFloor
                      ? AppColorConstants.verifiedGreen.withValues(alpha: 0.25)
                      : AppColorConstants.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    barber.isOnFloor
                        ? Icons.circle
                        : Icons.access_time_rounded,
                    size: barber.isOnFloor ? 8.r : 13.r,
                    color: barber.isOnFloor
                        ? AppColorConstants.verifiedGreen
                        : AppColorConstants.mutedBrown,
                  ),
                  SizedBox(width: 5.w),
                  Text(
                    barber.isOnFloor ? 'Available on floor' : 'Next slot $slot',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w600,
                      color: barber.isOnFloor
                          ? AppColorConstants.verifiedGreen
                          : AppColorConstants.mutedBrown,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsRow({
    required String ratingLabel,
    required String experienceLabel,
    required String reviewsLabel,
  }) {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.star_rounded,
            value: ratingLabel,
            label: 'Rating',
            iconColor: AppColorConstants.primary,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _StatTile(
            icon: Icons.workspace_premium_outlined,
            value: experienceLabel,
            label: 'Experience',
            iconColor: AppColorConstants.espresso,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _StatTile(
            icon: Icons.rate_review_outlined,
            value: reviewsLabel,
            label: 'Reviews',
            iconColor: AppColorConstants.mutedBrown,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BarberProfile barber, SalonStudio? studio) {
    final selectedServices = _selectedServicesById.values.toList(
      growable: false,
    );
    final hasSelection = selectedServices.isNotEmpty;
    final totalPrice = selectedServices.fold<double>(
      0,
      (sum, item) => sum + item.price,
    );
    final firstName = _firstName(barber.name);

    return Container(
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        border: const Border(top: BorderSide(color: AppColorConstants.border)),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 12.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 12.h),
          child: Row(
            children: [
              if (hasSelection) ...[
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '₹${_formatPrice(totalPrice)}',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    Text(
                      '${selectedServices.length} selected',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 14.w),
              ],
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final args = <String, dynamic>{
                      'barber': barber,
                      'barberId': barber.id,
                    };
                    if (studio != null) {
                      args['studio'] = studio;
                    }
                    if (hasSelection) {
                      args['serviceName'] = selectedServices.first.name;
                      args['serviceNames'] = selectedServices
                          .map((s) => s.name)
                          .toList(growable: false);
                      args['selectedServices'] = selectedServices;
                    }
                    Get.toNamed<void>(
                      AppRoutes.customerBooking,
                      arguments: args,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: Size.fromHeight(46.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Book with $firstName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.creamBadge,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 38.r,
            height: 38.r,
            child: Icon(
              icon,
              size: 21.r,
              color: AppColorConstants.espresso,
            ),
          ),
        ),
      ),
    );
  }
}

class _StylistAvatar extends StatelessWidget {
  const _StylistAvatar({required this.name, required this.avatarPath});

  final String name;
  final String avatarPath;

  @override
  Widget build(BuildContext context) {
    if (avatarPath.isEmpty) {
      return _AvatarFallback(name: name);
    }
    if (avatarPath.startsWith('http://') || avatarPath.startsWith('https://')) {
      return Image.network(
        avatarPath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _AvatarFallback(name: name),
      );
    }
    if (avatarPath.startsWith('data:image/')) {
      final commaIndex = avatarPath.indexOf(',');
      if (commaIndex > 0 && commaIndex + 1 < avatarPath.length) {
        try {
          final bytes = base64Decode(avatarPath.substring(commaIndex + 1));
          if (bytes.isNotEmpty) {
            return Image.memory(
              bytes,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _AvatarFallback(name: name),
            );
          }
        } catch (_) {}
      }
      return _AvatarFallback(name: name);
    }
    return Image.asset(
      avatarPath,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _AvatarFallback(name: name),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? 'B' : name.trim()[0].toUpperCase();
    return Container(
      color: AppColorConstants.secondaryContainer,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: AppFontSizes.heading.sp,
          fontWeight: FontWeight.w700,
          color: AppColorConstants.primary,
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconColor,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColorConstants.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18.r, color: iconColor),
          SizedBox(height: 4.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              color: AppColorConstants.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorConstants.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            SizedBox(height: 3.h),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: AppFontSizes.caption.sp,
                color: AppColorConstants.textSecondary,
              ),
            ),
          ],
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34.r,
          height: 34.r,
          decoration: BoxDecoration(
            color: AppColorConstants.creamBadge,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(icon, size: 17.r, color: AppColorConstants.espresso),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ServiceSelectTile extends StatelessWidget {
  const _ServiceSelectTile({
    required this.service,
    required this.isSelected,
    required this.priceLabel,
    required this.onTap,
  });

  final SalonServiceItem service;
  final bool isSelected;
  final String priceLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColorConstants.secondaryContainer
          : AppColorConstants.sandBackground,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isSelected
                  ? AppColorConstants.primary
                  : AppColorConstants.border,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${service.durationMinutes} min',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                priceLabel,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.add_circle_outline_rounded,
                size: 20.r,
                color: isSelected
                    ? AppColorConstants.primary
                    : AppColorConstants.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
