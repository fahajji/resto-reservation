import 'dart:async';
import 'package:flutter/material.dart'; // 💡 Ajouté pour debugPrint
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:prbd_2526_g01/core/services/reset_api.dart';
import 'package:prbd_2526_g01/core/services/security_api.dart';
import 'package:prbd_2526_g01/core/tools/params.dart';
import 'package:prbd_2526_g01/models/security.dart';

/// Provider global gérant l'état d'authentification (jeton JWT) de l'utilisateur.
final securityProvider = AsyncNotifierProvider<SecurityNotifier, String?>(
      () => SecurityNotifier(),
);

class SecurityNotifier extends AsyncNotifier<String?> {

  /// Initialise le provider en récupérant le jeton d'authentification stocké localement.
  @override
  Future<String?> build() async {
    try {
      state = AsyncData(Params.getValue('token'));
      return state.value;
    } catch (e, st) {
      debugPrint('Erreur lors du build de SecurityNotifier : $e\n$st');
      return null;
    }
  }

  /// Authentifie l'utilisateur auprès de l'API avec son email et mot de passe, puis sauvegarde son token.
  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      var token = await Security.login(email, password);
      Params.setValue('token', token);
      state = AsyncData(token);
    } catch (e, st) {
      // 💡 Conforme prof : Journalisation en console de l'échec de connexion avec stack trace
      debugPrint('Erreur SecurityNotifier login : $e\n$st');
      state = AsyncError(
        "Something went wrong!\nPlease try again later.",
        st,
      );
    }
  }

  /// Déconnecte l'utilisateur en purgeant le jeton stocké et en réinitialisant l'état du provider.
  void logout() {
    Params.clearValue('token');
    state = const AsyncData(null);
  }

  /// Getter indiquant si un utilisateur est actuellement authentifié.
  bool get isLoggedIn => loggedUser != null;

  /// Getter récupérant l'identifiant (email) de l'utilisateur connecté depuis le token JWT.
  String? get loggedUser {
    return _getUserFromToken(state.value);
  }

  /// Getter extrayant le nom complet de l'utilisateur encodé dans le token JWT.
  String? get loggedUserName {
    if (state.value == null) return null;
    try {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(state.value!);
      return decodedToken['name'];
    } catch (e, st) {
      debugPrint('Erreur décodage nom token : $e\n$st');
      return null;
    }
  }

  /// Extrait la revendication 'sub' (sujet/email) d'un jeton JWT fourni.
  static String? _getUserFromToken(String? token) {
    if (token == null) return null;
    try {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      return decodedToken['sub'];
    } catch (e, st) {
      debugPrint('Erreur décodage sub token : $e\n$st');
      return null;
    }
  }

  /// Getter validant si l'utilisateur connecté possède le rôle de manager.
  bool get isManager => _getRoleFromToken(state.value) == 'manager';

  /// Extrait le rôle de l'utilisateur depuis un jeton JWT fourni.
  static String? _getRoleFromToken(String? token) {
    if (token == null) return null;
    try {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      return decodedToken['role'];
    } catch (e, st) {
      debugPrint('Erreur décodage role token : $e\n$st');
      return null;
    }
  }

  /// Crée un nouveau compte utilisateur (client) et l'authentifie automatiquement après succès.
  Future<void> signup({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    state = const AsyncLoading();
    try {
      await SecurityApi.signup(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
      );
      await login(email, password);
    } catch (e, st) {
      debugPrint('Erreur SecurityNotifier signup : $e\n$st');
      state = AsyncError(e.toString(), st);
      rethrow;
    }
  }

  /// Déclenche une réinitialisation complète de la base de données avec le jeu de données de test (seed).
  Future<void> resetDatabase() async {
    try {
      await ResetApi.resetDatabase();
    } catch (e, st) {
      debugPrint('Erreur SecurityNotifier resetDatabase : $e\n$st');
      throw "Impossible de reset la base de données.";
    }
  }
}