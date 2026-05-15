import 'package:prbd_2526_g01/models/security.dart';

class User {

  static String? validateFullName(String? fullName) {
    if (fullName == null || fullName.isEmpty) {
      return 'required';
    } else if (fullName.length < 3) {
      return 'Le nom complet doit contenir au moins 5 caractères';
    } else {
      return null;
    }
  }

  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) return 'required';
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!emailRegex.hasMatch(email.trim())) return 'Veuillez entrer une adresse email valide';
    return null;
  }

  static Future<String?> validateFullNameUnicity(String? value) async {
    var res = await Security.checkEmailAvailable(email: value?.trim());
    return res ? null : 'Ce nom complet est déjà utilisé';
  }

  static Future<String?> validateEmailUnicity(String? value) async {
    var res = await Security.checkEmailAvailable(email: value?.trim());
    return res ? null : 'Ce mail est déjà utilisé';
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Veuillez entrez un mot de passe';
    final regex = RegExp(
        r'^(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z\d]).{8,}$'
    );
    if (!regex.hasMatch(value)) {
      return 'Le mot de passe doit contenir au moins 8 caractères';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String? password) {
    String? passwordError = validatePassword(value);
    if (passwordError != null) return passwordError;
    if (value != password) return 'Les deux mots de passe doivent être identiques';
    return null;
  }
}