import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/payment_success_badge.dart';

/// Confirmation screen displayed immediately after a booking payment succeeds.
class PaymentSuccessView extends StatefulWidget {
  const PaymentSuccessView({super.key});

  @override
  State<PaymentSuccessView> createState() => _PaymentSuccessViewState();
}

class _PaymentSuccessViewState extends State<PaymentSuccessView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _animationStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_animationStarted) return;
    _animationStarted = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _CircleBackButton(onTap: Get.back<void>),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PaymentSuccessBadge(progress: _controller),
                      const SizedBox(height: 12),
                      _StaggeredEntrance(
                        controller: _controller,
                        start: 0.44,
                        end: 0.78,
                        beginOffsetY: 14,
                        child: const Text(
                          'Payment Successful!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.headingLarge,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _StaggeredEntrance(
                        controller: _controller,
                        start: 0.54,
                        end: 0.88,
                        beginOffsetY: 14,
                        child: const Text(
                          'Your Booking has been successfully done',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.label,
                            color: AppColorConstants.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _StaggeredEntrance(
              controller: _controller,
              start: 0.64,
              end: 1.0,
              beginOffsetY: 18,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      onPressed: () =>
                          Get.toNamed(AppRoutes.customerBookingTicket),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        minimumSize: const Size.fromHeight(54),
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      child: const Text(
                        'View E-Receipt',
                        style: TextStyle(
                          fontSize: AppFontSizes.button,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            Get.offAllNamed(AppRoutes.customerShell),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColorConstants.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                        child: const Text(
                          'Back to home',
                          style: TextStyle(
                            fontSize: AppFontSizes.button,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Back',
      button: true,
      child: Material(
        color: AppColorConstants.white,
        shape: const CircleBorder(
          side: BorderSide(color: AppColorConstants.border),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: const SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: AppColorConstants.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _StaggeredEntrance extends StatelessWidget {
  const _StaggeredEntrance({
    required this.controller,
    required this.start,
    required this.end,
    required this.beginOffsetY,
    required this.child,
  });

  final AnimationController controller;
  final double start;
  final double end;
  final double beginOffsetY;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, beginOffsetY * (1.0 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
