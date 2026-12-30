import 'dart:async';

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
import 'package:naiyo/features/consumer/home/data/models/studio_details.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_review.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/grouped_services_accordion.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/home_banner_image.dart';

/// Saloon Detail screen displaying hero imagery, ratings, location, quick
/// actions, filterable service menu, barbers, reviews, and a Book Now CTA.
class SalonDetailView extends StatefulWidget {
  const SalonDetailView({super.key, this.studio});

  final SalonStudio? studio;

  @override
  State<SalonDetailView> createState() => _SalonDetailViewState();
}

enum _SalonDetailTab {
  services('Services'),
  barbers('Barbers'),
  reviews('Reviews');

  const _SalonDetailTab(this.label);

  final String label;
}

class _SalonDetailViewState extends State<SalonDetailView> {
  static const double _heroHeight = 210;
  static const Duration _autoScrollInterval = Duration(seconds: 10);
  static const Duration _autoScrollDuration = Duration(milliseconds: 450);
  static const String _allFilter = 'All';

  final PageController _pageController = PageController();
  int _currentPage = 0;
  int _autoScrollItemCount = 0;
  Timer? _autoScrollTimer;
  bool _localFavorite = false;
  String? _requestedStudioId;
  _SalonDetailTab _selectedTab = _SalonDetailTab.services;
  String _selectedCategoryFilter = _allFilter;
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

