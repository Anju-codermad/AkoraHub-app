import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/cart_provider.dart';

/// Mesure des publicités Meta (App Events) — demande explicite de Julio
/// (30/11/2026) : savoir si les publicités Facebook/Instagram amènent des
/// installations et des commandes, comme le Pixel Meta du site.
///
/// Règles :
///   - Android uniquement (l'app n'est publiée que sur Google Play ; sur
///     iOS et web rien n'est appelé, la config Meta n'y est pas faite) ;
///   - rien n'est envoyé sans l'accord de l'utilisateur : le SDK Facebook
///     est retenu dans le manifeste (AutoInitEnabled=false,
///     AutoLogAppEventsEnabled=false, AdvertiserIDCollectionEnabled=false)
///     et n'est démarré qu'après « Accepter » (choix gardé, modifiable
///     dans Paramètres) ;
///   - aucune donnée personnelle (nom, téléphone, e-mail) n'est envoyée :
///     seulement produit vu, ajout au panier, début de commande, commande
///     (montant), plus l'installation et l'ouverture de l'app ;
///   - le jeton client Meta vient de la variable FACEBOOK_CLIENT_TOKEN au
///     build (android/app/build.gradle). Sans lui, le SDK ne démarre pas
///     et l'app fonctionne normalement : toutes les erreurs sont avalées.
class MetaAppEvents {
  MetaAppEvents._();

  static const _consentKey = 'meta_app_events_consent'; // granted | denied
  static const currency = 'MGA';
  static final FacebookAppEvents _fb = FacebookAppEvents();
  static bool _enabled = false;

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// `null` tant que l'utilisateur n'a pas répondu.
  static Future<bool?> consent() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final v = prefs.getString(_consentKey);
      return v == null ? null : v == 'granted';
    } catch (_) {
      return null;
    }
  }

  /// Au démarrage de l'app : relance le SDK si l'accord est déjà donné.
  static Future<void> init() async {
    if (!isSupported) return;
    if (await consent() == true) await _start();
  }

  static Future<void> setConsent(bool granted) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_consentKey, granted ? 'granted' : 'denied');
    } catch (_) {}
    if (!isSupported) return;
    if (granted) {
      await _start();
    } else {
      _enabled = false;
      try {
        await _fb.setAutoLogAppEventsEnabled(false);
        await _fb.setAdvertiserIdCollectionEnabled(false);
      } catch (_) {}
    }
  }

  static Future<void> _start() async {
    try {
      await _fb.initializeSdk();
      await _fb.setAdvertiserIdCollectionEnabled(true);
      await _fb.setAutoLogAppEventsEnabled(true);
      _enabled = true;
    } catch (e) {
      // Jeton client absent du build, SDK indisponible… : on reste coupé.
      _enabled = false;
      debugPrint('[MetaAppEvents] désactivé : $e');
    }
  }

  static void _safe(Future<void> Function() call) {
    if (!_enabled) return;
    call().catchError((Object e) => debugPrint('[MetaAppEvents] $e'));
  }

  static void viewContent({required String id, String? name, num? price}) {
    _safe(() => _fb.logViewContent(
          id: id,
          type: 'product',
          currency: currency,
          price: price?.toDouble(),
          parameters: {if (name != null) 'fb_content_name': name},
        ));
  }

  static void addToCart(CartItem item) {
    _safe(() => _fb.logAddToCart(
          id: item.productId,
          type: 'product',
          currency: currency,
          price: item.unitPrice * item.quantity,
          parameters: {'fb_content_name': item.name},
        ));
  }

  static void initiatedCheckout(List<CartItem> cart, double total) {
    _safe(() => _fb.logInitiatedCheckout(
          totalPrice: total,
          currency: currency,
          contentType: 'product',
          contentId: cart.map((i) => i.productId).join(','),
          numItems: cart.fold<int>(0, (s, i) => s + i.quantity),
        ));
  }

  static void purchase(List<CartItem> cart, double total) {
    _safe(() => _fb.logPurchase(
          amount: total,
          currency: currency,
          parameters: {
            'fb_content_type': 'product',
            'fb_content_id': cart.map((i) => i.productId).join(','),
            'fb_num_items': cart.fold<int>(0, (s, i) => s + i.quantity),
          },
        ));
  }
}

/// Demande d'accord, affichée une seule fois (écran d'accueil client).
Future<void> maybeAskMetaConsent(BuildContext context) async {
  if (!MetaAppEvents.isSupported) return;
  if (await MetaAppEvents.consent() != null) return;
  if (!context.mounted) return;
  final granted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: const Text('Mesure des publicités'),
      content: const Text(
        'Nous utilisons l\'outil de mesure de Meta (Facebook, Instagram) pour '
        'savoir si nos publicités sont utiles et vous montrer nos produits. '
        'Aucune donnée comme votre nom ou votre numéro n\'est envoyée.\n\n'
        'Vous pouvez changer d\'avis à tout moment dans Paramètres.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Refuser'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Accepter'),
        ),
      ],
    ),
  );
  if (granted != null) await MetaAppEvents.setConsent(granted);
}

/// Interrupteur de l'écran Paramètres.
class MetaConsentTile extends StatefulWidget {
  const MetaConsentTile({super.key});

  @override
  State<MetaConsentTile> createState() => _MetaConsentTileState();
}

class _MetaConsentTileState extends State<MetaConsentTile> {
  bool? _granted;

  @override
  void initState() {
    super.initState();
    MetaAppEvents.consent().then((v) {
      if (mounted) setState(() => _granted = v ?? false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!MetaAppEvents.isSupported) return const SizedBox.shrink();
    return SwitchListTile(
      secondary: const Icon(Icons.campaign_outlined),
      title: const Text('Mesure des publicités (Meta)'),
      subtitle: const Text(
          'Aide à savoir si nos publicités Facebook et Instagram sont utiles. '
          'Aucune donnée personnelle envoyée.'),
      value: _granted ?? false,
      onChanged: _granted == null
          ? null
          : (v) async {
              setState(() => _granted = v);
              await MetaAppEvents.setConsent(v);
            },
    );
  }
}
