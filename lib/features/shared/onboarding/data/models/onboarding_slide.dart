/// Visual variant rendered in the upper artwork area of an onboarding slide.
enum OnboardingVisualType {
  stylistsIllustration,
  bookingIllustration,
  chatIllustration,
}

/// Immutable content definition for a single onboarding slider page.
final class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.subtitle,
    required this.visualType,
  });

  final String title;
  final String subtitle;
  final OnboardingVisualType visualType;

  /// Default three-slide onboarding sequence for NAIYO.
  static const List<OnboardingSlide> defaultSlides = [
    OnboardingSlide(
      title: 'Discover Nearby Beauty\nHavens',
      subtitle: 'Unlock the beauty secrets hidden in your neighborhood!',
      visualType: OnboardingVisualType.stylistsIllustration,
    ),
    OnboardingSlide(
      title: 'Effortless Appointments\nBookings',
      subtitle:
          'Pick your dream salon, choose your preferred date, and secure your spot in a few taps.',
      visualType: OnboardingVisualType.bookingIllustration,
    ),
    OnboardingSlide(
      title: 'Connect and Converse with\nSalons',
      subtitle: 'Real-time chats for effortless beauty consultations.',
      visualType: OnboardingVisualType.chatIllustration,
    ),
  ];
}