  void _syncAutoScroll(int itemCount) {
    if (itemCount == _autoScrollItemCount) return;
    _autoScrollItemCount = itemCount;
    if (_currentPage >= itemCount) {
      _currentPage = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      });
    }
    _restartAutoScroll(itemCount);
  }

  void _restartAutoScroll(int itemCount) {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
    if (itemCount < 2) return;

    _autoScrollTimer = Timer.periodic(_autoScrollInterval, (_) {
      if (!mounted || !_pageController.hasClients || _autoScrollItemCount < 2) {
        return;
      }
      final nextIndex = (_currentPage + 1) % _autoScrollItemCount;
      _pageController.animateToPage(
        nextIndex,
        duration: _autoScrollDuration,
        curve: Curves.easeInOut,
      );
    });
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

  List<String> _buildCategoryFilters(List<SalonServiceItem> services) {
    final filters = <String>[_allFilter];
    for (final service in services) {
      final key = GroupedServicesAccordion.subCategoryKeyOf(service);
      if (!filters.contains(key)) {
        filters.add(key);
      }
    }
    return filters;
  }

  List<SalonServiceItem> _filterServices(
    List<SalonServiceItem> services,
    List<String> availableFilters,
  ) {
    final activeFilter = availableFilters.contains(_selectedCategoryFilter)
        ? _selectedCategoryFilter
        : _allFilter;
    if (activeFilter == _allFilter) return services;
    return services
        .where(
          (service) =>
              GroupedServicesAccordion.subCategoryKeyOf(service) ==
              activeFilter,
        )
        .toList(growable: false);
  }

  String _formatPrice(double value) {
    return value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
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
        appBar: AppBar(
          backgroundColor: AppColorConstants.cardSurface,
          elevation: 0,
          centerTitle: true,
          title: const Text('Details'),
        ),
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
    final categoryFilters = _buildCategoryFilters(services);
    final activeFilter = categoryFilters.contains(_selectedCategoryFilter)
        ? _selectedCategoryFilter
        : _allFilter;
    final filteredServices = _filterServices(services, categoryFilters);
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
    final images = details != null
        ? details.studio.sliderImages
        : studio.resolvedSliderImages;
    _syncAutoScroll(images.length);
    final locationLabel = studio.address.isNotEmpty
        ? studio.address
        : '${studio.distanceKm.toStringAsFixed(1)} km away • Next slot ${studio.nextSlot}';
    final phoneNumber = (details?.studio.phone.trim().isNotEmpty ?? false)
        ? details!.studio.phone.trim()
        : studio.phone.trim();
    final ratingBadgeLabel = studio.rating > 0
        ? '${studio.rating.toStringAsFixed(1)} • ${studio.distanceKm.toStringAsFixed(1)} km away'
        : 'New • ${studio.distanceKm.toStringAsFixed(1)} km away';

    return Scaffold(
      backgroundColor: AppColorConstants.cardSurface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(studio.id),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 18.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 6.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18.w),
                      child: _buildHeroCard(studio, images),
                    ),
                    SizedBox(height: 16.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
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
                                          height: 1.2,
                                        ),
                                      ),
                                    ),
                                    if (studio.isVerified) ...[
                                      SizedBox(width: 6.w),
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
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColorConstants.creamBadge,
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      size: 14.r,
                                      color: AppColorConstants.espresso,
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      ratingBadgeLabel,
                                      style: TextStyle(
                                        fontSize: AppFontSizes.caption.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColorConstants.espresso,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(top: 1.h),
                                child: Icon(
                                  Icons.location_on_outlined,
                                  size: 16.r,
                                  color: AppColorConstants.textSecondary,
                                ),
                              ),
                              SizedBox(width: 5.w),
                              Expanded(
                                child: Text(
                                  locationLabel,
                                  style: TextStyle(
                                    fontSize: AppFontSizes.caption.sp,
                                    color: AppColorConstants.textSecondary,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 14.h),
                          Row(
                            children: [
                              Expanded(
                                child: _ActionPillButton(
                                  icon: Icons.directions_rounded,
                                  label: 'Directions',
                                  onTap: () => _showDirectionsSheet(
                                    context,
                                    locationLabel,
                                  ),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _ActionPillButton(
                                  icon: Icons.share_outlined,
                                  label: 'Share',
                                  onTap: () async {
                                    await Clipboard.setData(
                                      ClipboardData(
                                        text:
                                            'https://naiyo.app/studio/${studio.id}',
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
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _ActionPillButton(
                                  icon: Icons.call_outlined,
                                  label: 'Call',
                                  onTap: () => _showCallSheet(
                                    context,
                                    studio.name,
                                    phoneNumber,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 18.h),
                          _SalonDetailSegmentedTabs(
                            selectedTab: _selectedTab,
                            onSelect: (tab) =>
                                setState(() => _selectedTab = tab),
                          ),
                        ],
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: KeyedSubtree(
                        key: ValueKey<_SalonDetailTab>(_selectedTab),
                        child: switch (_selectedTab) {
                          _SalonDetailTab.services => _buildServicesTab(
                            studio: studio,
                            details: details,
                            services: services,
                            categoryFilters: categoryFilters,
                            activeFilter: activeFilter,
                            filteredServices: filteredServices,
                            isLoadingDetails: isLoadingDetails,
                          ),
                          _SalonDetailTab.barbers => _buildBarbersTab(
                            studio: studio,
                            services: services,
                            barbers: barbers,
                          ),
                          _SalonDetailTab.reviews => _buildReviewsTab(
                            context: context,
                            studio: studio,
                            reviews: reviews,
                          ),
                        },
                      ),
                    ),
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

  Widget _buildServicesTab({
    required SalonStudio studio,
    required StudioDetails? details,
    required List<SalonServiceItem> services,
    required List<String> categoryFilters,
    required String activeFilter,
    required List<SalonServiceItem> filteredServices,
    required bool isLoadingDetails,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (categoryFilters.length > 1) ...[
          SizedBox(height: 18.h),
          SizedBox(
            height: 36.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              itemCount: categoryFilters.length,
              separatorBuilder: (_, _) => SizedBox(width: 8.w),
              itemBuilder: (_, index) {
                final label = categoryFilters[index];
                final isSelected = label == activeFilter;
                return _CategoryFilterChip(
                  label: label,
                  isSelected: isSelected,
                  onTap: () => setState(() => _selectedCategoryFilter = label),
                );
              },
            ),
          ),
        ],
        SizedBox(height: 20.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Service Menu',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 3.h),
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
                  (Get.find<CustomerHomeController>().studioDetailsError.value ??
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
                  services: filteredServices,
                  selectedServiceIds: _selectedServicesById.keys.toSet(),
                  onToggleService: _toggleServiceSelection,
                  singleGroupTitle: activeFilter == _allFilter
                      ? 'All Services'
                      : null,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBarbersTab({
    required SalonStudio studio,
    required List<SalonServiceItem> services,
    required List<BarberProfile> barbers,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Meet Our Barbers',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
              if (barbers.isNotEmpty)
                TextButton(
                  onPressed: () => Get.toNamed<void>(
                    AppRoutes.customerSalonBarbers,
                    arguments: {
                      'barbers': barbers,
                      'studio': studio,
                      'services': services,
                      'selectedServices': _selectedServicesById.values.toList(
                        growable: false,
                      ),
                    },
                  ),
                  child: Text(
                    'View All',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.primary,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          if (barbers.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: AppColorConstants.sandBackground,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColorConstants.border),
              ),
              child: Text(
                'Stylists will be assigned at check-in.',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            )
          else
            ...barbers.map(
              (barber) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: _BarberCard(
                  barber: barber,
                  onTap: () => Get.toNamed<void>(
                    AppRoutes.customerBarberProfile,
                    arguments: {
                      'barber': barber,
                      'studio': studio,
                      'services': services,
                      'selectedServices': _selectedServicesById.values.toList(
                        growable: false,
                      ),
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReviewsTab({
    required BuildContext context,
    required SalonStudio studio,
    required List<StudioReview> reviews,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                onPressed: () => _openWriteReviewSheet(context, studio.id),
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
                color: AppColorConstants.sandBackground,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColorConstants.border),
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
                  color: AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: AppColorConstants.border),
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
        ],
      ),
    );
  }

  Widget _buildTopBar(String studioId) {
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
            'Details',
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          _buildFavoriteButton(studioId),
        ],
      ),
    );
  }

  Widget _buildHeroCard(SalonStudio studio, List<String> images) {
    return Container(
      height: _heroHeight.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColorConstants.sandBackground,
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
      clipBehavior: Clip.antiAlias,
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
            NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is UserScrollNotification) {
                  _restartAutoScroll(images.length);
                }
                return false;
              },
              child: PageView.builder(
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
            ),
          if (images.length > 1)
            Positioned(
              bottom: 10.h,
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
                            ? AppColorConstants.primary
                            : AppColorConstants.white.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    );
                  }),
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
        return _HeaderCircleButton(
          icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          iconColor: isFav
              ? AppColorConstants.primary
              : AppColorConstants.espresso,
          tooltip: 'Favorite salon',
          onTap: () => _toggleFavorite(studioId),
        );
      });
    }

    final isFav = _isFavorite(studioId);
    return _HeaderCircleButton(
      icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      iconColor: isFav ? AppColorConstants.primary : AppColorConstants.espresso,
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
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 12.h),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(
                      hasSelection ? '₹${_formatPrice(totalPrice)}' : '₹0',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      '•',
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        hasSelection
                            ? '${selectedServices.length} selected • $totalMinutes min'
                            : 'Select services to book',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              ElevatedButton(
                onPressed: () {
                  if (!hasSelection) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please select service(s) from the list',
                          ),
                        ),
                      );
                    return;
                  }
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
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size(116.w, 44.h),
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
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

  void _showCallSheet(
    BuildContext context,
    String studioName,
    String phoneNumber,
  ) {
    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Phone number is not available for this studio yet.'),
          ),
        );
      return;
    }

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
                'Call $studioName',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                phoneNumber,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              SizedBox(height: 16.h),
              ElevatedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: phoneNumber));
                  if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Phone number copied!'),
                        ),
                      );
                  }
                },
                icon: Icon(Icons.copy_rounded, size: 18.r),
                label: const Text('Copy Phone Number'),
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

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconColor = AppColorConstants.espresso,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color iconColor;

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
            child: Icon(icon, size: 21.r, color: iconColor),
          ),
        ),
      ),
    );
  }
}

