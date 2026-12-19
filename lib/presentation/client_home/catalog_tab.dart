import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/chat/unread_support_messages.dart';
import '../../core/constants/client_types.dart';
import '../../core/localization/app_translations.dart';
import '../../core/navigation/product_detail_route.dart';
import '../../core/products/stock_settings_repo.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/supabase/supabase_config.dart';
import '../../core/utils/price_unit.dart';
import 'chat_screen.dart';
import 'community/public_profiles_repo.dart';
import 'favorites_provider.dart';
import 'flash_infos_screen.dart';
import 'formation/akora_formation_screen.dart';
import 'orders_tab.dart';
import 'product_detail_client.dart';
import 'wall/wall_tab.dart';

class CatalogTab extends ConsumerStatefulWidget {
  final VoidCallback onOpenCart;
  final VoidCallback onOpenProfile;
  // Paramètre optionnel (26/10, demande explicite : la recherche ne doit
  // plus faire quitter l'Accueil au premier tap) — passé uniquement quand
  // le raccourci recherche est validé avec un texte ; le bouton "Voir tout
  // le catalogue" plus bas continue de l'appeler sans argument.
  final void Function([String? searchQuery]) onOpenCatalog;

  const CatalogTab({
    super.key,
    required this.onOpenCart,
    required this.onOpenProfile,
    required this.onOpenCatalog,
  });

  @override
  ConsumerState<CatalogTab> createState() => _CatalogTabState();
}

class _CatalogTabState extends ConsumerState<CatalogTab> {
  bool _isLoading = true;
  String? _error;

  final _currency =
      NumberFormat.currency(locale: 'fr_FR', symbol: 'Ar', decimalDigits: 0);

  String? _clientName;
  String? _clientAvatarUrl;
  String? _clientLocation;
  int _unreadMessagesCount = 0;
  List<_ActivityItem> _activityFeed = [];
  List<Map<String, dynamic>> _reorderSuggestions = [];

  /// Sélection aléatoire de produits publiés (13/08, demande explicite) —
  /// aide à découvrir le catalogue, y compris pour un client sans encore
  /// d'historique de commandes (contrairement à `_reorderSuggestions`, qui
  /// ne s'affiche que pour les clients réguliers). Tirée côté base
  /// (`random_published_products`, voir phase170) plutôt que côté app, pour
  /// piocher dans TOUT le catalogue et pas seulement le lot déjà chargé.
  List<Map<String, dynamic>> _randomProducts = [];
  String? _flashInfo;

  /// Id de l'annonce flash affichée — distinct de `_flashInfo` (son
  /// texte) pour pouvoir mémoriser localement laquelle a déjà été lue
  /// (voir `_dismissedFlashInfoPrefsKey`) sans dépendre du contenu, qui
  /// pourrait coïncider entre deux annonces différentes.
  String? _flashInfoId;
  static const _dismissedFlashInfoPrefsKey = 'dismissed_flash_info_id';

  List<Map<String, dynamic>> _recentFormationCourses = [];

  /// Devis en attente de réponse ou paiement en échec — la chose la plus
  /// urgente qui nécessite une action du client, mise en avant en haut de
  /// l'accueil plutôt que noyée dans l'onglet Commandes (Lot 4).
  Map<String, dynamic>? _pendingAction;

  /// Carte de suivi de commande (10/08, demande explicite) — la commande
  /// la plus récente encore en cours de traitement (reçue/en préparation/
  /// expédiée), affichée juste sous la barre de recherche pour informer le
  /// client sans qu'il ait à aller chercher dans l'onglet Commandes.
  /// `null` si aucune commande active : la carte ne s'affiche alors pas du
  /// tout, plutôt qu'un bloc vide ou un message "rien à suivre".
  Map<String, dynamic>? _activeOrder;

  final PageController _bannerController = PageController();
  int _bannerIndex = 0;
  Timer? _bannerAutoplayTimer;

  // Vrai champ de texte (26/10, demande explicite) — remplace l'ancien
  // raccourci qui ouvrait le Catalogue dès le tap. Reste sur l'Accueil
  // tant qu'on tape ; n'ouvre le Catalogue (avec la recherche déjà
  // remplie) qu'à la validation (`onSubmitted`), via `widget.onOpenCatalog`.
  final _homeSearchController = TextEditingController();
  final _homeSearchFocusNode = FocusNode();

  void _submitHomeSearch() {
    final query = _homeSearchController.text.trim();
    if (query.isEmpty) return;
    _homeSearchFocusNode.unfocus();
    widget.onOpenCatalog(query);
  }

  // Repli par défaut : utilisé tant qu'aucun produit n'est encore publié
  // au catalogue (voir loadBanners, qui affiche sinon tous les produits
  // publiés en carrousel — remplace l'ancienne bannière hero gérée
  // manuellement depuis l'Admin, supprimée le 15/09/2026).
  static const List<_PromoSlide> _defaultPromoSlides = [
    _PromoSlide(
      title: 'Vos produits,\nen un clic',
      subtitle: 'Rapide, fiable, adapté à votre activité',
      icon: Icons.local_shipping_outlined,
    ),
    _PromoSlide(
      title: 'Tarifs Gros\ndès la 1ère palette',
      subtitle: 'Remises automatiques à partir du seuil de quantité',
      icon: Icons.local_offer_outlined,
    ),
    _PromoSlide(
      title: 'Un compte,\ntrois activités',
      subtitle: 'Hygiène, peinture et formation, au même endroit',
      icon: Icons.grid_view_rounded,
    ),
  ];

  List<_PromoSlide> _promoSlides = _defaultPromoSlides;

  @override
  void initState() {
    super.initState();
    _loadData();
    _scheduleBannerAutoplay();
  }

  @override
  void dispose() {
    _bannerAutoplayTimer?.cancel();
    _bannerController.dispose();
    _homeSearchController.dispose();
    _homeSearchFocusNode.dispose();
    super.dispose();
  }

