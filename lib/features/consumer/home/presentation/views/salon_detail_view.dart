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
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_details.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_review.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/grouped_services_accordion.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/home_banner_image.dart';

/// Saloon Detail screen displaying hero imagery, ratings, location, offerings,
/// description, and a Book Now call-to-action for a selected salon studio.
class SalonDetailView extends StatefulWidget {
  const SalonDetailView({super.key, this.studio});

  final SalonStudio? studio;

  @override
  State<SalonDetailView> createState() => _SalonDetailViewState();
}

class _SalonDetailViewState extends State<SalonDetailView> {
  static const double _heroHeight = 320;
  static const double _sheetOverlap = 28;

  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _localFavorite = false;
  String? _requestedStudioId;
  final Map<String, SalonServiceItem> _selectedServicesById =
      <String, SalonServiceItem>{};
  final List<StudioReview> _localReviews = <StudioReview>[];

  @override
  void initState() {
    super.initState();
    _scheduleStudioDetailsLoad();
  }

  void _scheduleStudioDetailsLoad() {
    if (!Get.isRegistered<CustomerHomeController>()) return;
    final studio = _resolveStudio();
    if (studio == null || _requestedStudioId == studio.id) return;
    _requestedStudioId = studio.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !Get.isRegistered<CustomerHomeController>()) return;
      Get.find<CustomerHomeController>().loadStudioDetails(studio.id);
    });
  }

  SalonStudio? _resolveStudio() {
    if (widget.studio != null) return widget.studio;
    final args = Get.arguments;
    if (args is SalonStudio) return args;
    if (Get.isRegistered<CustomerHomeController>()) {
      final studios = Get.find<CustomerHomeController>().feed.value?.studios;
      if (studios != null && studios.isNotEmpty) {
        return studios.first;
      }
    }
    return null;
  }

  StudioDetails? _resolveStudioDetails(SalonStudio studio) {
    if (!Get.isRegistered<CustomerHomeController>()) return null;
    return Get.find<CustomerHomeController>().studioDetailsCache[studio.id];
  }

  StudioCategory _activeCategory() {
    if (Get.isRegistered<CustomerHomeController>()) {
      return Get.find<CustomerHomeController>().filter.value.category;
    }
    return StudioCategory.all;
  }

  bool _isFavorite(String studioId) {
    if (Get.isRegistered<CustomerHomeController>()) {
      return Get.find<CustomerHomeController>().isStudioFavorite(studioId);
    }
    return _localFavorite;
  }

  void _toggleFavorite(String studioId) {
    if (Get.isRegistered<CustomerHomeController>()) {
      Get.find<CustomerHomeController>().toggleFavoriteStudio(studioId);
    } else {
      setState(() => _localFavorite = !_localFavorite);
    }
  }

  void _toggleServiceSelection(SalonServiceItem service) {
    setState(() {
      if (_selectedServicesById.containsKey(service.id)) {
        _selectedServicesById.remove(service.id);
      } else {
        _selectedServicesById[service.id] = service;
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Get.isRegistered<CustomerHomeController>()) {
      return Obx(() => _buildBody(context));
    }
    return _buildBody(context);
  }

  Widget _buildBody(BuildContext context) {
    final baseStudio = _resolveStudio();
    if (baseStudio != null) {
      _scheduleStudioDetailsLoad();
    }
    if (baseStudio == null) {
      final isLoadingFeed =
          Get.isRegistered<CustomerHomeController>() &&
          Get.find<CustomerHomeController>().isLoading.value;
      return Scaffold(
        backgroundColor: AppColorConstants.cardSurface,
        appBar: AppBar(title: const Text('Details')),
        body: Center(
          child: isLoadingFeed
              ? const CircularProgressIndicator(
                  color: AppColorConstants.primary,
                )
              : const Text('Salon details are unavailable.'),
        ),
      );
    }

    final details = _resolveStudioDetails(baseStudio);
    final studio = baseStudio;
    final services = details?.services ?? const <SalonServiceItem>[];
    final reviews = <StudioReview>[..._localReviews, ...?details?.reviews];
    final barbers =
        details?.barbers ??
        const [
          BarberProfile(
            id: 'barber_julien',
            name: 'Julien M.',
            rating: 4.9,
            availableSlot: '10:00 AM',
            roleDesignation: 'Master Barber',
            specialty: 'Master Fade',
          ),
          BarberProfile(
            id: 'barber_elena',
            name: 'Elena V.',
            rating: 4.8,
            availableSlot: '11:30 AM',
            roleDesignation: 'Senior Stylist',
            specialty: 'Editorial Cut',
          ),
        ];
    final isLoadingDetails =
        Get.isRegistered<CustomerHomeController>() &&
        Get.find<CustomerHomeController>().isLoadingStudioDetails.value &&
        details == null;
    final images = studio.imagesForCategory(_activeCategory());
    final reviewLabel = studio.reviewCount > 0
        ? '(${studio.reviewCount} reviews)'
        : '';
    final locationLabel = studio.address.isNotEmpty
        ? studio.address
        : '${studio.distanceKm.toStringAsFixed(1)} km away · Next slot ${studio.nextSlot}';
    // final aboutText = studio.about.isNotEmpty
    //     ? studio.about
    //     : '${studio.name} offers tailored grooming, clean fades, and relaxing '
    //           'studio care with transparent pricing and live chair availability.';

    return Scaffold(
      backgroundColor: AppColorConstants.cardSurface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroSection(context, studio, images),
            Transform.translate(
              offset: Offset(0, -_sheetOverlap.h),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28.r),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: AppColorConstants.border,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 18.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Flexible(
                                child: Text(
                                  studio.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppFontSizes.heading.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColorConstants.textPrimary,
                                    height: 1.18,
                                  ),
                                ),
                              ),
                              SizedBox(width: 2.5.w),
                              Flexible(
                                child: Text(
                                  '(${studio.distanceKm.toStringAsFixed(1)} km away)',
                                  style: TextStyle(
                                    fontSize: AppFontSizes.caption.sp,
                                    color: AppColorConstants.textSecondary,
                                  ),
                                ),
                              ),

                              if (studio.isVerified) ...[
                                SizedBox(width: 5.w),
                                Icon(
                                  Icons.verified_rounded,
                                  size: 18.r,
                                  color: AppColorConstants.verifiedGreen,
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 16.r,
                              color: AppColorConstants.accent,
                            ),
                            SizedBox(width: 3.w),
                            Text(
                              studio.rating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: AppFontSizes.body.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColorConstants.textPrimary,
                              ),
                            ),
                            SizedBox(width: 3.w),
                            reviewLabel.isNotEmpty
                                ? Text(
                                    reviewLabel,
                                    style: TextStyle(
                                      fontSize: AppFontSizes.caption.sp,
                                      color: AppColorConstants.textSecondary,
                                    ),
                                  )
                                : SizedBox(),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            locationLabel,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _showDirectionsSheet(context, locationLabel),
                            icon: Icon(Icons.directions_outlined, size: 17.r),
                            label: const Text('Directions'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColorConstants.textPrimary,
                              side: const BorderSide(
                                color: AppColorConstants.border,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(
                                  text: 'https://naiyo.app/studio/${studio.id}',
                                ),
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text('Studio link copied!'),
                                    ),
                                  );
                              }
                            },
                            icon: Icon(Icons.share_outlined, size: 17.r),
                            label: const Text('Share'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColorConstants.textPrimary,
                              side: const BorderSide(
                                color: AppColorConstants.border,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 22.h),
                    Text(
                      'Service Menu',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Select one or more services to build your visit',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    if (isLoadingDetails)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColorConstants.primary,
                          ),
                        ),
                      )
                    else if (details == null &&
                        Get.isRegistered<CustomerHomeController>() &&
                        (Get.find<CustomerHomeController>()
                                    .studioDetailsError
                                    .value ??
                                '')
                            .isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Services are temporarily unavailable.',
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => Get.find<CustomerHomeController>()
                                .loadStudioDetails(studio.id),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Try again'),
                          ),
                        ],
                      )
                    else if (services.isEmpty)
                      Text(
                        'No active services listed for this studio yet.',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      )
                    else
                      GroupedServicesAccordion(
                        services: services,
                        selectedServiceIds: _selectedServicesById.keys.toSet(),
                        onToggleService: _toggleServiceSelection,
                      ),
                    SizedBox(height: 12.h),
                    Text(
                      'Meet Our Barbers',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    if (barbers.isEmpty)
                      Text(
                        'Stylists will be assigned at check-in.',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      )
                    else
                      Row(
                        children: barbers.take(2).toList().asMap().entries.map((
                          entry,
                        ) {
                          final index = entry.key;
                          final barber = entry.value;
                          final visibleBarbers = barbers.take(2).length;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: index < visibleBarbers - 1 ? 10.w : 0,
                              ),
                              child: _BarberMiniCard(
                                name: barber.name,
                                roleDesignation: barber.roleDesignation,
                                specialty: barber.specialty ?? 'Studio Stylist',
                                rating: barber.rating.toStringAsFixed(1),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    SizedBox(height: 22.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Client Reviews',
                            style: TextStyle(
                              fontSize: AppFontSizes.heading.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              _openWriteReviewSheet(context, studio.id),
                          child: Text(
                            'Write Review',
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColorConstants.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    if (reviews.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: AppColorConstants.surface,
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        child: Text(
                          'No reviews yet. Be the first to share your experience.',
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      )
                    else
                      ...reviews.map(
                        (review) => Container(
                          margin: EdgeInsets.only(bottom: 10.h),
                          padding: EdgeInsets.all(14.r),
                          decoration: BoxDecoration(
                            color: AppColorConstants.surface,
                            borderRadius: BorderRadius.circular(18.r),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      review.author,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: AppFontSizes.body.sp,
                                        fontWeight: FontWeight.w700,
                                        color: AppColorConstants.textPrimary,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    '${review.rating}★',
                                    style: TextStyle(
                                      fontSize: AppFontSizes.caption.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColorConstants.accent,
                                    ),
                                  ),
                                  if (review.dateLabel.trim().isNotEmpty) ...[
                                    SizedBox(width: 12.w),
                                    Text(
                                      review.dateLabel,
                                      style: TextStyle(
                                        fontSize: AppFontSizes.caption.sp,
                                        color: AppColorConstants.textSecondary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (review.comment.trim().isNotEmpty) ...[
                                SizedBox(height: 4.h),
                                Text(
                                  review.comment,
                                  style: TextStyle(
                                    fontSize: AppFontSizes.body.sp,
                                    color: AppColorConstants.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    SizedBox(height: 12.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(studio),
    );
  }

  Widget _buildHeroSection(
    BuildContext context,
    SalonStudio studio,
    List<String> images,
  ) {
    return SizedBox(
      height: _heroHeight.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (images.length <= 1)
            HomeBannerImage(
              imagePath: images.isEmpty ? null : images.first,
              height: _heroHeight.h,
              borderRadius: BorderRadius.zero,
              fallbackIcon: Icons.storefront_rounded,
              fallbackLabel: studio.name,
              showBottomScrim: false,
            )
          else
            PageView.builder(
              controller: _pageController,
              itemCount: images.length,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (_, index) => HomeBannerImage(
                imagePath: images[index],
                height: _heroHeight.h,
                borderRadius: BorderRadius.zero,
                fallbackIcon: Icons.storefront_rounded,
                fallbackLabel: studio.name,
                showBottomScrim: false,
              ),
            ),
          if (images.length > 1)
            Positioned(
              bottom: _sheetOverlap.h + 12.h,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (index) {
                    final isActive = index == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.symmetric(horizontal: 3.w),
                      height: 6.h,
                      width: isActive ? 16.w : 6.w,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColorConstants.white
                            : AppColorConstants.white.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    );
                  }),
                ),
              ),
            ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _OverlayCircleButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: 'Back',
                      onTap: () => Get.back<void>(),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColorConstants.white.withValues(alpha: 0.86),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        'Details',
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                    ),
                    _buildFavoriteButton(studio.id),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteButton(String studioId) {
    if (Get.isRegistered<CustomerHomeController>()) {
      return Obx(() {
        final isFav = _isFavorite(studioId);
        return _OverlayCircleButton(
          icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          iconColor: isFav
              ? AppColorConstants.primary
              : AppColorConstants.textPrimary,
          tooltip: 'Favorite salon',
          onTap: () => _toggleFavorite(studioId),
        );
      });
    }

    final isFav = _isFavorite(studioId);
    return _OverlayCircleButton(
      icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      iconColor: isFav
          ? AppColorConstants.primary
          : AppColorConstants.textPrimary,
      tooltip: 'Favorite salon',
      onTap: () => _toggleFavorite(studioId),
    );
  }

  Widget _buildBottomBar(SalonStudio studio) {
    final selectedServices = _selectedServicesById.values.toList(
      growable: false,
    );
    final hasSelection = selectedServices.isNotEmpty;
    final totalPrice = selectedServices.fold<double>(
      0,
      (sum, item) => sum + item.price,
    );
    final totalMinutes = selectedServices.fold<int>(
      0,
      (sum, item) => sum + item.durationMinutes,
    );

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
          padding: EdgeInsets.fromLTRB(22.w, 14.h, 22.w, 14.h),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasSelection
                        ? '₹${totalPrice.toStringAsFixed(2)}'
                        : '₹${studio.startingPrice}',
                    style: TextStyle(
                      fontSize: AppFontSizes.heading.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  if (hasSelection)
                    Text(
                      '${selectedServices.length} ${selectedServices.length == 1 ? 'service' : 'services'} · $totalMinutes min',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                ],
              ),
              SizedBox(width: 24.w),
              Expanded(
                child: Stack(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: hasSelection
                            ? () {
                                Get.toNamed<void>(
                                  AppRoutes.customerBooking,
                                  arguments: {
                                    'studio': studio,
                                    'serviceName': selectedServices.first.name,
                                    'serviceNames': selectedServices
                                        .map((s) => s.name)
                                        .toList(growable: false),
                                    'selectedServices': selectedServices,
                                  },
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColorConstants.primary,
                          foregroundColor: AppColorConstants.white,
                          disabledBackgroundColor: AppColorConstants.border,
                          disabledForegroundColor:
                              AppColorConstants.textSecondary,
                          minimumSize: Size(0, 52.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28.r),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          hasSelection
                              ? 'Book Now (${selectedServices.length})'
                              : 'Book Now',
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (!hasSelection)
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please select service(s) from the list',
                                  ),
                                ),
                              );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDirectionsSheet(BuildContext context, String address) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(22.w, 20.h, 22.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Studio Location',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                address,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              SizedBox(height: 16.h),
              ElevatedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: address));
                  if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Address copied for maps'),
                        ),
                      );
                  }
                },
                icon: Icon(Icons.copy_rounded, size: 18.r),
                label: const Text('Copy Address'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size.fromHeight(48.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openWriteReviewSheet(BuildContext context, String studioId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _WriteReviewSheet(
        onSubmit: (int rating, String comment) {
          _submitReview(studioId, rating, comment);
        },
      ),
    );
  }

  Future<void> _submitReview(
    String studioId,
    int rating,
    String comment,
  ) async {
    if (Get.isRegistered<CustomerHomeController>()) {
      final controller = Get.find<CustomerHomeController>();
      final submitted = await controller.submitStudioReview(
        studioId: studioId,
        rating: rating,
        comment: comment,
      );
      if (!mounted) return;
      if (submitted == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                controller.studioDetailsError.value ??
                    'Could not submit your review. Please try again.',
              ),
            ),
          );
        return;
      }
      if (controller.studioDetailsCache[studioId] == null) {
        setState(() => _localReviews.insert(0, submitted));
      }
      return;
    }

    if (!mounted) return;
    setState(() {
      _localReviews.insert(
        0,
        StudioReview(
          id: 'local_review_${DateTime.now().microsecondsSinceEpoch}',
          author: 'You',
          rating: rating,
          comment: comment.trim(),
          dateLabel: 'Just now',
          createdAt: DateTime.now(),
        ),
      );
    });
  }
}

class _WriteReviewSheet extends StatefulWidget {
  const _WriteReviewSheet({required this.onSubmit});

  final void Function(int rating, String comment) onSubmit;

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  late final TextEditingController _commentCtrl;
  int _rating = 5;

  @override
  void initState() {
    super.initState();
    _commentCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          22.w,
          20.h,
          22.w,
          24.h + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Share Your Review',
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final stars = i + 1;
                return IconButton(
                  onPressed: () => setState(() => _rating = stars),
                  icon: Icon(
                    stars <= _rating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: AppColorConstants.accent,
                    size: 30.r,
                  ),
                );
              }),
            ),
            TextField(
              controller: _commentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'How was your haircut or beard experience?',
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () {
                final text = _commentCtrl.text.trim();
                if (text.isNotEmpty) {
                  widget.onSubmit(_rating, text);
                }
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColorConstants.primary,
                foregroundColor: AppColorConstants.white,
                minimumSize: Size.fromHeight(48.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: const Text('Submit Review'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarberMiniCard extends StatelessWidget {
  const _BarberMiniCard({
    required this.name,
    this.roleDesignation,
    required this.specialty,
    required this.rating,
  });

  final String name;
  final String? roleDesignation;
  final String specialty;
  final String rating;

  @override
  Widget build(BuildContext context) {
    final cleanRole = roleDesignation?.trim() ?? '';
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColorConstants.surface,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18.r,
            backgroundColor: AppColorConstants.secondaryContainer,
            child: Text(
              name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'B',
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.primary,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                if (cleanRole.isNotEmpty)
                  Text(
                    cleanRole,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.primary,
                    ),
                  ),
                Text(
                  '$specialty · $rating★',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverlayCircleButton extends StatelessWidget {
  const _OverlayCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconColor = AppColorConstants.textPrimary,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: AppColorConstants.shadowMedium,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 42.r,
            height: 42.r,
            child: Icon(icon, size: 22.r, color: iconColor),
          ),
        ),
      ),
    );
  }
}

class _OfferingBadge extends StatelessWidget {
  const _OfferingBadge({required this.offering});

  final SalonOffering offering;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54.r,
            height: 54.r,
            decoration: const BoxDecoration(
              color: AppColorConstants.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              offering.icon,
              size: 24.r,
              color: AppColorConstants.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            offering.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              color: AppColorConstants.textSecondary,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