class _ActionPillButton extends StatelessWidget {
  const _ActionPillButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.creamBadge,
      borderRadius: BorderRadius.circular(22.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22.r),
        child: Container(
          height: 38.h,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16.r, color: AppColorConstants.espresso),
              SizedBox(width: 5.w),
              Flexible(
                child: Text(
                  label,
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
      ),
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColorConstants.primary
          : AppColorConstants.cardSurface,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: isSelected
                  ? AppColorConstants.primary
                  : AppColorConstants.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? AppColorConstants.white
                  : AppColorConstants.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SalonDetailSegmentedTabs extends StatelessWidget {
  const _SalonDetailSegmentedTabs({
    required this.selectedTab,
    required this.onSelect,
  });

  final _SalonDetailTab selectedTab;
  final ValueChanged<_SalonDetailTab> onSelect;

  @override
  Widget build(BuildContext context) {
    const tabs = _SalonDetailTab.values;
    final selectedIndex = tabs.indexOf(selectedTab);

    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: AppColorConstants.creamBadge,
        borderRadius: BorderRadius.circular(28.r),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / tabs.length;

          return SizedBox(
            height: 40.h,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  left: segmentWidth * selectedIndex,
                  top: 0,
                  bottom: 0,
                  width: segmentWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColorConstants.primary,
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: tabs.map((tab) {
                    final isSelected = tab == selectedTab;
                    return Expanded(
                      child: Semantics(
                        button: true,
                        selected: isSelected,
                        child: Material(
                          color: AppColorConstants.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24.r),
                            onTap: () => onSelect(tab),
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 180),
                                style: TextStyle(
                                  fontSize: AppFontSizes.body.sp,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColorConstants.white
                                      : AppColorConstants.mutedBrown,
                                ),
                                child: Text(
                                  tab.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BarberCard extends StatelessWidget {
  const _BarberCard({required this.barber, this.onTap});

  final BarberProfile barber;
  final VoidCallback? onTap;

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
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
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
                radius: 24.r,
                backgroundColor: AppColorConstants.secondaryContainer,
                backgroundImage: cleanAvatar.startsWith('http')
                    ? NetworkImage(cleanAvatar)
                    : null,
                child: cleanAvatar.startsWith('http')
                    ? null
                    : Text(
                        initial,
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.espresso,
                        ),
                      ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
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