  /// Défilement automatique de la bannière (05/08) — avant, il fallait
  /// swiper manuellement, aucune bannière ne changeait toute seule. Se
  /// reprogramme après CHAQUE changement de page (qu'il vienne de ce
  /// timer ou d'un swipe manuel, voir `onPageChanged`) : un swipe manuel
  /// "réinitialise" donc naturellement le délai avant le prochain
  /// défilement automatique, sans logique de pause/reprise séparée.
  void _scheduleBannerAutoplay() {
    _bannerAutoplayTimer?.cancel();
    if (_promoSlides.length <= 1) return;
    _bannerAutoplayTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted || !_bannerController.hasClients) return;
      final next = (_bannerIndex + 1) % _promoSlides.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _loadData() async {
    if (!SupabaseConfig.isConfigured) {
      setState(() {
        _isLoading = false;
        _error = 'Connexion au serveur indisponible.';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;
      final profile = userId == null
          ? null
          : await SupabaseConfig.client
              .from('profiles')
              .select('full_name, avatar_url, location, client_type')
              .eq('id', userId)
              .single();

      // Les 5 blocs suivants sont indépendants les uns des autres (filtre
      // catégories, bannières, badge messages, fil d'activité, suggestions
      // de réapprovisionnement) — on les lance en parallèle plutôt qu'à la
      // suite, pour ne pas cumuler leurs temps de réseau. Chacun gère déjà
      // son propre repli silencieux en cas d'échec.
      Future<List<_PromoSlide>> loadBanners() async {
        try {
          final productRows = await SupabaseConfig.client
              .from('products')
              .select('id, name, category, image_url, price_detail, '
                  'product_variants(price_detail, formats(name))')
              .eq('visibility', true)
              .order('name', ascending: true);
          final rows = List<Map<String, dynamic>>.from(productRows);
          if (rows.isEmpty) return _defaultPromoSlides;
          return rows.map((p) {
            final priceAndUnit = cheapestVariantPriceAndUnit(
                p['product_variants'], p['price_detail'] as num?);
            final unitSuffix = priceAndUnit.unitSuffix != null
                ? '/${priceAndUnit.unitSuffix}'
                : '';
            final price = priceAndUnit.price;
            return _PromoSlide(
              title: (p['name'] ?? '').toString(),
              subtitle: 'Dès ${_currency.format(price)}$unitSuffix',
              imageUrl: p['image_url'] as String?,
              product: p,
            );
          }).toList();
        } catch (_) {
          return _defaultPromoSlides;
        }
      }

      Future<Map<String, dynamic>?> loadFlashInfo() async {
        try {
          final nowIso = DateTime.now().toUtc().toIso8601String();
          return await SupabaseConfig.client
              .from('flash_infos')
              .select('id, message')
              .eq('active', true)
              .or('expires_at.is.null,expires_at.gt.$nowIso')
              .order('created_at', ascending: false)
              .limit(1)
              .maybeSingle();
        } catch (_) {
          return null;
        }
      }

      // Annonce déjà lue par ce client sur cet appareil (voir
      // _dismissedFlashInfoPrefsKey) — ne doit pas réapparaître tant que
      // l'Admin n'en publie pas une nouvelle (id différent).
      Future<String?> loadDismissedFlashInfoId() async {
        try {
          final prefs = await SharedPreferences.getInstance();
          return prefs.getString(_dismissedFlashInfoPrefsKey);
        } catch (_) {
          return null;
        }
      }

      Future<int> loadUnreadCount() => fetchUnreadSupportMessagesCount();

      Future<List<_ActivityItem>> loadActivityFeed() async {
        try {
          final recentPosts = await SupabaseConfig.client
              .from('posts')
              .select()
              .eq('visibility', 'public')
              .order('created_at', ascending: false)
              .limit(5);
          final postList = List<Map<String, dynamic>>.from(recentPosts);
          final authorIds = postList
              .map((p) => p['author_id'] as String?)
              .whereType<String>()
              .toSet();
          final authorProfiles = await PublicProfilesRepo.fetchByIds(authorIds);

          final recentProducts = await SupabaseConfig.client
              .from('products')
              .select()
              .eq('visibility', true)
              .order('created_at', ascending: false)
              .limit(5);
          final productList = List<Map<String, dynamic>>.from(recentProducts);

          var feed = [
            ...postList.map((p) => _ActivityItem.post(
                  p,
                  authorProfiles[p['author_id']],
                  DateTime.tryParse(p['created_at'] ?? '') ?? DateTime.now(),
                )),
            ...productList.map((p) => _ActivityItem.product(
                  p,
                  DateTime.tryParse(p['created_at'] ?? '') ?? DateTime.now(),
                )),
          ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          if (feed.length > 8) feed = feed.sublist(0, 8);
          return feed;
        } catch (_) {
          return <_ActivityItem>[];
        }
      }

      Future<List<Map<String, dynamic>>> loadReorderSuggestions() async {
        if (userId == null) return [];
        try {
          final orderItemRows = await SupabaseConfig.client
              .from('order_items')
              .select('product_id, order_id, orders!inner(customer_id)')
              .eq('orders.customer_id', userId);
          final itemList = List<Map<String, dynamic>>.from(orderItemRows);

          // Compte le nombre de commandes DISTINCTES contenant chaque
          // produit (pas le nombre de lignes, pour éviter qu'une grosse
          // quantité dans une seule commande fausse le classement).
          final ordersByProduct = <String, Set<String>>{};
          for (final item in itemList) {
            final productId = item['product_id'] as String?;
            final orderId = item['order_id'] as String?;
            if (productId == null || orderId == null) continue;
            ordersByProduct.putIfAbsent(productId, () => {}).add(orderId);
          }
          final frequentProductIds = ordersByProduct.entries
              .where((e) => e.value.length >= 2)
              .toList()
            ..sort((a, b) => b.value.length.compareTo(a.value.length));

          if (frequentProductIds.isEmpty) return [];
          final topIds = frequentProductIds.take(5).map((e) => e.key).toList();
          final productRows = await SupabaseConfig.client
              .from('products')
              .select('*, product_variants(price_detail, formats(name), '
                  'parfum_id, parfums(name), concentration_id, '
                  'concentrations(name), image_url)')
              .inFilter('id', topIds)
              .eq('visibility', true);
          final productsById = {
            for (final p in List<Map<String, dynamic>>.from(productRows))
              p['id'] as String: p
          };
          // Conserve l'ordre de fréquence (le plus recommandé en premier) ;
          // éclate ensuite par parfum/concentration (26/10), comme le
          // catalogue principal.
          return expandProductsByVariantAxis(topIds
              .map((id) => productsById[id])
              .whereType<Map<String, dynamic>>()
              .toList());
        } catch (_) {
          return [];
        }
      }

      Future<List<Map<String, dynamic>>> loadRecentFormationCourses() async {
        try {
          final rows = await SupabaseConfig.client
              .from('formation_courses')
              .select('id, title, category, status, cover_image_url')
              .eq('status', 'deja_developpee')
              .order('created_at', ascending: false);
          return List<Map<String, dynamic>>.from(rows);
        } catch (_) {
          return [];
        }
      }

      // Priorité : un devis envoyé attend une réponse du client avant tout
      // (décision à prendre) ; sinon, une commande dont le paiement a
      // échoué (action à refaire). "en_attente" n'est volontairement pas
      // inclus ici : ça signifie le plus souvent "en cours de vérification
      // manuelle par le staff", pas une action qui attend le client.
      Future<Map<String, dynamic>?> loadPendingAction() async {
        if (userId == null) return null;
        try {
          final quote = await SupabaseConfig.client
              .from('quotes')
              .select('id, quote_number')
              .eq('customer_id', userId)
              .eq('status', 'envoye')
              .order('created_at', ascending: false)
              .limit(1)
              .maybeSingle();
          if (quote != null) {
            return {'type': 'quote', ...quote};
          }
          final order = await SupabaseConfig.client
              .from('orders')
              .select('id, order_number')
              .eq('customer_id', userId)
              .eq('payment_status', 'echoue')
              .order('created_at', ascending: false)
              .limit(1)
              .maybeSingle();
          if (order != null) {
            return {'type': 'order_payment', ...order};
          }
          return null;
        } catch (_) {
          return null;
        }
      }

      // Commande la plus récente encore en cours (voir `_activeOrder`) —
      // "en_attente" côté paiement n'exclut rien ici : la carte concerne le
      // traitement de la commande, pas son paiement (déjà couvert par
      // `loadPendingAction` en cas d'échec).
      Future<Map<String, dynamic>?> loadActiveOrder() async {
        if (userId == null) return null;
        try {
          return await SupabaseConfig.client
              .from('orders')
              .select('id, order_number, status')
              .eq('customer_id', userId)
              .inFilter('status', ['recue', 'en_preparation', 'expediee'])
              .order('created_at', ascending: false)
              .limit(1)
              .maybeSingle();
        } catch (_) {
          return null;
        }
      }

      Future<List<Map<String, dynamic>>> loadRandomProducts() async {
        // Pondération par secteur (13/08, demande explicite) : les
        // catégories les plus pertinentes pour le secteur du client
        // passent en premier côté base, sans exclure le reste du
        // catalogue (voir kSectorPreferredCategories + phase171).
        final preferredCategories =
            kSectorPreferredCategories[profile?['client_type']];
        // Exclut les produits déjà montrés dans "Pour vous" (les 5 plus
        // récents, voir loadActivityFeed) — sans ça, un catalogue encore
        // restreint fait ressortir le même produit (le plus récent) dans
        // les deux sections de l'accueil (14/08, constaté en conditions
        // réelles). Requête légère dupliquée à dessein (juste les id) :
        // garde ce chargeur indépendant des autres, avec son propre repli
        // silencieux, plutôt que de dépendre de l'ordre d'exécution de
        // loadActivityFeed dans le Future.wait plus bas.
        List<String> recentProductIds = [];
        try {
          final recentRows = await SupabaseConfig.client
              .from('products')
              .select('id')
              .eq('visibility', true)
              .order('created_at', ascending: false)
              .limit(5);
          recentProductIds = List<Map<String, dynamic>>.from(recentRows)
              .map((r) => r['id'] as String)
              .toList();
        } catch (_) {
          // Repli silencieux : le tirage se fait alors sans exclusion.
        }
        try {
          final rows = await SupabaseConfig.client.rpc(
            'random_published_products',
            params: {
              'limit_count': 10,
              if (preferredCategories != null)
                'preferred_categories': preferredCategories,
              if (recentProductIds.isNotEmpty) 'exclude_ids': recentProductIds,
            },
          );
          return List<Map<String, dynamic>>.from(rows);
        } catch (_) {
          // Repli silencieux : fonction pas encore créée/à jour (migration
          // phase170/171 non exécutée) — la section reste juste masquée.
          return [];
        }
      }

      final parallel = await Future.wait([
        loadBanners(),
        loadUnreadCount(),
        loadActivityFeed(),
        loadReorderSuggestions(),
        loadFlashInfo(),
        loadRecentFormationCourses(),
        loadPendingAction(),
        loadDismissedFlashInfoId(),
        loadActiveOrder(),
        loadRandomProducts(),
      ]);
      final loadedSlides = parallel[0] as List<_PromoSlide>;
      final unreadMessages = parallel[1] as int;
      final activityFeed = parallel[2] as List<_ActivityItem>;
      final reorderSuggestions = parallel[3] as List<Map<String, dynamic>>;
      final flashInfoRow = parallel[4] as Map<String, dynamic>?;
      final recentFormationCourses = parallel[5] as List<Map<String, dynamic>>;
      final pendingAction = parallel[6] as Map<String, dynamic>?;
      final dismissedFlashInfoId = parallel[7] as String?;
      final activeOrder = parallel[8] as Map<String, dynamic>?;
      final randomProducts = parallel[9] as List<Map<String, dynamic>>;
      final flashInfoId = flashInfoRow?['id'] as String?;
      // Déjà lue sur cet appareil (même id) : on ne la réaffiche pas.
      // {nom} (11/08, demande explicite) : substitué par le nom du client
      // qui regarde — un même message stocké une seule fois en base
      // s'affiche personnalisé pour chacun, plutôt qu'un message générique
      // "à tout le monde".
      final flashInfo =
          (flashInfoId != null && flashInfoId == dismissedFlashInfoId)
              ? null
              : (flashInfoRow?['message'] as String?)?.replaceAll(
                  '{nom}',
                  (profile?['full_name'] as String?)?.trim().isNotEmpty == true
                      ? (profile!['full_name'] as String).trim()
                      : 'cher client',
                );

      setState(() {
        _clientName = profile?['full_name'] as String?;
        _clientAvatarUrl = profile?['avatar_url'] as String?;
        _clientLocation = profile?['location'] as String?;
        _promoSlides = loadedSlides;
        _unreadMessagesCount = unreadMessages;
        _activityFeed = activityFeed;
        _reorderSuggestions = reorderSuggestions;
        _flashInfoId = flashInfoId;
        _flashInfo = flashInfo;
        _recentFormationCourses = recentFormationCourses;
        _pendingAction = pendingAction;
        _activeOrder = activeOrder;
        _randomProducts = randomProducts;
        _isLoading = false;
      });
      // Les slides produits (chargées ci-dessus) peuvent différer en
      // nombre des 3 slides de repli affichées le temps du chargement —
      // on reprogramme le défilement auto sur la bonne longueur.
      _scheduleBannerAutoplay();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Impossible de charger les données.';
      });
    }
  }

  /// Masque le bandeau flash info dès que le client le consulte (tap) —
  /// mémorisé localement par id, ne réapparaît que si l'Admin publie une
  /// nouvelle annonce (voir `_dismissedFlashInfoPrefsKey`).
  Future<void> _dismissFlashInfo() async {
    final id = _flashInfoId;
    if (mounted) setState(() => _flashInfo = null);
    if (id == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_dismissedFlashInfoPrefsKey, id);
    } catch (_) {
      // Pas grave : au pire l'annonce réapparaîtra à la prochaine
      // ouverture de l'app si le stockage local a échoué.
    }
  }

