import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics/meta_app_events.dart';
import '../../core/localization/app_translations.dart';
import '../../core/offline/connectivity_provider.dart';
import '../../core/offline/offline_order_queue.dart';
import 'cart_tab.dart';
import 'catalog_tab.dart';
import 'floating_chat_bubble.dart';
import 'formation/formation_hub_screen.dart';
import 'product_catalog_tab.dart';
import 'profile_tab.dart';
import 'service_requests_tab.dart';

/// Espace client : accueil, catalogue, Académie, Services, profil.
/// Point d'entrée pour tout utilisateur avec le rôle "client".
///
/// Schéma de navigation : le Panier n'a pas d'onglet dans la barre du bas
/// (accessible via l'icône dans l'en-tête de l'écran Accueil). Commandes
/// non plus (04/08, a quitté la barre du bas pour laisser la place à
/// l'onglet Catalogue) — accessible depuis la même en-tête, à côté de
/// Messagerie/Notifications (voir `catalog_tab.dart`). L'onglet
/// "Communauté" (ex-"Mur", renommé 01/08) a été retiré du menu — le code
/// reste dans wall/wall_tab.dart en vue de son intégration future dans le
/// Profil (voir PROJECT_CONTEXT.md, plan profil étape 3).
/// **Catalogue** (04/08) : parcours complet du catalogue produits
/// (recherche, filtres, grille) — extrait de l'Accueil pour lui donner
/// son propre onglet (voir `product_catalog_tab.dart`).
/// **Académie** (01/08) : regroupe en un seul point d'accès les
/// catégories de cours AkoraFormation et la base de matières premières
/// (voir `formation/formation_hub_screen.dart`).
/// **Services** (03/08) : demande de service (installation,
/// intervention, consultation...) traitée manuellement par le staff —
/// distinct d'une commande de produit ou d'un devis (voir
/// `service_requests_tab.dart`).
class ClientHome extends ConsumerStatefulWidget {
  const ClientHome({super.key});

  @override
  ConsumerState<ClientHome> createState() => _ClientHomeState();
}

class _ClientHomeState extends ConsumerState<ClientHome> {
  // 0 = Accueil, 1 = Catalogue, 2 = Académie, 3 = Services, 4 = Profil,
  // 5 = Panier (masqué, pas d'onglet — voir _ClientBottomNav).
  int _currentIndex = 0;
  bool? _wasOnline;
  // Recherche validée depuis le raccourci de l'Accueil (26/10) — transmise
  // à l'onglet Catalogue une seule fois à son ouverture (voir
  // ProductCatalogTab.initialSearchQuery) ; la ValueKey ci-dessous force un
  // nouvel onglet (donc une nouvelle recherche) seulement quand elle change.
  String? _catalogSearchQuery;

  @override
  void initState() {
    super.initState();
    // Tente d'envoyer les commandes/devis en attente dès l'ouverture de
    // l'app (utile si la connexion est revenue pendant que l'app était
    // fermée) — le listener de connectivité ci-dessous prend le relais
    // pour les changements pendant que l'app est ouverte.
    OfflineOrderQueue.trySync();
    // Mesure des publicités Meta (30/11) : demande d'accord, une seule fois.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) maybeAskMetaConsent(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final titles = [
      AppTranslations.t('nav_home', locale),
      'Catalogue',
      'Académie',
      AppTranslations.t('nav_services', locale),
      AppTranslations.t('nav_profile', locale),
      AppTranslations.t('nav_cart', locale),
    ];
    final pages = [
      CatalogTab(
        onOpenCart: () => setState(() => _currentIndex = 5),
        onOpenProfile: () => setState(() => _currentIndex = 4),
        onOpenCatalog: ([searchQuery]) => setState(() {
          _catalogSearchQuery = searchQuery;
          _currentIndex = 1;
        }),
      ),
      ProductCatalogTab(
        key: ValueKey('catalog-${_catalogSearchQuery ?? ''}'),
        initialSearchQuery: _catalogSearchQuery,
      ),
      const FormationHubScreen(),
      const ServiceRequestsTab(),
      const ProfileTab(),
      const CartTab(),
    ];

    final connectivity = ref.watch(connectivityProvider);
    final isOnline = connectivity.value ?? true;

