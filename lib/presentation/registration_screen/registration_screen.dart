import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:sizer/sizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/client_types.dart';
import '../../core/notifications/push_notification_service.dart';
import '../../core/supabase/supabase_config.dart';
import '../authentication_screen/widgets/social_login_widget.dart';
import './email_otp_verification_screen.dart';

/// Écran d'inscription pour les clients (hôtel, hôpital, entreprise,
/// particulier), en 2 étapes :
/// 1) Identité (secteur, nom, prénom, société, certification 18 ans+)
/// 2) Coordonnées (email, téléphone, mot de passe, conditions)
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  // Hébergée sur Cloudflare Pages (site "Akora Fanadiovana", même site
  // que la page d'achat Formation — 25/08, remplace Netlify) :
  // Supabase Storage force le Content-Type des .html de ses buckets
  // publics à text/plain (anti-phishing), inutilisable pour une vraie
  // page web — voir PROJECT_CONTEXT.md, section Formation (01/08).
  static const _privacyPolicyUrl =
      'https://groupe-akora.com/privacy-policy.html';

  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();
  final _pageController = PageController();
  int _currentStep = 0;

  final _lastNameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;
  bool _confirmedAdult = false;
  bool _acceptedTerms = false;
  String _phoneCountryIso = 'MG';

  String _clientType = 'particulier';
  File? _avatarFile;
  bool _isLoading = false;

  late final TapGestureRecognizer _privacyPolicyRecognizer =
      TapGestureRecognizer()
        ..onTap = () => launchUrl(
              Uri.parse(_privacyPolicyUrl),
              mode: LaunchMode.externalApplication,
            );

  @override
  void dispose() {
    _pageController.dispose();
    _lastNameController.dispose();
    _firstNameController.dispose();
    _companyNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _privacyPolicyRecognizer.dispose();
    super.dispose();
  }

  /// Valide un numéro malgache : doit commencer par un préfixe d'opérateur
  /// réel (Yas ex-Telma 034/036/038, Orange 032/037, Airtel 033/035), avec ou sans le
  /// +261, et contenir le bon nombre de chiffres. Pour tout autre pays
  /// choisi dans le menu déroulant, on applique juste une validation
  /// générique par longueur.
  String? _validatePhone(String? value, String countryIso) {
    if (value == null || value.trim().isEmpty) {
      return 'Le téléphone est obligatoire';
    }
    final trimmed = value.trim();
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^0-9]'), '');

    if (countryIso == 'MG') {
      final local = digitsOnly.startsWith('261')
          ? '0${digitsOnly.substring(3)}'
          : digitsOnly;
      const validPrefixes = ['032', '033', '034', '035', '036', '037', '038'];
      final isValidMalagasy =
          validPrefixes.any((p) => local.startsWith(p)) && local.length == 10;
      if (!isValidMalagasy) {
        return 'Numéro invalide (ex: 034 XX XXX XX)';
      }
      return null;
    }

    if (digitsOnly.length < 4 || digitsOnly.length > 14) {
      return 'Numéro invalide';
    }
    return null;
  }

  void _goToStep2() {
    if (!_step1FormKey.currentState!.validate()) return;
    // Case à cocher d'auto-déclaration (30/11, simplifie l'inscription) —
    // remplace l'ancien sélecteur de date de naissance complet : même
    // garantie légale (auto-déclaration, pas de vérification réelle dans
    // les deux cas), mais instantané au lieu de faire défiler 100 ans
    // dans un calendrier.
    if (!_confirmedAdult) {
      _showError('Vous devez certifier avoir 18 ans ou plus');
      return;
    }
    setState(() => _currentStep = 1);
    _pageController.animateToPage(
      1,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    setState(() => _avatarFile = File(picked.path));
  }

  /// Upload la photo choisie à l'inscription (si l'utilisateur en a
  /// choisi une) vers le même bucket `avatars` que `profile_tab.dart`
  /// (`_pickAndUploadAvatar`) — ne bloque jamais la création du compte
  /// si l'upload échoue, la photo n'est qu'un bonus optionnel.
  Future<void> _uploadAvatarIfPicked(String userId) async {
    final file = _avatarFile;
    if (file == null) return;
    try {
      final fileName = '$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await SupabaseConfig.client.storage.from('avatars').upload(
            fileName,
            file,
          );
      final url = SupabaseConfig.client.storage
          .from('avatars')
          .getPublicUrl(fileName);
      await SupabaseConfig.client
          .from('profiles')
          .update({'avatar_url': url}).eq('id', userId);
    } catch (_) {}
  }

  void _goToStep1() {
    setState(() => _currentStep = 0);
    _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  /// Inscription en un tap via Google/Facebook (01/12, demande explicite —
  /// référence Claude.ai : "j'ai cliqué juste le bouton continuer avec
  /// Google") : même mécanique OAuth déjà utilisée côté connexion (voir
  /// `authentication_screen.dart` > `_handleSocialLogin`) — Supabase crée
  /// le compte automatiquement au premier usage d'un fournisseur OAuth, il
  /// n'y a pas de distinction connexion/inscription à faire ici. La suite
  /// (navigation vers l'accueil) est gérée par l'écoute `onAuthStateChange`
  /// déjà posée dans `authentication_screen.dart` : cet écran est
  /// atteint depuis là via `Navigator.pushNamed` (pas `pushReplacement`),
  /// donc cet écran-là reste monté en dessous et capte bien l'événement.
  Future<void> _handleSocialSignup(String provider) async {
    HapticFeedback.selectionClick();

    final oauthProvider = switch (provider) {
      'google' => OAuthProvider.google,
      'facebook' => OAuthProvider.facebook,
      _ => null,
    };
    if (oauthProvider == null) return;

    if (!SupabaseConfig.isConfigured) {
      _showError('Connexion au serveur indisponible. Réessayez.');
      return;
    }

    try {
      await SupabaseConfig.client.auth.signInWithOAuth(
        oauthProvider,
        redirectTo: 'io.supabase.akorahub://login-callback/',
      );
    } catch (_) {
      if (!mounted) return;
      _showError('Impossible de lancer la connexion $provider.');
    }
  }

  Future<void> _handleRegister() async {
    if (!_step2FormKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      _showError('Vous devez accepter les conditions d\'utilisation');
      return;
    }

    if (!SupabaseConfig.isConfigured) {
      _showError('Connexion au serveur indisponible. Réessayez plus tard.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await SupabaseConfig.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        emailRedirectTo: 'io.supabase.akorahub://login-callback/',
        data: {
          'full_name':
              '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
                  .trim()
        },
      );

      // Champs du profil à appliquer une fois une session établie —
      // impossible de le faire tout de suite si la confirmation par email
      // est activée (pas encore de session -> RLS refuse l'écriture).
      final pendingProfileUpdate = {
        'first_name': _firstNameController.text.trim(),
        'last_name': _lastNameController.text.trim(),
        'client_type': _clientType,
        'company_name': _companyNameController.text.trim().isEmpty
            ? null
            : _companyNameController.text.trim(),
        'phone': _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
      };

      if (!mounted) return;

      if (response.session == null) {
        // "Confirm email" activé côté Supabase : aucune session tant que
        // le code reçu par email n'est pas saisi. La photo n'est
        // uploadée qu'une fois l'email vérifié (voir
        // EmailOtpVerificationScreen) — pas de session = pas de droit
        // d'écriture sur le bucket `avatars`.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            settings: const RouteSettings(name: '/email-otp-verification'),
            builder: (_) => EmailOtpVerificationScreen(
              email: _emailController.text.trim(),
              pendingProfileUpdate: pendingProfileUpdate,
              avatarFile: _avatarFile,
            ),
          ),
        );
        return;
      }

      // Confirmation par email désactivée côté Supabase : session déjà
      // active, comportement inchangé (connexion immédiate).
      final userId = response.user?.id;
      if (userId != null) {
        await SupabaseConfig.client
            .from('profiles')
            .update(pendingProfileUpdate)
            .eq('id', userId);
        await _uploadAvatarIfPicked(userId);
      }

      HapticFeedback.mediumImpact();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Compte créé avec succès ! Vous êtes connecté.'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      PushNotificationService.onUserSignedIn();

      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/client-home');
    } on AuthException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('Une erreur est survenue. Réessayez.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer un compte'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_currentStep == 1) {
              _goToStep1();
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // --- Barre de progression : étape 1 sur 2 / 2 sur 2 ---
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentStep == 0
                        ? 'Étape 1 sur 2 — Identité'
                        : 'Étape 2 sur 2 — Coordonnées',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 0.8.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _currentStep == 0 ? 0.5 : 1.0,
                      minHeight: 6,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStep1(theme),
                  _buildStep2(theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1(ThemeData theme) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      child: Form(
        key: _step1FormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Bienvenue sur AkoraHub',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 1.h),
            Text(
              'Créez votre compte pour commander et échanger avec la communauté',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),

            // Inscription en un tap (01/12, demande explicite) — voir
            // _handleSocialSignup ci-dessus. Le reste du formulaire devient
            // inutile si ça réussit (redirection automatique vers
            // l'accueil), donc placé tout en haut plutôt qu'en bas.
            SocialLoginWidget(
              onSocialLogin: _handleSocialSignup,
              translations: const {'or_continue_with': 'Ou remplir le formulaire'},
              dividerPosition: SocialLoginDividerPosition.below,
            ),
            SizedBox(height: 3.h),

            // Photo de profil (12/08, demande explicite) : optionnelle —
            // l'imposer bloquerait des inscriptions, uploadée seulement
            // une fois le compte réellement créé (voir _handleRegister /
            // EmailOtpVerificationScreen).
            Center(
              child: GestureDetector(
                onTap: _pickAvatar,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor:
                          theme.colorScheme.primary.withValues(alpha: 0.1),
                      backgroundImage:
                          _avatarFile != null ? FileImage(_avatarFile!) : null,
                      child: _avatarFile == null
                          ? Icon(Icons.person_outline,
                              size: 40, color: theme.colorScheme.primary)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: theme.scaffoldBackgroundColor, width: 2),
                        ),
                        child: Icon(Icons.camera_alt,
                            size: 16, color: theme.colorScheme.onPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 1.h),
            Center(
              child: Text(
                'Ajouter une photo (optionnel)',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            SizedBox(height: 3.h),

            // Type de client — menu déroulant (12/08, demande explicite) :
            // la liste est passée de 4 à 13 secteurs, des puces
            // deviendraient illisibles (voir lib/core/constants/client_types.dart).
            Text('Je suis un(e)...', style: theme.textTheme.labelLarge),
            SizedBox(height: 1.h),
            DropdownButtonFormField<String>(
              initialValue: _clientType,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: kClientTypeOptions
                  .map((type) => DropdownMenuItem(
                        value: type['value'],
                        child: Text(type['label']!),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _clientType = v);
              },
            ),
            SizedBox(height: 3.h),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _lastNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nom'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Requis' : null,
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: TextFormField(
                    controller: _firstNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Prénom'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Requis' : null,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            TextFormField(
              controller: _companyNameController,
              decoration: InputDecoration(
                // Libellé générique (12/08) : avec 13 secteurs possibles
                // (voir kClientTypeOptions), un libellé par secteur serait
                // long à maintenir pour peu de gain.
                labelText: _clientType == 'particulier'
                    ? 'Entreprise (si vous achetez pour '
                        'un compte professionnel)'
                    : 'Nom de l\'établissement / de la société',
              ),
              validator: _clientType != 'particulier'
                  ? (v) => (v == null || v.trim().isEmpty)
                      ? 'Requis pour un compte professionnel'
                      : null
                  : null,
            ),
            SizedBox(height: 2.h),

            // Case à cocher d'auto-déclaration d'âge (30/11, demande
            // explicite : simplifier l'inscription) — remplace l'ancien
            // sélecteur de date de naissance complet, même garantie légale
            // (auto-déclaration) mais instantané.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _confirmedAdult,
                  onChanged: (v) =>
                      setState(() => _confirmedAdult = v ?? false),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 1.5.h),
                    child: Text(
                      'Je certifie avoir 18 ans ou plus',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),

            ElevatedButton(
              onPressed: _goToStep2,
              style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 2.h)),
              child: const Text('Suivant'),
            ),
            SizedBox(height: 2.h),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Déjà un compte ? Se connecter'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2(ThemeData theme) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      child: Form(
        key: _step2FormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Vos coordonnées',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 1.h),
            Text(
              'Pour te connecter et te contacter au sujet de tes commandes',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),

            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Requis';
                if (!v.contains('@')) return 'Email invalide';
                return null;
              },
            ),
            SizedBox(height: 2.h),

            IntlPhoneField(
              initialCountryCode: 'MG',
              decoration: const InputDecoration(
                labelText: 'Téléphone',
                counterText: '',
              ),
              disableLengthCheck: true,
              dropdownIconPosition: IconPosition.trailing,
              onChanged: (phone) {
                _phoneController.text = phone.completeNumber;
                _phoneCountryIso = phone.countryISOCode;
              },
              onCountryChanged: (country) {
                _phoneCountryIso = country.code;
              },
              validator: (phone) =>
                  _validatePhone(phone?.completeNumber, _phoneCountryIso),
            ),
            SizedBox(height: 2.h),

            TextFormField(
              controller: _passwordController,
              obscureText: !_showPassword,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                suffixIcon: IconButton(
                  icon: Icon(_showPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                ),
              ),
              validator: (v) {
                if (v == null || v.length < 8) {
                  return 'Au moins 8 caractères';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _acceptedTerms,
                  onChanged: (v) =>
                      setState(() => _acceptedTerms = v ?? false),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 1.5.h),
                    child: Text.rich(
                      TextSpan(
                        style: theme.textTheme.bodySmall,
                        children: [
                          const TextSpan(
                              text: 'J\'accepte les conditions '
                                  'd\'utilisation et la '),
                          TextSpan(
                            text: 'politique de confidentialité',
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: _privacyPolicyRecognizer,
                          ),
                          const TextSpan(text: ' d\'AkoraHub'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            ElevatedButton(
              onPressed: _isLoading ? null : _handleRegister,
              style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 2.h)),
              child: _isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          theme.colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : const Text('Créer mon compte'),
            ),
            SizedBox(height: 1.5.h),
            TextButton(
              onPressed: _goToStep1,
              child: const Text('Retour'),
            ),
          ],
        ),
      ),
    );
  }
}