  Future<void> _openNotifications() async {
    await showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Notifications',
                  style: Theme.of(context).textTheme.titleMedium),
              SizedBox(height: 2.h),
              if (_unreadMessagesCount > 0)
                ListTile(
                  leading: const Icon(Icons.chat_bubble_outline),
                  title: Text(_unreadMessagesCount == 1
                      ? 'Un nouveau message de notre équipe'
                      : '$_unreadMessagesCount nouveaux messages de notre équipe'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ChatScreen()),
                    );
                  },
                )
              else
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 3.h),
                  child: Center(
                    child: Text(
                      'Aucune nouvelle notification.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    // Au retour (que la messagerie ait été ouverte ou non), on rafraîchit
    // le compteur — read_by_client aura pu passer à true entre-temps.
    _loadData();
  }

  void _quickAddToCart(Map<String, dynamic> product) {
    ref.read(cartProvider.notifier).addItem(
          CartItem(
            productId: product['id'],
            name: product['name'] ?? '',
            priceDetail: (product['price_detail'] ?? 0).toDouble(),
            priceGros: (product['price_gros'] ?? 0).toDouble(),
            grosThresholdQty: (product['gros_threshold_qty'] ?? 10) as int,
          ),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product['name']} ajouté au panier'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  /// Libellé lisible pour la carte de suivi de commande (`_activeOrder`).
  String _orderStatusLabel(String? status) {
    switch (status) {
      case 'en_preparation':
        return 'En préparation';
      case 'expediee':
        return 'Expédiée';
      case 'recue':
      default:
        return 'Reçue';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cartCount = ref.watch(cartProvider).length;

    if (_isLoading) {
      return const _CatalogSkeleton();
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }

    final hour = DateTime.now().hour;
    final greetingPrefix = hour < 5
        ? 'Bonsoir'
        : hour < 18
            ? 'Bonjour'
            : 'Bonsoir';
    final greetingName = (_clientName == null || _clientName!.trim().isEmpty)
        ? greetingPrefix
        : '$greetingPrefix, ${_clientName!.trim()}';

    // Bandeau "hero" en dégradé haut / feuille blanche arrondie en bas
    // (26/10, demande explicite — remplace l'ancien bandeau gris uni par
    // un dégradé aux couleurs AkoraHub, dans l'esprit d'une photo pleine
    // largeur derrière la salutation et la recherche, validé sur
    // maquette avant implémentation). Fond porté par UN SEUL `Container`
    // qui enveloppe tout le contenu concerné (en-tête + recherche +
    // espace de respiration) : évite tout risque que la couleur
    // "déborde" derrière le reste du contenu pendant le défilement (même
    // raison que la version précédente).
    final onBand = Colors.white; // texte posé directement sur le dégradé
    final onBandMuted =
        Colors.white.withValues(alpha: 0.82); // texte secondaire idem
    // Icône à l'intérieur de la pastille BLANCHE de la barre de
    // recherche (26/10, déplacée hors du hero) — reste blanche quel que
    // soit le fond du bandeau au-dessus, donc son icône garde une teinte
    // sombre, indépendamment de onBand/onBandMuted ci-dessus (sinon :
    // icône blanche invisible sur fond blanc). Les icônes
    // panier/commandes/messagerie/notifications vivent maintenant
    // directement sur la photo du hero et utilisent onBand (blanc).
    final chipIconColor = theme.colorScheme.onSurfaceVariant;
    return RefreshIndicator(
      onRefresh: _loadData,
      child: CustomScrollView(
        slivers: [
          // --- Hero fusionné (26/10, demande explicite) : un seul grand
          // bandeau photo, au lieu de deux bandeaux empilés (l'ancien
          // bandeau de salutation en dégradé/photo statique PUIS le
          // carrousel promo séparé juste en dessous) — dans l'esprit du
          // modèle de référence fourni par l'utilisatrice (photo plein
          // cadre, salutation + recherche superposées). Le PageView du
          // carrousel promo sert maintenant directement de fond : un seul
          // widget fait le travail des deux anciens blocs. Hauteur fixe
          // (plutôt que calée sur le contenu comme avant) : nécessaire
          // pour que `Spacer()` ci-dessous puisse pousser le titre/prix
          // et les puces de pagination vers le bas du hero.
          SliverToBoxAdapter(
            // `ClipRect` (26/10, correctif) : empêche tout débordement de
            // peindre sous le hero (constaté : un reste de légende/texte
            // visible dans la zone de transition vers le capuchon blanc).
            // Garantie stricte indépendante de la cause exacte du
            // débordement (légende trop longue sur certains écrans,
            // photo produit elle-même chargée de texte...).
            child: ClipRect(
              child: SizedBox(
                // 38.h -> 42.h (27/10, demande explicite) : cadre du hero
                // un peu plus bas/grand.
                height: 42.h,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                  // Fond : carrousel swipeable des bannières promo (vrais
                  // produits publiés avec photo, voir `loadBanners` dans
                  // `_loadData`). Remplace l'ancienne photo statique (1re
                  // bannière uniquement) : chaque slide a maintenant sa
                  // propre photo de fond, comme avant dans l'ancien
                  // carrousel séparé.
                  PageView.builder(
                    controller: _bannerController,
                    itemCount: _promoSlides.length,
                    onPageChanged: (i) {
                      setState(() => _bannerIndex = i);
                      _scheduleBannerAutoplay();
                    },
                    itemBuilder: (context, index) {
                      final slide = _promoSlides[index];
                      final hasImage = slide.imageUrl != null &&
                          slide.imageUrl!.isNotEmpty;
                      final slideFallback = const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF0B2C64), // Marine AkoraHub
                              Color(0xFF085041), // Vert AkoraHub
                            ],
                          ),
                        ),
                      );
                      return GestureDetector(
                        onTap: slide.product == null
                            ? null
                            : () => Navigator.push(
                                  context,
                                  productDetailRoute(ProductDetailClient(
                                      product: slide.product!)),
                                ),
                        child: hasImage
                            ? CachedNetworkImage(
                                imageUrl: slide.imageUrl!,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => slideFallback,
                              )
                            : slideFallback,
                      );
                    },
                  ),
                  // Assombrissement : garde le texte blanc lisible quelle
                  // que soit la photo du slide affiché.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black26,
                          Colors.black54,
                        ],
                      ),
                    ),
                  ),
                  Column(
                children: [
                  // --- En-tête personnalisé : avatar, salutation, localisation, notifs ---
                  Padding(
                    padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 1.h),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: widget.onOpenProfile,
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.white.withValues(alpha: 0.25),
                            backgroundImage: _clientAvatarUrl != null
                                ? NetworkImage(_clientAvatarUrl!)
                                : null,
                            child: _clientAvatarUrl == null
                                ? const Icon(Icons.person, color: Colors.white)
                                : null,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                greetingName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700, color: onBand),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (_clientLocation != null &&
                                  _clientLocation!.trim().isNotEmpty)
                                Row(
                                  children: [
                                    Icon(Icons.location_on_outlined,
                                        size: 14, color: onBandMuted),
                                    const SizedBox(width: 2),
                                    Flexible(
                                      child: Text(
                                        _clientLocation!,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(color: onBandMuted),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Icônes directement sur la photo (26/10,
                            // demande explicite, sur référence visuelle) :
                            // contour blanc simple, sans pastille de fond
                            // — remplace les `Material` blancs utilisés
                            // tant que ces icônes vivaient sur le bandeau
                            // gris clair d'origine.
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Badge(
                                  label: Text('$cartCount'),
                                  isLabelVisible: cartCount > 0,
                                  child: IconButton(
                                    icon: Icon(Icons.shopping_cart_outlined,
                                        color: onBand),
                                    tooltip: 'Panier',
                                    onPressed: widget.onOpenCart,
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.receipt_long_outlined,
                                      color: onBand),
                                  tooltip: 'Commandes',
                                  // Commandes a quitté la barre du bas (04/08)
                                  // pour laisser la place à l'onglet Catalogue
                                  // — accès conservé ici, comme Messagerie.
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const OrdersTab()),
                                  ),
                                ),
                                Badge(
                                  label: Text('$_unreadMessagesCount'),
                                  isLabelVisible: _unreadMessagesCount > 0,
                                  child: IconButton(
                                    icon: Icon(Icons.chat_bubble_outline,
                                        color: onBand),
                                    tooltip: 'Messagerie',
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => const ChatScreen()),
                                      );
                                    },
                                  ),
                                ),
                                Badge(
                                  label: Text('$_unreadMessagesCount'),
                                  isLabelVisible: _unreadMessagesCount > 0,
                                  child: IconButton(
                                    icon: Icon(Icons.notifications_none_rounded,
                                        color: onBand),
                                    tooltip: 'Notifications',
                                    onPressed: _openNotifications,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),
                  // --- Titre + prix du produit en vedette (slide actuel du
                  // carrousel) + puces de pagination (26/10, fusion du
                  // hero) : posés directement sur la photo (blanc +
                  // ombre), à la place de l'ancien carrousel séparé plus
                  // bas dans l'écran.
                  if (_promoSlides.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 1.5.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _promoSlides[_bannerIndex].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              shadows: const [
                                Shadow(
                                  color: Colors.black54,
                                  blurRadius: 6,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 0.3.h),
                          Text(
                            _promoSlides[_bannerIndex].subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                              shadows: const [
                                Shadow(
                                  color: Colors.black54,
                                  blurRadius: 6,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 1.2.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              _promoSlides.length,
                              (i) => AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                width: _bannerIndex == i ? 18 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: _bannerIndex == i
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
                  ],
                ),
              ),
            ),
          ),

          // --- "Capuchon" arrondi blanc : transition visuelle entre le
          // hero photo ci-dessus et le contenu (fond blanc standard du
          // Scaffold) ci-dessous. Rayon 28 + ombre portée (26/10, demande
          // explicite, sur référence visuelle) : reprend exactement le
          // style déjà utilisé pour la transition photo de couverture ->
          // contenu de l'écran Profil (voir profile_tab.dart, la feuille
          // blanche sous la photo de couverture), pour rester cohérent
          // avec le reste de l'app plutôt que d'inventer une nouvelle
          // valeur.
          SliverToBoxAdapter(
            // Ombre portée retirée (27/10, demande explicite — perçue
            // comme une "bande grise" indésirable autour du capuchon).
            child: Container(
              height: 5.h,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
            ),
          ),
          // Tout le contenu ci-dessous est inchangé (uniquement le
          // style du bandeau/capuchon a été ajouté) et repose sur le
          // fond blanc par défaut du Scaffold — plus aucun fond coloré
          // ne traîne derrière (le bandeau ci-dessus est maintenant
          // autonome, pas un calque plein écran).

          // --- Moyens de paiement acceptés (30/11, demande explicite :
          // "mes clients est heureux de savoir qu'elle peut faire
          // paiement facilement") — même liste que le pied de page du
          // site web (MVola, Orange Money, Airtel Money, virement
          // bancaire), juste pour rassurer, pas un sélecteur ; le vrai
          // choix du moyen de paiement reste dans l'écran de paiement.
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(4.w, 1.5.h, 4.w, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Paiements acceptés',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 0.8.h),
                  SizedBox(
                    height: 4.5.h,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: const [
                        _PaymentBadge(
                          logoAsset: 'assets/images/payment_mvola.jpg',
                          label: 'MVola',
                        ),
                        SizedBox(width: 8),
                        _PaymentBadge(
                          logoAsset: 'assets/images/payment_orange_money.jpg',
                          label: 'Orange Money',
                        ),
                        SizedBox(width: 8),
                        _PaymentBadge(
                          logoAsset: 'assets/images/payment_airtel_money.jpg',
                          label: 'Airtel Money',
                        ),
                        SizedBox(width: 8),
                        _PaymentBadge(
                          icon: Icons.account_balance_outlined,
                          label: 'Virement bancaire',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // --- Raccourci recherche (04/08, déplacé le 26/10 hors du hero,
          // puis transformé le 26/10 en vrai champ de texte — demande
          // explicite : un tap ne doit plus quitter l'Accueil). La
          // recherche/pagination reste gérée uniquement dans l'onglet
          // Catalogue (voir product_catalog_tab.dart, pour ne pas la
          // dupliquer) : on ne quitte l'Accueil qu'à la validation, en lui
          // transmettant le texte saisi (`widget.onOpenCatalog(query)`).
          // Sorti du hero photo (où elle flottait sur une image qui change
          // à chaque swipe) pour rester lisible en toutes circonstances,
          // posée sur le fond blanc. Cadre en forme de pilule complète
          // (09/08, sur référence visuelle) : rayon très large (999) + un
          // contour fin pour bien se détacher du fond.
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(4.w, 1.5.h, 4.w, 0),
              child: Material(
                color: theme.colorScheme.surface,
                // elevation retirée (27/10, demande explicite) : le
                // relief automatique de `Material` (elevation: 1) ajoutait
                // une ombre qui, combinée au contour (`BorderSide`),
                // donnait l'impression d'un double contour grisâtre autour
                // de la pilule — même cause que pour le capuchon Accueil
                // et la barre de navigation. Le contour seul suffit à
                // détacher la barre du fond blanc.
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant,
                  ),
                ),
                child: TextField(
                  controller: _homeSearchController,
                  focusNode: _homeSearchFocusNode,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _submitHomeSearch(),
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurface),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    // Les 4 états doivent être désactivés séparément
                    // (27/10, correctif signalé avec capture) : le thème
                    // de l'app (app_theme.dart) définit un `focusedBorder`
                    // vert par défaut pour tous les champs de texte —
                    // désactiver seulement `border` ne suffisait pas,
                    // Flutter retombe sur ce vert du thème dès que le
                    // champ a le focus (clavier ouvert), par-dessus le
                    // contour de la pilule.
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.6.h),
                    hintText: ref.tr('search_hint'),
                    hintStyle: theme.textTheme.bodyMedium
                        ?.copyWith(color: chipIconColor),
                    prefixIcon:
                        Icon(Icons.search, size: 20, color: chipIconColor),
                    suffixIcon: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _homeSearchController,
                      builder: (context, value, _) => value.text.isEmpty
                          ? const SizedBox.shrink()
                          : IconButton(
                              icon: Icon(Icons.arrow_forward, size: 20),
                              color: chipIconColor,
                              onPressed: _submitHomeSearch,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // --- Flash info (annonce courte de l'Admin, si présente) ---
          if (_flashInfo != null && _flashInfo!.trim().isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(4.w, 1.h, 4.w, 0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    _dismissFlashInfo();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const FlashInfosScreen()),
                    );
                  },
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.2.h),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.campaign_outlined,
                            size: 18,
                            color: theme.colorScheme.onPrimaryContainer),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            _flashInfo!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right,
                            size: 18,
                            color: theme.colorScheme.onPrimaryContainer),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // --- Raccourci "en attente" (Lot 4) : devis à répondre ou
          // paiement en échec — la chose la plus urgente à traiter,
          // remontée en haut de l'accueil plutôt que noyée dans l'onglet
          // Commandes. ---
          if (_pendingAction != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(4.w, 1.h, 4.w, 0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  // OrdersTab a déjà sa propre AppBar (voir orders_tab.dart) —
                  // pas besoin de la ré-envelopper dans une seconde ici.
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrdersTab(
                        initialTabIndex:
                            _pendingAction!['type'] == 'quote' ? 1 : 0,
                      ),
                    ),
                  ),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.2.h),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _pendingAction!['type'] == 'quote'
                              ? Icons.request_quote_outlined
                              : Icons.error_outline,
                          size: 18,
                          color: theme.colorScheme.onTertiaryContainer,
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            _pendingAction!['type'] == 'quote'
                                ? 'Devis ${_pendingAction!['quote_number']} en attente de votre réponse'
                                : 'Le paiement de la commande ${_pendingAction!['order_number']} a échoué — à refaire',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onTertiaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right,
                            size: 18,
                            color: theme.colorScheme.onTertiaryContainer),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // --- Carte de suivi de commande (10/08, demande explicite) ---
          // voir `_activeOrder` : ne s'affiche que s'il y a une commande en
          // cours, disparaît sinon (pas de bloc vide/redondant avec
          // l'icône "Commandes" déjà en haut de l'écran).
          if (_activeOrder != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(4.w, 1.h, 4.w, 0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OrdersTab(initialTabIndex: 0),
                    ),
                  ),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.local_shipping_outlined,
                                size: 18,
                                color: theme.colorScheme.onSecondaryContainer),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Text(
                                'Commande ${_activeOrder!['order_number'] ?? ''} — '
                                '${_orderStatusLabel(_activeOrder!['status'] as String?)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(Icons.chevron_right,
                                size: 18,
                                color: theme.colorScheme.onSecondaryContainer),
                          ],
                        ),
                        SizedBox(height: 1.h),
                        _OrderTrackingSteps(
                          status: _activeOrder!['status'] as String?,
                          color: theme.colorScheme.onSecondaryContainer,
                          trackColor: theme.colorScheme.onSecondaryContainer
                              .withValues(alpha: 0.25),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // --- Réapprovisionnement suggéré : produits commandés dans au
          // moins 2 commandes distinctes par ce client (voir _loadData).
          // Masqué si vide ou si le client n'a pas encore assez d'historique.
          if (_reorderSuggestions.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(4.w, 2.5.h, 4.w, 1.h),
                child: Text('Vous recommandez souvent',
                    style: theme.textTheme.titleMedium),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 26.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  itemCount: _reorderSuggestions.length,
                  itemBuilder: (context, index) {
                    final p = _reorderSuggestions[index];
                    return Padding(
                      padding: EdgeInsets.only(right: 3.w),
                      child: SizedBox(
                        width: 38.w,
                        // "Recommander" passé en badge interne à la carte
                        // (coin bas-gauche de la photo, seul coin libre :
                        // catégorie en haut-gauche, favori en haut-droite,
                        // ajout rapide en bas-droite) plutôt qu'empilé
                        // par-dessus dans un Stack séparé — évite la
                        // superposition avec l'étiquette de catégorie que ça
                        // provoquait auparavant (les deux au même repère
                        // top:8/left:8, dans deux Stack différents).
                        child: ProductCard(
                          product: p,
                          currency: _currency,
                          isFavorite:
                              ref.watch(favoritesProvider).contains(p['id']),
                          enableHero: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              productDetailRoute(
                                  ProductDetailClient(product: p)),
                            );
                          },
                          onQuickAdd: () => _quickAddToCart(p),
                          onToggleFavorite: () => ref
                              .read(favoritesProvider.notifier)
                              .toggle(p['id']),
                          reorderBadge: true,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],

          // --- Découvrez aussi : sélection aléatoire de produits publiés
          // (13/08, demande explicite) — contrairement à "Vous recommandez
          // souvent" ci-dessus, s'affiche pour tous les clients, y compris
          // ceux sans historique de commandes. Voir _loadData /
          // random_published_products (phase170).
          if (_randomProducts.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(4.w, 2.5.h, 4.w, 1.h),
                child:
                    Text('Découvrez aussi', style: theme.textTheme.titleMedium),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 26.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  itemCount: _randomProducts.length,
                  itemBuilder: (context, index) {
                    final p = _randomProducts[index];
                    return Padding(
                      padding: EdgeInsets.only(right: 3.w),
                      child: SizedBox(
                        width: 38.w,
                        child: ProductCard(
                          product: p,
                          currency: _currency,
                          isFavorite:
                              ref.watch(favoritesProvider).contains(p['id']),
                          enableHero: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              productDetailRoute(
                                  ProductDetailClient(product: p)),
                            );
                          },
                          onQuickAdd: () => _quickAddToCart(p),
                          onToggleFavorite: () => ref
                              .read(favoritesProvider.notifier)
                              .toggle(p['id']),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],

          // --- "Pour vous" : fil d'activité mélangeant Communauté (ex-Mur)
          // + nouveaux produits (23/07). Masqué si vide (repli silencieux en cas
          // d'échec de chargement — voir _loadData). ---
          if (_activityFeed.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(4.w, 2.5.h, 4.w, 1.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(ref.tr('for_you'), style: theme.textTheme.titleMedium),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const WallTab()),
                      ),
                      child: const Text('Voir la Communauté'),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 16.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  itemCount: _activityFeed.length,
                  itemBuilder: (context, index) {
                    final item = _activityFeed[index];
                    return Padding(
                      padding: EdgeInsets.only(right: 3.w),
                      child: SizedBox(
                        width: 55.w,
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              if (item.isPost) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const WallTab()),
                                );
                              } else {
                                Navigator.push(
                                  context,
                                  productDetailRoute(ProductDetailClient(
                                      product: item.product!)),
                                );
                              }
                            },
                            child: Padding(
                              padding: EdgeInsets.all(2.5.w),
                              child: item.isPost
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: Container(
                                            width: 16.w,
                                            height: 16.w,
                                            color: theme.colorScheme
                                                .surfaceContainerHighest,
                                            child: ((item.post!['image_url']
                                                            as String?) ??
                                                        '')
                                                    .isEmpty
                                                ? Icon(
                                                    Icons.groups_outlined,
                                                    size: 20,
                                                    color: theme
                                                        .colorScheme.outline,
                                                  )
                                                : _productImage(
                                                    theme: theme,
                                                    imageUrl:
                                                        item.post!['image_url'],
                                                    enableHero: false,
                                                    tag:
                                                        'for-you-post-${item.post!['id']}',
                                                  ),
                                          ),
                                        ),
                                        SizedBox(width: 2.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Icon(Icons.groups_outlined,
                                                      size: 14,
                                                      color: theme
                                                          .colorScheme.primary),
                                                  SizedBox(width: 1.w),
                                                  Expanded(
                                                    child: Text(
                                                      PublicProfilesRepo
                                                          .displayName(item
                                                              .authorProfile),
                                                      style: theme
                                                          .textTheme.labelSmall
                                                          ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 0.5.h),
                                              Text(
                                                (item.post!['content'] ?? '')
                                                        .toString()
                                                        .isNotEmpty
                                                    ? item.post!['content']
                                                    : 'Nouvelle publication'
                                                        ' dans la Communauté',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    theme.textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    )
                                  : Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: Container(
                                            width: 16.w,
                                            height: 16.w,
                                            color: theme.colorScheme
                                                .surfaceContainerHighest,
                                            child: ((item.product!['image_url']
                                                            as String?) ??
                                                        '')
                                                    .isEmpty
                                                ? Icon(
                                                    Icons.inventory_2_outlined,
                                                    size: 20,
                                                    color: theme
                                                        .colorScheme.outline,
                                                  )
                                                : _productImage(
                                                    theme: theme,
                                                    imageUrl: item
                                                        .product!['image_url'],
                                                    enableHero: false,
                                                    tag:
                                                        'for-you-${item.product!['id']}',
                                                  ),
                                          ),
                                        ),
                                        SizedBox(width: 2.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Icon(Icons.fiber_new_outlined,
                                                      size: 14,
                                                      color: theme
                                                          .colorScheme.primary),
                                                  SizedBox(width: 1.w),
                                                  Text('Nouveau produit',
                                                      style: theme
                                                          .textTheme.labelSmall
                                                          ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600)),
                                                ],
                                              ),
                                              SizedBox(height: 0.5.h),
                                              Text(
                                                item.product!['name'] ?? '',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    theme.textTheme.bodyMedium,
                                              ),
                                              const Spacer(),
                                              Text(
                                                _currency.format((item.product![
                                                            'price_detail']
                                                        as num?) ??
                                                    0),
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                        color: theme.colorScheme
                                                            .primary,
                                                        fontWeight:
                                                            FontWeight.w700),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],

          // --- Nouveautés Formation (Lot 4) : cours disponibles ajoutés
          // récemment — l'Académie a son propre onglet dans la barre du
          // bas, cette rangée sert juste de teaser/découvrabilité depuis
          // l'accueil. ---
          if (_recentFormationCourses.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(4.w, 2.5.h, 4.w, 1.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Nouveautés Formation',
                        style: theme.textTheme.titleMedium),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AkoraFormationScreen()),
                      ),
                      child: const Text('Voir tout'),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Builder(builder: (context) {
                Widget buildCard(Map<String, dynamic> course) {
                  final category = (course['category'] ?? '').toString();
                  final coverUrl = course['cover_image_url'] as String?;
                  final fallbackGradient = BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withValues(alpha: 0.75),
                      ],
                    ),
                  );
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AkoraFormationScreen(initialCategory: category),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: 45.w,
                        height: 13.h,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (coverUrl != null && coverUrl.isNotEmpty)
                              Image.network(
                                coverUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    DecoratedBox(decoration: fallbackGradient),
                              )
                            else
                              DecoratedBox(decoration: fallbackGradient),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.05),
                                    Colors.black.withValues(alpha: 0.55),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(3.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(iconForFormationCategory(category),
                                      color: Colors.white, size: 22),
                                  const Spacer(),
                                  Text(
                                    course['title'] ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    category,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                // Affichage sur 2 lignes (29/10, demande explicite : "ajoute
                // une deuxième ligne") pour montrer toutes les formations
                // disponibles sans limiter à une poignée — chaque colonne du
                // défilement horizontal empile 2 cartes au lieu d'une seule.
                final columnCount =
                    (_recentFormationCourses.length / 2).ceil();
                return SizedBox(
                  height: 13.h * 2 + 1.5.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    itemCount: columnCount,
                    itemBuilder: (context, columnIndex) {
                      final topIndex = columnIndex * 2;
                      final bottomIndex = topIndex + 1;
                      final top = _recentFormationCourses[topIndex];
                      final bottom =
                          bottomIndex < _recentFormationCourses.length
                              ? _recentFormationCourses[bottomIndex]
                              : null;
                      return Padding(
                        padding: EdgeInsets.only(right: 3.w),
                        child: Column(
                          children: [
                            buildCard(top),
                            SizedBox(height: 1.5.h),
                            if (bottom != null) buildCard(bottom),
                          ],
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],

          // --- Raccourci vers le catalogue complet (04/08) : la recherche,
          // les filtres et la grille paginée vivent maintenant dans leur
          // propre onglet (voir product_catalog_tab.dart) — Accueil se
          // contente d'un raccourci plutôt que de dupliquer cette UI. ---
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(4.w, 2.5.h, 4.w, 2.h),
              child: OutlinedButton.icon(
                onPressed: widget.onOpenCatalog,
                icon: const Icon(Icons.grid_view_rounded),
                label: const Text('Voir tout le catalogue'),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48),
                ),
              ),
            ),
          ),
          // Logo (site web), Akora AI (Messenger), QalyPro et réseaux
          // sociaux (25/08 puis 12/10, demandes explicites) — ouvrent
          // chacun leur lien dans le navigateur/l'appli correspondante du
          // téléphone. Icônes WhatsApp/Facebook/TikTok : mêmes tracés SVG
          // que le footer du site web, pour rester visuellement cohérent
          // (pas de nouvelle dépendance, flutter_svg est déjà utilisé
          // ailleurs dans l'app).
          SliverToBoxAdapter(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 4.w,
              runSpacing: 1.5.h,
              children: [
                _SocialLinkButton(
                  label: 'Notre site',
                  url: 'https://groupe-akora.com',
                  avatarImage: const AssetImage('assets/images/brand_logo.jpg'),
                ),
                _SocialLinkButton(
                  label: 'Akora AI',
                  url:
                      'https://anju-codermad-akora-fb-assistant.julioandrinirina95.workers.dev/',
                  avatarImage:
                      const AssetImage('assets/images/akora_ai_logo.png'),
                ),
                _SocialLinkButton(
                  label: 'QalyPro',
                  url: 'https://qalypro-client.julioandrinirina95.workers.dev/fournisseurs',
                  avatarImage:
                      const AssetImage('assets/images/qalypro_logo.png'),
                ),
                _SocialLinkButton(
                  label: 'ComptivA',
                  url: 'https://comptiva.pages.dev/',
                  avatarImage:
                      const AssetImage('assets/images/comptiva_logo.webp'),
                ),
                _SocialLinkButton(
                  label: 'WhatsApp',
                  url: 'https://wa.me/261340874696',
                  backgroundColor: const Color(0xFF25D366),
                  svgPath:
                      'M12.04 2C6.58 2 2.13 6.45 2.13 11.91c0 1.75.46 3.46 1.32 4.96L2.05 22l5.25-1.38a9.87 9.87 0 0 0 4.74 1.21h.01c5.46 0 9.91-4.45 9.91-9.91S17.5 2 12.04 2Zm0 18.06h-.01a8.15 8.15 0 0 1-4.15-1.14l-.3-.18-3.11.82.83-3.03-.19-.31a8.14 8.14 0 0 1-1.25-4.33c0-4.5 3.66-8.16 8.17-8.16 2.18 0 4.23.85 5.77 2.39a8.1 8.1 0 0 1 2.39 5.78c0 4.5-3.67 8.16-8.15 8.16Zm4.48-6.11c-.25-.12-1.45-.71-1.67-.8-.22-.08-.39-.12-.55.13-.16.24-.63.79-.78.96-.14.16-.29.18-.53.06-.25-.12-1.04-.38-1.98-1.21-.73-.65-1.23-1.46-1.37-1.7-.14-.25-.02-.38.11-.5.11-.11.25-.29.37-.43.12-.14.16-.25.25-.41.08-.16.04-.31-.02-.43-.06-.12-.55-1.33-.76-1.82-.2-.48-.4-.41-.55-.42h-.47c-.16 0-.42.06-.64.31-.22.24-.84.82-.84 2s.86 2.32.98 2.48c.12.16 1.7 2.6 4.13 3.64.58.25 1.03.4 1.38.51.58.18 1.11.16 1.53.09.47-.07 1.45-.59 1.65-1.16.2-.57.2-1.06.14-1.16-.06-.1-.22-.16-.47-.28Z',
                ),
                // E-mail général (Gmail, questions) et adresse de commandes
                // (bons de commande, cartes fiscales ; arrive dans Akora AI).
                _SocialLinkButton(
                  label: 'E-mail',
                  url: 'mailto:akorafanadiovana@gmail.com',
                  backgroundColor: const Color(0xFF5F6368),
                  svgPath:
                      'M20 4H4c-1.1 0-1.99.9-1.99 2L2 18c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2Zm0 4-8 5-8-5V6l8 5 8-5v2Z',
                ),
                _SocialLinkButton(
                  label: 'Commandes',
                  url: 'mailto:commandes@groupe-akora.com',
                  backgroundColor: const Color(0xFF0F766E),
                  svgPath:
                      'M20 4H4c-1.1 0-1.99.9-1.99 2L2 18c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2Zm0 4-8 5-8-5V6l8 5 8-5v2Z',
                ),
                _SocialLinkButton(
                  label: 'Facebook',
                  url: 'https://www.facebook.com/share/19RrfFUYkk/',
                  backgroundColor: const Color(0xFF1877F2),
                  svgPath:
                      'M22 12.06C22 6.5 17.52 2 12 2S2 6.5 2 12.06c0 5 3.66 9.15 8.44 9.94v-7.03H7.9v-2.91h2.54V9.85c0-2.5 1.49-3.89 3.77-3.89 1.09 0 2.24.2 2.24.2v2.46h-1.26c-1.24 0-1.63.77-1.63 1.56v1.88h2.78l-.44 2.91h-2.34V22c4.78-.79 8.44-4.94 8.44-9.94Z',
                ),
                _SocialLinkButton(
                  label: 'TikTok',
                  url: 'https://www.tiktok.com/@akorafanadiovana',
                  backgroundColor: Colors.black,
                  svgPath:
                      'M16.6 5.82s.51.5 0 0A4.278 4.278 0 0 1 15.54 3h-3.09v12.4a2.592 2.592 0 0 1-2.59 2.5c-1.42 0-2.6-1.16-2.6-2.6c0-1.72 1.66-3.01 3.37-2.48V9.66c-3.45-.46-6.47 2.22-6.47 5.64c0 3.33 2.76 5.7 5.69 5.7c3.14 0 5.69-2.55 5.69-5.7V9.01a7.35 7.35 0 0 0 4.3 1.38V7.3s-1.88.09-3.24-1.48z',
                ),
                _SocialLinkButton(
                  label: 'Google Maps',
                  url: 'https://maps.app.goo.gl/NuKuQMKuk6oRbQNQ8',
                  backgroundColor: const Color(0xFFEA4335),
                  svgPath:
                      'M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7Zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5S10.62 6.5 12 6.5s2.5 1.12 2.5 2.5-1.12 2.5-2.5 2.5Z',
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 4.h)),
        ],
      ),
    );
  }
}