    // Dès qu'on repasse en ligne (après avoir été hors-ligne), on tente
    // d'envoyer automatiquement les commandes/devis en attente.
    if (_wasOnline == false && isOnline) {
      OfflineOrderQueue.trySync().then((sentCount) {
        if (sentCount > 0 && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                sentCount == 1
                    ? '1 commande en attente a été envoyée.'
                    : '$sentCount commandes en attente ont été envoyées.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      });
    }
    _wasOnline = isOnline;

    return FloatingChatBubble(
      child: Scaffold(
      // Accueil (index 0) gère son propre en-tête (avatar, salutation...) et
      // Profil (index 4) sa propre AppBar + son menu latéral (voir
      // ProfileTab/ProfileMenuDrawer, 04/08) — aucun des deux n'a besoin de
      // l'AppBar générique ci-dessous.
      appBar: (_currentIndex == 0 || _currentIndex == 4)
          ? null
          : AppBar(title: Text(titles[_currentIndex])),
      // SafeArea(bottom: false) car la barre de navigation du bas gère déjà
      // sa propre zone de sécurité. Nécessaire notamment pour l'onglet
      // Accueil (index 0) qui n'a pas d'AppBar et affichait sinon son
      // en-tête (avatar, nom "AkoraHub", panier, notifications) trop près
      // de l'heure/batterie/réseau du système.
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (!isOnline)
              Container(
                width: double.infinity,
                color: Colors.orange.shade700,
                padding:
                    const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_off, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Mode hors-ligne — vos commandes seront envoyées dès le retour du réseau',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            Expanded(child: pages[_currentIndex]),
          ],
        ),
      ),
      bottomNavigationBar: _ClientBottomNav(
        currentIndex: _currentIndex,
        onSelect: (index) => setState(() => _currentIndex = index),
      ),
      ),
    );
  }
}

class _NavItem {
  final int pageIndex;
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _NavItem({
    required this.pageIndex,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Barre de navigation du bas à 5 destinations (Accueil, Catalogue,
/// Académie, Services, Profil). Ni le Panier ni Commandes n'y figurent :
/// on y accède depuis l'en-tête de l'Accueil (Commandes a quitté la
/// barre du bas le 04/08 pour laisser la place à Catalogue).
class _ClientBottomNav extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const _ClientBottomNav({required this.currentIndex, required this.onSelect});

  List<_NavItem> _items(String locale) => [
        _NavItem(
          pageIndex: 0,
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          label: AppTranslations.t('nav_home', locale),
        ),
        const _NavItem(
          pageIndex: 1,
          icon: Icons.grid_view_outlined,
          selectedIcon: Icons.grid_view_rounded,
          label: 'Catalogue',
        ),
        const _NavItem(
          pageIndex: 2,
          icon: Icons.school_outlined,
          selectedIcon: Icons.school,
          label: 'Académie',
        ),
        _NavItem(
          pageIndex: 3,
          icon: Icons.miscellaneous_services_outlined,
          selectedIcon: Icons.miscellaneous_services,
          label: AppTranslations.t('nav_services', locale),
        ),
        _NavItem(
          pageIndex: 4,
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          label: AppTranslations.t('nav_profile', locale),
        ),
      ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final items = _items(locale);
    final theme = Theme.of(context);
    // Barre "flottante" à coins arrondis (05/08) — remplace la fine ligne
    // de séparation, dans le même esprit visuel que la carte de profil et
    // les icônes carrées arrondies de l'accueil. Ombre portée retirée
    // (27/10, demande explicite — perçue comme une "bande grise"
    // indésirable autour de la barre).
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: items.map((item) {
              final selected = currentIndex == item.pageIndex;
              final color = selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant;
              return Expanded(
                child: InkWell(
                  onTap: () => onSelect(item.pageIndex),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Pastille carrée arrondie derrière l'icône active —
                      // même rayon (14) que les icônes du haut de l'accueil.
                      // Pas de zoom sur l'icône (correctif 26/10, signalé
                      // par l'utilisatrice avec capture) : l'icône grossie
                      // (1.15x, via `AnimatedScale`) dépassait visuellement
                      // de cette pastille au moment de l'animation, celle-ci
                      // ne grandissant pas en même temps — la pastille
                      // colorée + le texte en gras suffisent déjà à montrer
                      // l'onglet actif.
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: selected
                              ? theme.colorScheme.primary
                                  .withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(selected ? item.selectedIcon : item.icon,
                            color: color),
                      ),
                      const SizedBox(height: 2),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: (theme.textTheme.labelSmall ?? const TextStyle())
                            .copyWith(
                          color: color,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w400,
                        ),
                        child: Text(item.label),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
