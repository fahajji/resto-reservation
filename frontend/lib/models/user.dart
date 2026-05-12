import 'package:prbd_2526_g01/models/security.dart';

class User {
  static String? validateFullName(String? full_name) {
    if (full_name == null || full_name.isEmpty) {
      return 'required';
    } else if (full_name.length < 3) {
      return 'must be at least 3 characters';
    } else {
      return null;
    }
  }

  static Future<String?> validateEmailUnicity(String? value) async {
    var res = await Security.checkEmailAvailable(email: value?.trim());
    return res ? null : 'not available';
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'required';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String? password) {
    String? passwordError = validatePassword(value);
    if (passwordError != null) return passwordError;
    if (value != password) return 'passwords do not match';
    return null;
  }
}