/// Icône ronde + libellé, cliquable vers une URL externe — utilisé pour le
/// site web, Akora AI (Messenger) et les réseaux sociaux sur l'Accueil.
class _SocialLinkButton extends StatelessWidget {
  final String label;
  final String url;
  final Color? backgroundColor;
  final ImageProvider? avatarImage;
  final String? svgPath;

  const _SocialLinkButton({
    required this.label,
    required this.url,
    this.backgroundColor,
    this.avatarImage,
    this.svgPath,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: Padding(
        padding: EdgeInsets.all(2.w),
        child: Column(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: backgroundColor,
              backgroundImage: avatarImage,
              child: svgPath != null
                  ? SvgPicture.string(
                      '<svg viewBox="0 0 24 24"><path fill="#fff" d="$svgPath"/></svg>',
                      width: 26,
                      height: 26,
                    )
                  : null,
            ),
            SizedBox(height: 0.5.h),
            Text(label, style: TextStyle(fontSize: 10.sp)),
          ],
        ),
      ),
    );
  }
}

class _PromoSlide {
  final String title;
  final String subtitle;
  final IconData? icon;
  final String? imageUrl;

  /// Fiche produit complète quand le slide représente un produit publié du
  /// catalogue (voir `loadBanners`) — permet le tap-to-open vers sa fiche.
  /// `null` pour les slides de repli statiques (`_defaultPromoSlides`).
  final Map<String, dynamic>? product;

