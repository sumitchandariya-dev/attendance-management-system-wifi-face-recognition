class Validators {
  Validators._();

  static String? requiredField(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value) {
    final required = requiredField(value, fieldName: 'Email');
    if (required != null) return required;

    final pattern = RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
    if (!pattern.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value, {int minLength = 8}) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  static String? enrollmentNumber(String? value) {
    final required = requiredField(value, fieldName: 'Enrollment number');
    if (required != null) return required;
    if (value!.trim().length < 3) {
      return 'Enter a valid enrollment number';
    }
    return null;
  }

  static String? phone(String? value) {
    final required = requiredField(value, fieldName: 'Contact number');
    if (required != null) return required;
    final digits = value!.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 10 || digits.length > 15) {
      return 'Enter a valid contact number';
    }
    return null;
  }

  static String? positiveInteger(String? value, {String fieldName = 'Value'}) {
    final required = requiredField(value, fieldName: fieldName);
    if (required != null) return required;
    final number = int.tryParse(value!.trim());
    if (number == null || number <= 0) {
      return '$fieldName must be a positive number';
    }
    return null;
  }
}
