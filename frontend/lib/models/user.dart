import 'package:prbd_2526_g01/core/services/security_api.dart';
import 'package:prbd_2526_g01/models/security.dart';

class User {

  static String? validateFullName(String? fullName) {
    if (fullName == null || fullName.trim().isEmpty) {
      return 'Le nom est requis';
    } else if (fullName.trim().length < 3) {
      return 'Le nom complet doit contenir au moins 3 caractères';
    } else {
      return null;
    }
  }

  static String? validateEmail(String? email) {
    if (email == null || email.trim().isEmpty) return 'L\'email est requis';
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!emailRegex.hasMatch(email.trim())) return 'Veuillez entrer une adresse email valide';
    return null;
  }

  static Future<String?> validateFullNameUnicity(String? value) async {
    if (value == null || value.trim().isEmpty) return null;
    var isAvailable = await SecurityApi.isFullNameAvailable(value.trim());
    return isAvailable ? null : 'Ce nom complet est déjà utilisé';
  }

  static Future<String?> validateEmailUnicity(String? value) async {
    if (value == null || value.trim().isEmpty) return null;
    var isAvailable = await Security.checkEmailAvailable(email: value.trim());
    return isAvailable ? null : 'Ce mail est déjà utilisé';
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Veuillez entrer un mot de passe';

    if (value.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caractères';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) return 'Veuillez confirmer votre mot de passe';
    if (value != password) return 'Les deux mots de passe doivent être identiques';
    return null;
  }
}