  const _PromoSlide(
      {required this.title,
      required this.subtitle,
      this.icon,
      this.imageUrl,
      this.product});
}

/// Un élément du fil d'activité "Pour vous" de l'Accueil (23/07) : soit une
/// publication publique de la Communauté, soit un produit récemment ajouté au
/// catalogue. Les deux sources sont mélangées et triées par date.
class _ActivityItem {
  final Map<String, dynamic>? post;
  final Map<String, dynamic>? authorProfile;
  final Map<String, dynamic>? product;
  final DateTime createdAt;

  _ActivityItem.post(this.post, this.authorProfile, this.createdAt)
      : product = null;
  _ActivityItem.product(this.product, this.createdAt)
      : post = null,
        authorProfile = null;

  bool get isPost => post != null;
}

/// Mini barre de progression à 3 étapes (Reçue / En préparation /
/// Expédiée) pour la carte de suivi de commande de l'Accueil (10/08,
/// voir `_activeOrder`). "Livrée"/"Annulée" ne mènent jamais à cette carte
/// (`_activeOrder` ne les charge pas), donc pas besoin de les représenter
/// ici.
class _OrderTrackingSteps extends StatelessWidget {
  final String? status;
  final Color color;
  final Color trackColor;

  const _OrderTrackingSteps({
    required this.status,
    required this.color,
    required this.trackColor,
  });

