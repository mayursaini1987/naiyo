import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/features/consumer/home/data/models/promo_offer.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/featured_offer_card.dart';

class FeaturedOfferCarousel extends StatefulWidget {
  const FeaturedOfferCarousel({super.key, required this.offers});

  final List<PromoOffer> offers;

  @override
  State<FeaturedOfferCarousel> createState() => _FeaturedOfferCarouselState();
}

class _FeaturedOfferCarouselState extends State<FeaturedOfferCarousel> {
  late final PageController _controller = PageController(viewportFraction: 0.94);
  int _selectedIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.offers.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 330.h,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.offers.length,
            onPageChanged: (index) => setState(() => _selectedIndex = index),
            itemBuilder: (context, index) {
              final offer = widget.offers[index];
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: FeaturedOfferCard(
                  offer: offer,
                  onCodeTap: () async {
                    final code = offer.promoCode.trim();
                    if (code.isEmpty) return;
                    await Clipboard.setData(ClipboardData(text: code));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Promo code copied')),
                    );
                  },
                ),
              );
            },
          ),
        ),
        if (widget.offers.length > 1) ...[
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(widget.offers.length, (index) {
              final selected = index == _selectedIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                width: selected ? 18.w : 6.w,
                height: 6.h,
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFF3154B5) : const Color(0xFFCAD0DC),
                  borderRadius: BorderRadius.circular(8.r),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}
