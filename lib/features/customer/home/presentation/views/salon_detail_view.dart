import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/customer/home/data/models/studio_category.dart';
import 'package:naiyo/features/customer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/home_banner_image.dart';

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
  final List<_SalonReview> _reviews = [
    const _SalonReview(
      author: 'Rohan K.',
      rating: 5,
      comment: 'Cleanest fade in SoHo and zero wait time with Chair Sync.',
      dateLabel: '2 days ago',
    ),
    const _SalonReview(
      author: 'Daniel B.',
      rating: 5,
      comment: 'Hot towel beard ritual was super relaxing. Worth every dollar.',
      dateLabel: 'Last week',
    ),
  ];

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

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studio = _resolveStudio();
    if (studio == null) {
      return Scaffold(
        backgroundColor: AppColorConstants.cardSurface,
        appBar: AppBar(title: const Text('Details')),
        body: const Center(
          child: Text('Salon details are unavailable.'),
        ),
      );
    }

    final images = studio.imagesForCategory(_activeCategory());
    final offerings = _resolveOfferings(studio);
    final subtitle = studio.subtitle.isNotEmpty
        ? studio.subtitle
        : studio.categories
            .where((c) => c != StudioCategory.all)
            .map((c) => c.label)
            .join(' & ');
    final reviewLabel = studio.reviewCount > 0
        ? '(${studio.reviewCount} reviews)'
        : '(${studio.distanceMiles.toStringAsFixed(1)} mi away)';
    final locationLabel = studio.address.isNotEmpty
        ? studio.address
        : '${studio.distanceMiles.toStringAsFixed(1)} mi away · Next slot ${studio.nextSlot}';
    final aboutText = studio.about.isNotEmpty
        ? studio.about
        : '${studio.name} offers tailored grooming, clean fades, and relaxing '
            'studio care with transparent pricing and live chair availability.';

    return Scaffold(
      backgroundColor: AppColorConstants.cardSurface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroSection(context, studio, images),
            Transform.translate(
              offset: const Offset(0, -_sheetOverlap),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColorConstants.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            studio.name,
                            style: const TextStyle(
                              fontSize: AppFontSizes.heading,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                              height: 1.18,
                            ),
                          ),
                        ),
                        if (studio.isVerified) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.verified_rounded,
                            size: 20,
                            color: AppColorConstants.verifiedGreen,
                          ),
                        ],
                      ],
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: AppFontSizes.body,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: AppColorConstants.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          studio.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: AppFontSizes.body,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          reviewLabel,
                          style: const TextStyle(
                            fontSize: AppFontSizes.body,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 17,
                          color: AppColorConstants.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            locationLabel,
                            style: const TextStyle(
                              fontSize: AppFontSizes.body,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showDirectionsSheet(
                              context,
                              locationLabel,
                            ),
                            icon: const Icon(Icons.directions_outlined, size: 17),
                            label: const Text('Directions'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColorConstants.textPrimary,
                              side: const BorderSide(
                                color: AppColorConstants.border,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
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
                            icon: const Icon(Icons.share_outlined, size: 17),
                            label: const Text('Share'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColorConstants.textPrimary,
                              side: const BorderSide(
                                color: AppColorConstants.border,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'What We Offer',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: offerings
                          .map(
                            (offering) => Expanded(
                              child: _OfferingBadge(offering: offering),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'About Salon',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      aboutText,
                      style: const TextStyle(
                        fontSize: AppFontSizes.body,
                        color: AppColorConstants.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Service Menu',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _MenuServiceTile(
                      title: 'Atelier Cut & Beard',
                      subtitle: '45 min · Shear cut & hot towel razor',
                      priceLabel: '\$48.00',
                      onBook: () => Get.toNamed<void>(
                        AppRoutes.customerBooking,
                        arguments: {
                          'studio': studio,
                          'serviceName': 'Atelier Cut & Beard',
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    _MenuServiceTile(
                      title: 'Signature Skin Fade',
                      subtitle: '35 min · Zero-gap fade & scalp wash',
                      priceLabel: '\$38.00',
                      onBook: () => Get.toNamed<void>(
                        AppRoutes.customerBooking,
                        arguments: {
                          'studio': studio,
                          'serviceName': 'Signature Skin Fade',
                        },
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Meet Our Barbers',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        Expanded(
                          child: _BarberMiniCard(
                            name: 'Julien M.',
                            specialty: 'Master Fade',
                            rating: '4.9',
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _BarberMiniCard(
                            name: 'Elena V.',
                            specialty: 'Editorial Cut',
                            rating: '4.8',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Client Reviews',
                            style: TextStyle(
                              fontSize: AppFontSizes.heading,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _openWriteReviewSheet(context),
                          child: const Text(
                            'Write Review',
                            style: TextStyle(
                              fontSize: AppFontSizes.body,
                              fontWeight: FontWeight.w600,
                              color: AppColorConstants.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ..._reviews.map(
                      (review) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColorConstants.surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  review.author,
                                  style: const TextStyle(
                                    fontSize: AppFontSizes.body,
                                    fontWeight: FontWeight.w700,
                                    color: AppColorConstants.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${review.rating}★',
                                  style: const TextStyle(
                                    fontSize: AppFontSizes.caption,
                                    fontWeight: FontWeight.w700,
                                    color: AppColorConstants.accent,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  review.dateLabel,
                                  style: const TextStyle(
                                    fontSize: AppFontSizes.caption,
                                    color: AppColorConstants.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              review.comment,
                              style: const TextStyle(
                                fontSize: AppFontSizes.body,
                                color: AppColorConstants.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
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
      height: _heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (images.length <= 1)
            HomeBannerImage(
              imagePath: images.isEmpty ? null : images.first,
              height: _heroHeight,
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
                height: _heroHeight,
                borderRadius: BorderRadius.zero,
                fallbackIcon: Icons.storefront_rounded,
                fallbackLabel: studio.name,
                showBottomScrim: false,
              ),
            ),
          if (images.length > 1)
            Positioned(
              bottom: _sheetOverlap + 12,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (index) {
                    final isActive = index == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 6,
                      width: isActive ? 16 : 6,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColorConstants.white
                            : AppColorConstants.white.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(4),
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
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _OverlayCircleButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: 'Back',
                      onTap: () => Get.back<void>(),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColorConstants.white.withValues(alpha: 0.86),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Details',
                        style: TextStyle(
                          fontSize: AppFontSizes.heading,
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
          iconColor:
              isFav ? AppColorConstants.primary : AppColorConstants.textPrimary,
          tooltip: 'Favorite salon',
          onTap: () => _toggleFavorite(studioId),
        );
      });
    }

    final isFav = _isFavorite(studioId);
    return _OverlayCircleButton(
      icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      iconColor:
          isFav ? AppColorConstants.primary : AppColorConstants.textPrimary,
      tooltip: 'Favorite salon',
      onTap: () => _toggleFavorite(studioId),
    );
  }

  Widget _buildBottomBar(SalonStudio studio) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        border: const Border(
          top: BorderSide(color: AppColorConstants.border),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
          child: Row(
            children: [
              Text(
                '\$${studio.startingPrice}',
                style: const TextStyle(
                  fontSize: AppFontSizes.heading,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Get.toNamed(
                    AppRoutes.customerBooking,
                    arguments: studio,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Book Now',
                    style: TextStyle(
                      fontSize: AppFontSizes.body,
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

  List<SalonOffering> _resolveOfferings(SalonStudio studio) {
    if (studio.offerings.isNotEmpty) {
      return studio.offerings.take(4).toList();
    }
    return const [
      SalonOffering(label: 'Precision Cut', icon: Icons.content_cut_rounded),
      SalonOffering(label: 'Beard Trim', icon: Icons.face_retouching_natural),
      SalonOffering(label: 'Hot Towel', icon: Icons.water_drop_outlined),
      SalonOffering(label: 'Style Finish', icon: Icons.auto_awesome_outlined),
    ];
  }

  void _showDirectionsSheet(BuildContext context, String address) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Studio Location',
                style: TextStyle(
                  fontSize: AppFontSizes.heading,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                address,
                style: const TextStyle(
                  fontSize: AppFontSizes.body,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: address));
                  if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(content: Text('Address copied for maps')),
                      );
                  }
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy Address'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openWriteReviewSheet(BuildContext context) {
    final commentCtrl = TextEditingController();
    var rating = 5;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              20,
              22,
              24 + MediaQuery.of(sheetCtx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Share Your Review',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final stars = i + 1;
                    return IconButton(
                      onPressed: () => setModalState(() => rating = stars),
                      icon: Icon(
                        stars <= rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: AppColorConstants.accent,
                        size: 30,
                      ),
                    );
                  }),
                ),
                TextField(
                  controller: commentCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'How was your haircut or beard experience?',
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final text = commentCtrl.text.trim();
                    if (text.isNotEmpty) {
                      setState(() {
                        _reviews.insert(
                          0,
                          _SalonReview(
                            author: 'You',
                            rating: rating,
                            comment: text,
                            dateLabel: 'Just now',
                          ),
                        );
                      });
                    }
                    Navigator.of(sheetCtx).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text('Submit Review'),
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(commentCtrl.dispose);
  }
}

class _SalonReview {
  const _SalonReview({
    required this.author,
    required this.rating,
    required this.comment,
    required this.dateLabel,
  });

  final String author;
  final int rating;
  final String comment;
  final String dateLabel;
}

class _MenuServiceTile extends StatelessWidget {
  const _MenuServiceTile({
    required this.title,
    required this.subtitle,
    required this.priceLabel,
    required this.onBook,
  });

  final String title;
  final String subtitle;
  final String priceLabel;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColorConstants.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: AppFontSizes.caption,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            priceLabel,
            style: const TextStyle(
              fontSize: AppFontSizes.body,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          const SizedBox(width: 10),
          TextButton(
            onPressed: onBook,
            child: const Text('Select'),
          ),
        ],
      ),
    );
  }
}

class _BarberMiniCard extends StatelessWidget {
  const _BarberMiniCard({
    required this.name,
    required this.specialty,
    required this.rating,
  });

  final String name;
  final String specialty;
  final String rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColorConstants.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColorConstants.secondaryContainer,
            child: Text(
              name[0],
              style: const TextStyle(
                fontSize: AppFontSizes.body,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                Text(
                  '$specialty · $rating★',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppFontSizes.caption,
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
            width: 42,
            height: 42,
            child: Icon(
              icon,
              size: 22,
              color: iconColor,
            ),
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
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: AppColorConstants.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              offering.icon,
              size: 24,
              color: AppColorConstants.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            offering.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: AppFontSizes.caption,
              color: AppColorConstants.textSecondary,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