  static const _steps = ['recue', 'en_preparation', 'expediee'];

  @override
  Widget build(BuildContext context) {
    final currentIndex = _steps.indexOf(status ?? 'recue').clamp(0, 2);
    return Row(
      children: [
        for (var i = 0; i < _steps.length; i++) ...[
          if (i > 0) SizedBox(width: 1.w),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i <= currentIndex ? color : trackColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Image produit avec loader/repli d'erreur, `Hero` optionnel (voir
/// `_ProductCard.enableHero`).
Widget _productImage({
  required ThemeData theme,
  required String imageUrl,
  required bool enableHero,
  required String tag,
}) {
  // `CachedNetworkImage` plutôt que `Image.network` (26/10, demande
  // explicite) : sur une connexion faible, un simple échec réseau
  // tombait dans `errorBuilder` et affichait la même icône générique
  // qu'un produit sans aucune photo en base — impossible de distinguer
  // les deux côté client. Une fois une photo chargée avec succès une
  // première fois, elle reste en cache local et ne dépend plus du
  // réseau aux réaffichages suivants (liste qui se reconstruit, retour
  // en arrière, etc.), même si la connexion redevient mauvaise ensuite.
  final image = CachedNetworkImage(
    imageUrl: imageUrl,
    fit: BoxFit.cover,
    errorWidget: (context, url, error) => Icon(
      Icons.inventory_2_outlined,
      size: 36,
      color: theme.colorScheme.outline,
    ),
    placeholder: (context, url) => Center(
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: theme.colorScheme.outline,
        ),
      ),
    ),
  );
  return enableHero ? Hero(tag: tag, child: image) : image;
}

/// Fiche produit (image, prix, nom, favori, ajout rapide) — rendue
/// publique (04/08) pour être réutilisée par `product_catalog_tab.dart`
/// sans dupliquer ce widget.
class ProductCard extends ConsumerWidget {
  final Map<String, dynamic> product;
  final NumberFormat currency;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;
  final VoidCallback onToggleFavorite;

  /// Un même produit peut apparaître à la fois dans la grille principale
  /// et dans "Vous recommandez souvent" (juste au-dessus) : deux `Hero`
  /// avec le même tag simultanément visibles sur le même écran cassent le
  /// vol (assertion Flutter ignorée en release — l'animation ne se
  /// déclenche simplement plus, sans erreur visible). Un seul des deux
  /// affichages doit donc porter le Hero ; la grille principale (entrée
  /// canonique) le garde, ce carrousel secondaire le désactive.
  final bool enableHero;

  /// Affiche un badge "Recommander" en bas à gauche de la photo — utilisé
  /// uniquement dans la section "Vous recommandez souvent" (catalog_tab).
  final bool reorderBadge;

  const ProductCard({
    required this.product,
    required this.currency,
    required this.isFavorite,
    required this.onTap,
    required this.onQuickAdd,
    required this.onToggleFavorite,
    this.enableHero = true,
    this.reorderBadge = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final category = (product['category'] ?? '').toString();
    final imageUrl = (product['image_url'] as String?) ?? '';
    // Stock géré par ComptivA (22/09) : si activé, plus aucun badge
    // "rupture de stock"/"stock bas" — voir StockSettingsRepo.
    final stockManagedExternally =
        ref.watch(stockManagedExternallyProvider).value ?? false;
    final stockQty = (product['stock_quantity'] as num?)?.toDouble();
    final stockThreshold = (product['low_stock_threshold'] as num?)?.toDouble();
    final outOfStock =
        !stockManagedExternally && stockQty != null && stockQty <= 0;
    final lowStock = !stockManagedExternally &&
        !outOfStock &&
        stockQty != null &&
        stockThreshold != null &&
        stockQty <= stockThreshold;
    // Prix ET unité depuis la même variante la moins chère (27/10,
    // correctif) : voir cheapestVariantPriceAndUnit, price_unit.dart.
    final priceAndUnit = cheapestVariantPriceAndUnit(
        product['product_variants'], product['price_detail'] as num?);
    final unitSuffix =
        priceAndUnit.unitSuffix != null ? '/${priceAndUnit.unitSuffix}' : '';
    final formatLabels = availableFormatLabels(product['product_variants']);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.25),
            ),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.shadow.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(20)),
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: imageUrl.isEmpty
                            ? Icon(
                                Icons.inventory_2_outlined,
                                size: 36,
                                color: theme.colorScheme.outline,
                              )
                            : _productImage(
                                theme: theme,
                                imageUrl: imageUrl,
                                enableHero: enableHero,
                                // `_heroTagSuffix` (voir
                                // `expandProductsByVariantAxis`) évite une
                                // collision de tag Hero quand plusieurs
                                // cartes du même produit (un parfum
                                // chacune) sont affichées côte à côte.
                                tag: 'product-image-${product['id']}'
                                    '${product['_heroTagSuffix'] != null ? '-${product['_heroTagSuffix']}' : ''}',
                              ),
                      ),
                    ),
                    if (category.isNotEmpty || outOfStock || lowStock)
                      Positioned(
                        left: 8,
                        top: 8,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (category.isNotEmpty)
                              _Tag(label: category, theme: theme),
                            if (outOfStock || lowStock) ...[
                              if (category.isNotEmpty)
                                const SizedBox(height: 4),
                              _StockBadge(outOfStock: outOfStock, theme: theme),
                            ],
                          ],
                        ),
                      ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Material(
                        color:
                            theme.colorScheme.surface.withValues(alpha: 0.85),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onToggleFavorite,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              isFavorite ? Icons.star : Icons.star_border,
                              size: 18,
                              color: isFavorite
                                  ? Colors.amber
                                  : theme.colorScheme.outline,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: _QuickAddButton(onTap: onQuickAdd),
                    ),
                    if (reorderBadge)
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: Material(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: onQuickAdd,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.replay,
                                      size: 12,
                                      color: theme.colorScheme.onPrimary),
                                  const SizedBox(width: 3),
                                  Text(
                                    'Recommander',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 2),
                child: Text(
                  'Dès ${currency.format(priceAndUnit.price)}$unitSuffix',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                    10, 2, 10, formatLabels.isEmpty ? 10 : 2),
                child: Text(
                  product['name'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (formatLabels.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: Text(
                    formatLabels.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bouton "+" d'ajout rapide au panier — petit effet de rebond au tap,
/// pour donner un retour visuel immédiat que l'ajout a bien eu lieu
/// (auparavant seul un SnackBar discret confirmait l'action).
class _QuickAddButton extends StatefulWidget {
  final VoidCallback onTap;

  const _QuickAddButton({required this.onTap});

  @override
  State<_QuickAddButton> createState() => _QuickAddButtonState();
}

class _QuickAddButtonState extends State<_QuickAddButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 1),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ScaleTransition(
      scale: _scale,
      child: Material(
        color: theme.colorScheme.primary,
        shape: const CircleBorder(),
        elevation: 2,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: _handleTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(
              Icons.add,
              size: 16,
              color: theme.colorScheme.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final ThemeData theme;
  final bool accent;

  const _Tag({required this.label, required this.theme, this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: accent
            ? theme.colorScheme.primary.withValues(alpha: 0.12)
            : theme.colorScheme.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: accent
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Badge "Stock bas" / "Rupture de stock" (Lot 5) — même seuil que côté
/// admin (`stock_quantity <= low_stock_threshold`, voir alerts_center.dart),
/// purement informatif : ne bloque pas l'ajout au panier.
class _StockBadge extends StatelessWidget {
  final bool outOfStock;
  final ThemeData theme;

  const _StockBadge({required this.outOfStock, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        outOfStock ? 'Rupture de stock' : 'Stock bas',
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onErrorContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Petite pastille "moyen de paiement accepté" (logo ou icône + libellé),
/// affichée à l'accueil entre le hero et la recherche — voir le
/// commentaire au-dessus de son utilisation dans `_CatalogTabState.build`.
class _PaymentBadge extends StatelessWidget {
  final String? logoAsset;
  final IconData? icon;
  final String label;

  const _PaymentBadge({this.logoAsset, this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (logoAsset != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Image.asset(logoAsset!, width: 18, height: 18, fit: BoxFit.cover),
            )
          else if (icon != null)
            Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Rectangle qui pulse doucement (dégradé animé) — remplace le spinner
/// plein écran pendant le tout premier chargement du catalogue, pour
/// donner une impression de rapidité plutôt qu'un écran vide. Fait main
/// plutôt qu'un package tiers (`shimmer`) pour ne pas ajouter de
/// dépendance non testable sans SDK Flutter local.
class _ShimmerBox extends StatefulWidget {
  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  const _ShimmerBox({
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.colorScheme.surfaceContainerHighest;
    final highlight = theme.colorScheme.surface;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * _controller.value, 0),
              end: Alignment(1 + 2 * _controller.value, 0),
              colors: [base, highlight, base],
              stops: const [0.35, 0.5, 0.65],
            ),
          ),
        );
      },
    );
  }
}

/// Aperçu de la mise en page de l'accueil pendant le premier chargement
/// (avant que `_loadData` n'ait de résultat) — reproduit approximativement
/// la forme de l'en-tête/bannière/grille de produits pour éviter un écran
/// vide ou un simple spinner central.
class _CatalogSkeleton extends StatelessWidget {
  const _CatalogSkeleton();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        children: [
          Row(
            children: [
              const _ShimmerBox(
                width: 44,
                height: 44,
                borderRadius: BorderRadius.all(Radius.circular(22)),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShimmerBox(width: 40.w, height: 16),
                    SizedBox(height: 1.h),
                    _ShimmerBox(width: 28.w, height: 12),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _ShimmerBox(
            width: double.infinity,
            height: 20.h,
            borderRadius: BorderRadius.circular(16),
          ),
          SizedBox(height: 2.5.h),
          Row(
            children: List.generate(
              4,
              (i) => Padding(
                padding: EdgeInsets.only(right: 3.w),
                child: _ShimmerBox(
                  width: 15.w,
                  height: 15.w,
                  borderRadius: BorderRadius.circular(32),
                ),
              ),
            ),
          ),
          SizedBox(height: 2.5.h),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 3.w,
            mainAxisSpacing: 2.h,
            childAspectRatio: 0.8,
            children: List.generate(
              4,
              (i) => _ShimmerBox(
                width: double.infinity,
                height: double.infinity,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
