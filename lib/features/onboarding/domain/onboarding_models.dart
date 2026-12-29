/// Slide content for the onboarding carousel.
class OnboardingSlideData {
  const OnboardingSlideData({
    required this.title,
    required this.description,
    required this.badgeLabel,
  });

  final String title;
  final String description;
  final String badgeLabel;
}

/// Business profile information captured during onboarding setup.
class OnboardingBusinessProfile {
  const OnboardingBusinessProfile({
    this.businessName = '',
    this.businessEmail = '',
    this.businessPhone = '',
    this.businessAddress = '',
    this.category = 'Retail & Shop',
  });

  final String businessName;
  final String businessEmail;
  final String businessPhone;
  final String businessAddress;
  final String category;

  OnboardingBusinessProfile copyWith({
    String? businessName,
    String? businessEmail,
    String? businessPhone,
    String? businessAddress,
    String? category,
  }) {
    return OnboardingBusinessProfile(
      businessName: businessName ?? this.businessName,
      businessEmail: businessEmail ?? this.businessEmail,
      businessPhone: businessPhone ?? this.businessPhone,
      businessAddress: businessAddress ?? this.businessAddress,
      category: category ?? this.category,
    );
  }
}
