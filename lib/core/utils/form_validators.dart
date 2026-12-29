/// Reusable form validation and formatting helpers.
abstract final class FormValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String? validateRequired(
    String? value, {
    String fieldName = 'This field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateFullName(String? value) {
    final requiredError = validateRequired(value, fieldName: 'Full name');
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 2) {
      return 'Enter at least 2 characters';
    }
    return null;
  }

  static String? validateBusinessName(String? value) {
    final requiredError = validateRequired(value, fieldName: 'Business name');
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 2) {
      return 'Enter a valid business name';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final requiredError = validateRequired(value, fieldName: 'Email address');
    if (requiredError != null) return requiredError;
    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validateMobileNumber(String? value) {
    final requiredError = validateRequired(value, fieldName: 'Mobile number');
    if (requiredError != null) return requiredError;
    final digitsOnly = value!.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    if (!RegExp(r'^\d{10,15}$').hasMatch(digitsOnly)) {
      return 'Enter a valid 10 to 15 digit mobile number';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final requiredError = validateRequired(value, fieldName: 'Password');
    if (requiredError != null) return requiredError;
    final trimmed = value!;
    if (trimmed.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(trimmed) ||
        !RegExp(r'\d').hasMatch(trimmed)) {
      return 'Include at least 1 letter and 1 number';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final requiredError = validateRequired(
      value,
      fieldName: 'Confirm password',
    );
    if (requiredError != null) return requiredError;
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Masks an email address for display (e.g. `ra***@adsscope.com`).
  static String maskEmail(String email) {
    final trimmed = email.trim();
    final atIndex = trimmed.indexOf('@');
    if (atIndex <= 0 || atIndex == trimmed.length - 1) {
      return trimmed;
    }
    final local = trimmed.substring(0, atIndex);
    final domain = trimmed.substring(atIndex);
    final visibleCount = local.length <= 2 ? 1 : 2;
    return '${local.substring(0, visibleCount)}***$domain';
  }
}
