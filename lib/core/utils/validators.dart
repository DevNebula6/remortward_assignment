abstract final class Validators {
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phoneRegex = RegExp(r'^\+?[0-9 ]{7,15}$');

  static String? required(String? value, String field) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, 'Email');
    if (requiredError != null) return requiredError;
    if (!_emailRegex.hasMatch(value!.trim())) return 'Enter a valid email';
    return null;
  }

  static String? phone(String? value) {
    final requiredError = required(value, 'Contact number');
    if (requiredError != null) return requiredError;
    if (!_phoneRegex.hasMatch(value!.trim())) {
      return 'Enter a valid contact number';
    }
    return null;
  }
}
