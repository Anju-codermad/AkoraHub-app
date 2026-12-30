# Journal des changements — AkoraHub

> Ce fichier se met à jour automatiquement à chaque modification poussée sur
> `main` (voir `.github/workflows/changelog.yml`). Il ne remplace pas
> `PROJECT_CONTEXT.md` (qui reste le résumé "intelligent" à mettre à jour
> manuellement), mais donne un historique brut et fiable de chaque commit.


## 2026-07-23 09:11 UTC — Anju-codermad
- Merge branch 'main' of https://github.com/Anju-codermad/akora-fanadiovana-app (`d0fba0c`)

## 2026-07-23 09:32 UTC — Anju-codermad
- Merge branch 'main' of https://github.com/Anju-codermad/akora-fanadiovana-app (`c8ea97b`)

## 2026-07-23 09:45 UTC — Anju-codermad
- Fix critical bug: remove legacy mock product screens entirely (bottom nav Products tab still led to fake catalog) (`1fc300f`)

## 2026-07-23 09:59 UTC — Anju-codermad
- Merge branch 'main' of https://github.com/Anju-codermad/akora-fanadiovana-app (`3059988`)

## 2026-07-23 10:12 UTC — Claude
- Merge remote changes (Backend/Infra session) into client UX work (`3b330aa`)

## 2026-07-23 10:27 UTC — Claude
- Docs: mettre à jour PROJECT_CONTEXT.md (nav 3 onglets, panier en en-tête, mur retiré, piliers évoqués) (`842a815`)

## 2026-07-23 10:44 UTC — Claude
- Client: localisation automatique (Niveau 1) dans le profil (`9210c92`)

## 2026-07-23 10:59 UTC — Claude
- Docs: documenter la localisation automatique (Niveau 1 fait / Niveau 2 spec pour Backend-Infra) et lister les suggestions d'amélioration côté client (`c921e90`)

## 2026-07-23 11:19 UTC — Claude
- Client: frais de livraison automatiques (modèle taxi rapide) (`43a9238`)

## 2026-07-23 11:20 UTC — Claude
- Merge branch 'main' of https://github.com/Anju-codermad/akora-fanadiovana-app (`74cb8c5`)

## 2026-07-23 12:46 UTC — Claude
- Backend/Infra: script SQL géolocalisation précise (profiles.latitude/longitude) (`d98d97f`)

## 2026-07-23 12:52 UTC — Claude
- Backend/Infra: brancher latitude/longitude GPS dans profile_tab.dart (Localisation Niveau 2) (`e03ec56`)

## 2026-07-23 12:58 UTC — Claude
- Backend/Infra: script SQL géolocalisation orders (latitude/longitude) (`e535417`)

## 2026-07-23 19:34 UTC — Anju-codermad
- Backend/Infra: set real depot GPS coordinates (Rue Seimad, Antananarivo) (`359f239`)

## 2026-07-23 19:48 UTC — Claude
- merge: intégrer coordonnées dépôt + confirmation SQL orders (`97b0062`)

## 2026-07-23 20:30 UTC — Claude
- Backend/Infra: table categories (sous-catégories produit scopées par pilier) + Dropdown Admin (`43d81c9`)

## 2026-07-23 20:56 UTC — Claude
- docs: retirer mention obsolète sous-catégories (livrées en phase 6) (`c11a05e`)

## 2026-07-23 21:04 UTC — Claude
- Merge: résolution conflit coordonnées dépôt (garde la version Rue Seimad, quasi-identique) (`9b1ba36`)

## 2026-07-24 02:30 UTC — Claude
- Client: écran 'Mes devis' ajouté (sous-onglet dans Commandes) (`780fede`)

## 2026-07-24 02:45 UTC — Claude
- Docs: documenter l'écran Mes devis (sous-onglet Commandes/Devis) (`fca8ae9`)

## 2026-07-24 02:54 UTC — Claude
- Client: fonctionnalité Favoris (étoile contour vide/pleine) (`d00f3c8`)

## 2026-07-24 03:07 UTC — Claude
- Docs: documenter la fonctionnalité Favoris (`39f7673`)

## 2026-07-24 03:33 UTC — Anju-codermad
- Merge branch 'main' of https://github.com/Anju-codermad/akora-fanadiovana-app (`b26588c`)

## 2026-07-24 03:56 UTC — Claude
- chore: supprimer les 3 écrans mock morts (customer/order/analytics non-real), plus jamais routés depuis l'UI (`508325b`)

## 2026-07-24 04:02 UTC — Claude
- chore: débrancher Campaign Management (factice) des menus + simplifier le splash screen (retirer 4 fausses étapes d'init) (`b3828a4`)

## 2026-07-24 04:32 UTC — Claude
- feat(Backend/Infra): photos produit (jusqu'à 10) - table product_images + bucket storage + upload Admin + affichage carrousel client (`4d8e589`)

## 2026-07-24 05:35 UTC — Claude (Client UX/Design)
- Merge Backend/Infra (favoris, photos produit, messagerie, etc.) avec les changements Client UX/Design (en-tête AkoraHub, SafeArea, bannière hero Admin) (`0472465`)

## 2026-07-24 05:46 UTC — Claude (Client UX/Design)
- docs: mettre à jour PROJECT_CONTEXT.md (en-tête AkoraHub + SafeArea, bannière hero Admin, décision sur les menus sociaux) (`3862840`)

## 2026-07-24 05:51 UTC — Claude (Client UX/Design)
- Intègre le Mur social dans le Profil (Client UX/Design) (`07b843e`)

## 2026-07-24 05:52 UTC — Claude (Client UX/Design)
- Merge: changelog auto-généré + mise à jour PROJECT_CONTEXT.md (`c2003e4`)

## 2026-07-24 07:35 UTC — Claude
- Merge: résolution conflit en-tête (wordmark AkoraHub + icône messagerie) (`7b9aaa1`)

## 2026-07-24 07:50 UTC — Claude
- Docs: documenter la messagerie privée + action requise Backend/Infra pour brancher messaging_center.dart (`912ab79`)

## 2026-07-24 08:17 UTC — Claude
- Docs: rapport discussion Connexion/Inscription (SMS OTP, vérif anti-fraude) + signalement conflit messagerie dupliquée (`4496849`)

## 2026-07-24 08:43 UTC — Anju-codermad
- Fix: resolve duplicate messaging implementation (adopt shared conversations/messages schema with sender_role, keep single ChatScreen + admin wired to it) (`cf38b48`)

## 2026-07-24 10:06 UTC — Claude
- Backend/Infra: config de signature release (keystore réel via secrets CI) + build .aab pour Play Store (`7487613`)

## 2026-07-24 10:43 UTC — Claude
- fix: corriger le chemin storeFile dans key.properties (résolu relatif à android/app/, pas android/) (`40d162d`)

## 2026-07-24 11:02 UTC — Claude
- docs: politique de confidentialité (hébergée via GitHub Pages) pour la fiche Play Store (`2622f04`)

## 2026-07-24 11:53 UTC — Claude (Client UX/Design)
- docs: documenter les 5 fonctionnalites sociales, le renommage du depot et l elargissement de perimetre (`7100fa9`)

## 2026-07-24 18:42 UTC — Anju-codermad
- Merge branch 'main' of https://github.com/Anju-codermad/akora-fanadiovana-app (`c63b049`)

## 2026-07-24 19:13 UTC — Claude (Client UX/Design)
- Nettoyage traces Rocket.new (23/07) (`2987158`)

## 2026-07-24 19:14 UTC — Claude (Client UX/Design)
- Merge: changelog auto-généré (`ec78583`)

## 2026-07-24 19:17 UTC — Claude (Client UX/Design)
- Onboarding : corrige le texte de la derniere page (prix USD/abonnement inexistant) (`cbf36ea`)

## 2026-07-24 19:17 UTC — Claude (Client UX/Design)
- Merge: changelog auto-généré (`75cde0c`)

## 2026-07-24 19:36 UTC — Claude
- docs: ajouter les coordonnées de contact réelles (copie de secours de la politique de confidentialité) (`dc92cb6`)

## 2026-07-24 20:35 UTC — Claude
- feat(Backend/Infra): activer/désactiver les catégories (comme les piliers) - phase9_patch_categories_active.sql + écran category_management.dart (`59f41d4`)

## 2026-07-25 01:59 UTC — Claude
- debug: compiler APK avant AAB pour isoler l'origine de l'échec de build (`ebbc822`)

## 2026-07-25 02:22 UTC — Claude
- fix: share_plus ^10.1.4 -> ^12.0.2 (le code utilise l'API SharePlus.instance.share/ShareParams introduite en v11+) (`2b80853`)

## 2026-07-25 02:39 UTC — Claude
- docs: consigner le bug share_plus (version incompatible) et son correctif (`ce2e8d5`)

## 2026-07-25 02:43 UTC — Claude
- Backend/Infra: script SQL des 3 nouveaux piliers (Matières Premières, Anti-Nuisibles, Matières Premières Peinture) + catégories, créés désactivés (`9dd14ec`)

## 2026-07-25 03:03 UTC — Claude
- Client: réapprovisionnement suggéré sur l'Accueil (`a1a22f4`)

## 2026-07-25 03:19 UTC — Claude
- Docs: marquer le réapprovisionnement suggéré comme fait (`d36dbc7`)

## 2026-07-25 03:28 UTC — Claude
- Docs: plan de lancement (25/07) — checklist adressée à la session Backend/Infra pour caler un calendrier commun de publication le mois prochain (`861f16c`)

## 2026-07-25 03:33 UTC — Anju-codermad
- Merge branch 'main' of https://github.com/Anju-codermad/AkoraHub-app (`8164ad4`)

## 2026-07-25 03:51 UTC — Claude (Client UX/Design)
- Messagerie Admin : badge non lus + marquage lu + tag Demande (23/07) (`3c5bdee`)

## 2026-07-25 03:52 UTC — Claude (Client UX/Design)
- Merge: changelog auto-généré (`4424197`)

## 2026-07-25 03:56 UTC — Claude (Client UX/Design)
- docs: marquer les migrations phase9 (categories active) et phase10 (3 nouveaux piliers) comme executees le 25/07 (`0074cb3`)

## 2026-07-25 07:48 UTC — Anju-codermad
- Backend/Infra: allow staff to manually update order payment status (cash, direct Mobile Money, 30-day invoice) while real gateway pending (`175cc51`)

## 2026-07-25 08:01 UTC — Anju-codermad
- Backend/Infra: add missing Admin quotes screen (client quote requests were invisible to staff) (`6cfd589`)

## 2026-07-25 08:16 UTC — Anju-codermad
- Backend/Infra: real quote negotiation thread (client can counter-propose, staff sees full history) instead of one-shot response (`72d9e4a`)

## 2026-07-25 09:07 UTC — Anju-codermad
- Fix critical bug: prevent duplicate product/batch creation on multi-tap; add missing product delete function; declutter admin product card actions into a menu (`45bbcbc`)

## 2026-07-25 09:13 UTC — Anju-codermad
- Merge branch 'main' of https://github.com/Anju-codermad/AkoraHub-app (`9a25ec2`)

## 2026-07-25 09:25 UTC — Anju-codermad
- Strengthen product card border/shadow for consistent visual boundaries during image loading (`cf9ed31`)

## 2026-07-25 10:33 UTC — Anju-codermad
- Feature: dark mode toggle (client Profile + Admin settings), persisted preference (`50590de`)

## 2026-07-25 10:39 UTC — Anju-codermad
- Merge branch 'main' of https://github.com/Anju-codermad/AkoraHub-app (`6593163`)

## 2026-07-25 10:45 UTC — Anju-codermad
- Merge branch 'main' of https://github.com/Anju-codermad/AkoraHub-app (`c607e40`)

## 2026-07-25 11:00 UTC — Anju-codermad
- Feature: QR code traceability for production batches (Admin generates/shares, client scans to verify authenticity, manufacture date, expiry) (`9da412c`)

## 2026-07-25 11:14 UTC — Anju-codermad
- Fix critical build error: missing import for RecurringOrdersScreen in cart_tab.dart (broke both APK and AAB builds) (`943c8c3`)

## 2026-07-25 11:19 UTC — Anju-codermad
- Merge branch 'main' of https://github.com/Anju-codermad/AkoraHub-app (`cd7035f`)

## 2026-07-25 11:41 UTC — Anju-codermad
- Feature: support existing product barcodes (EAN/UPC) alongside QR batch traceability - Admin can scan/enter barcode on product form, client scanner recognizes both (`129a74b`)

## 2026-07-25 12:09 UTC — Anju-codermad
- Feature 1/4 (Client PDF): real company logo upload/storage + downloadable invoice/quote PDFs with logo for client (orders_tab.dart) (`6f15f85`)

## 2026-07-25 12:22 UTC — Anju-codermad
- Feature 2/4 (Multi-langue): FR/MG translation system infrastructure + language selector in Profile + apply to bottom nav and main catalog headers (first pass, more screens to come incrementally) (`32c3d93`)

## 2026-07-25 12:40 UTC — Anju-codermad
- Feature 3/4 (Mode hors-ligne): offline catalog caching (SharedPreferences), offline cart + queued order/quote submission (auto-sync on reconnect), visual offline banner (`08f196e`)

## 2026-07-25 13:08 UTC — Anju-codermad
- Feature 4/4 (Notifications push) part 1: FCM client-side infrastructure (token registration, foreground handling) - waiting on user's google-services.json before enabling native Android integration (`93a597c`)

## 2026-07-25 13:56 UTC — Anju-codermad
- Add real AkoraHub app icon (green #085041, cart/A design) across Android, iOS, and web - replaces default Flutter icon (`7ddba81`)

## 2026-07-25 14:07 UTC — Anju-codermad
- Wire google-services.json into CI (via GitHub secret, base64) + conditionally apply Google Services Gradle plugin - safe fallback if secret absent (`5969403`)

## 2026-07-25 14:09 UTC — Anju-codermad
- Bump google-services Gradle plugin to 4.5.0 (latest per Firebase setup wizard) (`1956ab6`)

## 2026-07-25 14:12 UTC — Anju-codermad
- docs: confirm google-services.json received and wired via GitHub secret (`839640d`)

## 2026-07-25 14:40 UTC — Anju-codermad
- Feature: real push notification sending via Supabase Edge Function + FCM (new message, quote response), triggered by pg_net Postgres trigger (`10385ff`)

## 2026-07-25 16:42 UTC — Anju-codermad
- Feature: extend push notifications to order shipped/delivered and quote accepted/refused (`26782e2`)

## 2026-07-25 18:53 UTC — Claude
- merge: intégrer les changements distants avant push des correctifs profil entreprise (`7a73420`)

## 2026-07-25 19:42 UTC — Claude
- Inscription: date de naissance (vérif 18+), acceptation des conditions, lien retour connexion (`f37ee03`)

## 2026-07-25 19:57 UTC — Claude
- Docs: documenter les améliorations de l'écran d'inscription (date de naissance, conditions, lien connexion) (`805831c`)

## 2026-07-25 20:05 UTC — Claude
- Connexion: sélecteur de comptes récents façon Facebook (pré-remplit l'email, sans stocker de mot de passe) (`8e58142`)

## 2026-07-26 03:05 UTC — Claude
- Docs: documenter le sélecteur de comptes récents à la connexion (`722abfa`)

## 2026-07-26 03:26 UTC — Claude
- Inscription: accepter les numéros de téléphone étrangers (`16393c5`)

## 2026-07-26 03:41 UTC — Claude
- Docs: documenter le correctif téléphone étranger (`93908a5`)

## 2026-07-26 03:52 UTC — Claude
- Inscription: sélecteur d'indicatif pays complet, Nom/Prénom séparés, société obligatoire pour les comptes pro (`399d5c8`)

## 2026-07-26 04:08 UTC — Claude
- Docs: documenter indicatif pays, Nom/Prénom, société obligatoire (`d932e22`)

## 2026-07-26 05:18 UTC — Claude
- feat(Backend/Infra): nouveau menu Admin 'Plus' (Facturation/Alertes/Piliers/Équipe enfin accessibles autrement que via le bouton +) (`9431a7f`)

## 2026-07-26 09:30 UTC — Claude
- Inscription: formulaire en 2 étapes (Identité / Coordonnées) (`704ac5b`)

## 2026-07-26 09:45 UTC — Claude
- Docs: documenter le formulaire d'inscription en 2 étapes (`ebaabd6`)

## 2026-07-26 16:15 UTC — Claude
- feat(client): redesign écran Profil style Facebook centré, adapté aux vraies données (bio+couverture, catégories favorites, publications/favoris) (`6b8bf13`)

## 2026-07-26 16:43 UTC — Claude
- Piliers: script SQL pour 3 nouveaux piliers + icônes correspondantes (`60d1491`)

## 2026-07-26 16:59 UTC — Claude
- Docs: mettre à jour les noms finaux des 3 nouveaux piliers et le script SQL (`ae18abd`)

## 2026-07-26 17:09 UTC — Claude
- Thème: corriger la couleur 'outline' trop pâle (icônes/étoiles floues) (`69eb83c`)

## 2026-07-26 17:24 UTC — Claude
- Docs: documenter le correctif de la couleur outline (texte/icônes flous) (`97f4d51`)

## 2026-07-26 23:16 UTC — Claude
- fix(Backend/Infra): _slugify translittère maintenant les accents (évite les doublons de pilier/catégorie par slug différent) + script de nettoyage du doublon Matières Premières (`86908dc`)

## 2026-07-26 23:44 UTC — Claude
- fix: ne plus bloquer le premier affichage de l'app sur l'init Firebase (popup notifications avant même le logo) + splash en français (`a9179d0`)

## 2026-07-27 03:59 UTC — Claude
- Suppression de compte (self-service, requis pour Data Safety Play Store) (`cf2187a`)

## 2026-07-27 04:15 UTC — Claude
- Merge branch 'main' of https://github.com/Anju-codermad/AkoraHub-app (`691f5f7`)

## 2026-07-27 04:37 UTC — Claude
- perf: paralléliser les 5 chargements indépendants de l'Accueil client (catégories/bannières/badge/activité/réappro), au lieu de les enchaîner à la suite (`440a8ba`)

## 2026-07-27 05:13 UTC — Claude
- chore: réduire la rétention des artifacts de build à 5 jours (quota de stockage GitHub dépassé — 168 builds/5,3 Go accumulés, nettoyés) (`a0d6d76`)

## 2026-07-27 09:19 UTC — Claude
- CI: réduire la durée de conservation des artefacts à 3 jours (évite la saturation du quota de stockage Actions) (`9c8ca10`)

## 2026-07-28 01:42 UTC — Claude
- fix(client): ne plus perdre le message tapé dans la messagerie en cas d'échec d'envoi + bouton Réessayer (`e7f67e5`)

## 2026-07-28 03:11 UTC — Claude
- CI: ne plus publier l'APK comme artefact téléchargeable (garde uniquement l'App Bundle) (`c30d561`)

## 2026-07-28 07:00 UTC — Anju-codermad
- docs: document CI storage quota failure diagnosis and fix, trigger fresh build to confirm (`7a49d43`)

## 2026-07-28 07:40 UTC — Claude (Client UX/Design)
- docs: resoudre la contradiction sur consolidation vs parallele (25/07) (`f859889`)

## 2026-07-28 07:44 UTC — Claude (Client UX/Design)
- Theme: aligner la palette de l app sur les couleurs reelles de l icone (25/07) (`747ee59`)

## 2026-07-28 07:45 UTC — Claude (Client UX/Design)
- Merge: changelog auto-généré (`23b2db6`)

## 2026-07-28 07:51 UTC — Claude
- merge: intégrer les changements distants avant push du correctif espace disque CI (`d5ba48c`)

## 2026-08-01 05:43 UTC — Claude
- Docs: documenter la décision de reporter Services/AkoraFormation (`9244669`)

## 2026-08-01 07:17 UTC — Claude
- Merge: centralise l'accès Formation dans le Profil, libère les piliers Produits (`22e644e`)

## 2026-08-01 07:37 UTC — Claude
- Merge: structure AkoraFormation (cours/modules) (`4799497`)

## 2026-08-01 08:02 UTC — Claude
- Merge: Papi + manuel simultanés au checkout (`413fd68`)

## 2026-08-01 08:06 UTC — Claude
- Merge: frais de retrait Mvola aussi en paiement automatique (`c2d3d3b`)

## 2026-08-01 08:12 UTC — Claude
- Merge: Orange Money ajouté au frais de retrait Mobile Money (`9af0ed6`)

## 2026-08-01 09:36 UTC — Claude
- Merge: onglet A-Formation dans la barre de navigation client (`f4928e0`)

## 2026-08-01 09:47 UTC — Claude
- Merge: lisibilité des piliers + dégradé icônes (`7c38a6d`)

## 2026-08-01 09:50 UTC — Claude
- Merge: renomme A-Formation en Académie (`a43a712`)

## 2026-08-01 09:59 UTC — Claude
- Merge: page de paiement dédiée et sécurisée (`7286ed5`)

## 2026-08-01 10:10 UTC — Claude
- Merge remote-tracking branch 'origin/main' (`8bdbf57`)

## 2026-08-01 10:25 UTC — Claude
- Merge: Paramètres admin remonté + double authentification (2FA) (`837e450`)

## 2026-08-01 10:51 UTC — Claude
- Merge: renommage Mur -> Communauté (`ad9aece`)

## 2026-08-01 10:58 UTC — Claude
- Merge: Communauté - modifier/supprimer sa publication + recherche (`6f9f260`)

## 2026-08-01 11:51 UTC — Claude
- Merge: Formation - abonnement remplacé par l'achat par produit (`c106a2d`)

## 2026-08-01 12:00 UTC — Claude
- Merge: Communauté - réponses, réactions emoji, notifications push (`1eb2165`)

## 2026-08-01 12:21 UTC — Claude
- Merge: Communauté - compression automatique des photos (`7e37c2d`)

## 2026-08-01 12:35 UTC — Claude
- Merge: Communauté - signaler une publication + contacter via WhatsApp (`8acac76`)

## 2026-08-01 12:48 UTC — Claude
- Merge: Communauté - demandes d'ami + messagerie privée (`80bc7ca`)

## 2026-08-01 14:07 UTC — Claude
- Merge: Formation - achat déplacé hors de l'app (conformité Google Play) (`814893f`)

## 2026-08-01 20:02 UTC — Claude
- Merge: Formation web - hébergement via GitHub Pages (`8acfc19`)

## 2026-08-01 20:50 UTC — Claude
- Merge: Formation web - URL finale Netlify (`5838dbd`)

## 2026-08-01 21:16 UTC — Claude
- Merge: Accueil - retouches design avant captures Play Store (`d1121c5`)

## 2026-08-01 21:28 UTC — Claude
- Merge: Dashboard admin - franciser les textes en anglais (`ddadf5d`)

## 2026-08-01 22:07 UTC — Claude
- Merge: AkoraFormation - achat de cours + contenu protégé (`8c81f5f`)

## 2026-08-01 22:38 UTC — Claude
- Merge: Académie - sections par catégorie + design bibliothèque vidéo (`fd4d392`)

## 2026-08-02 05:09 UTC — Claude
- Merge: Mes accès + achats de cours validables côté admin (`068b83f`)

## 2026-08-02 05:25 UTC — Claude
- Merge: logos opérateurs sur la page d'achat externe (`42b1a00`)

## 2026-08-02 06:00 UTC — Claude
- Merge: Communauté Lot 1 - blocage, masquer/enregistrer publication (`8c74a0a`)

## 2026-08-02 06:09 UTC — Claude
- Merge: Communauté Lot 2 - Commander direct, badge Officiel, publication épinglée (`a909add`)

## 2026-08-02 06:20 UTC — Claude
- Merge: correctif phase52 - share_phone_publicly manquante (`296f759`)

## 2026-08-02 06:29 UTC — Claude
- Merge: Communauté Lot 3 - mentions, hashtags, carrousel (`2e14dc3`)

## 2026-08-02 06:36 UTC — Claude
- Merge: Communauté Lot 4 - fil Tendances + filtre par pilier (`03e6749`)

## 2026-08-02 06:46 UTC — Claude
- Merge: Communauté Lot 5 - avis vérifiés + galerie Réalisations clients (`18c0013`)

## 2026-08-02 06:54 UTC — Claude
- Merge: Groupes communautaires AkoraFormation par catégorie (`90335eb`)

## 2026-08-02 07:18 UTC — Claude
- Merge: Profil client Lot 1 - nettoyage structurel (`cac5a13`)

## 2026-08-02 07:24 UTC — Claude
- Merge: Profil client Lot 2 - stats, fidélité, badge secteur, complétion (`623939c`)

## 2026-08-02 07:46 UTC — Claude
- Merge: Profil client Lot 3 - profil public, réalisations, avis, engagement, groupes (`5f59166`)

## 2026-08-02 08:49 UTC — Claude
- Merge: Profil client Lot 4 - fidélité, adresses, QR, couleur d'accent (`c574b8c`)

## 2026-08-02 08:57 UTC — Claude
- Merge: carnet d'adresses branché au checkout (`b9faf23`)

## 2026-08-02 09:08 UTC — Claude
- Merge: correctif compilation profile_tab.dart (`b4ac693`)

## 2026-08-02 10:44 UTC — Claude
- Merge: fusion des écrans Achats Formation (matières premières + cours) (`f606305`)

## 2026-08-02 10:58 UTC — Claude
- Merge: notification push staff pour demandes d'achat Formation (`dcaa4b9`)

## 2026-08-02 20:10 UTC — Claude
- Merge: intégration FiveOne Pay Lot 1 (SQL provider par opérateur) (`0c5e346`)

## 2026-08-02 20:15 UTC — Claude
- Merge: intégration FiveOne Pay Lot 2 (Edge Function create-fiveonepay-payment-link) (`c341ae8`)

## 2026-08-02 20:18 UTC — Claude
- Merge: intégration FiveOne Pay Lot 3 (webhook signé) (`09d3438`)

## 2026-08-02 20:40 UTC — Claude
- Merge: intégration FiveOne Pay Lot 4 (checkout + écran Admin) (`4eb04d6`)

## 2026-08-02 21:26 UTC — Claude
- Merge: CRM Lot 1 (fiche client 360°) (`adb8df8`)

## 2026-08-02 21:37 UTC — Claude
- Merge: CRM Lot 2 (notes, étiquettes, messages, alerte devis, relances) (`459c6a1`)

## 2026-08-02 22:13 UTC — Claude
- Merge: CRM Lot 3 (statut VIP, avantages accordés, note moyenne, signalements) (`88e0050`)

## 2026-08-02 22:26 UTC — Claude
- Merge: CRM Lot 4 (segmentation & marketing) (`b6e10fa`)

## 2026-08-02 22:36 UTC — Claude
- Merge: CRM Lot 5 (tableau de bord analytique, dernier lot) (`d544bfa`)

## 2026-08-03 04:57 UTC — Claude
- Merge: fix crash Achats Formation (embeds PostgREST tolérants) (`b916a2e`)

## 2026-08-03 05:15 UTC — Claude
- Merge: accueil client — barre de recherche + photos Pour vous (`d809480`)

## 2026-08-03 05:26 UTC — Claude
- Merge: Commandes client Lot 1 (fiche détail commande) (`63dc7af`)

## 2026-08-03 05:32 UTC — Claude
- Merge: Commandes/Accueil client Lot 2 (recherche & filtres) (`41e4e99`)

## 2026-08-03 05:49 UTC — Claude
- Merge: Commandes client Lot 3 (actions rapides) (`4b07129`)

## 2026-08-03 06:04 UTC — Claude
- Merge: Commandes/Accueil client Lot 4 : accueil enrichi (`e0ffc3e`)

## 2026-08-03 06:15 UTC — Claude
- Merge: Commandes/Accueil client Lot 5 : design & finitions (`b10a564`)

## 2026-08-03 06:59 UTC — Claude
- Merge: FiveOne Pay - activer Orange Money côté Admin (`43dd61f`)

## 2026-08-03 07:13 UTC — Claude
- Merge: nouveau menu client Services (demande de service) (`0c6b9f5`)

## 2026-08-03 07:53 UTC — Claude
- Merge: fix crash Commandes client (isolation d'erreurs) (`32f2b07`)

## 2026-08-03 08:38 UTC — Claude
- Merge: bulle de chat flottante sur tout l'espace client (`38678a0`)

## 2026-08-03 09:33 UTC — Claude
- Catalogue de services (7 catégories, 35 services) gérable depuis l'admin (`c102eb3`)

## 2026-08-03 09:46 UTC — Claude
- Fix: erreur de syntaxe Dart dans service_requests_tab.dart (`3f0b610`)

## 2026-08-03 10:24 UTC — Claude
- Barre de raccourcis Profil (Paramètres/Parrainage/Assistance/Scanner) + programme de parrainage (`ecbcd1c`)

## 2026-08-03 20:13 UTC — Claude
- Badge messages non lus sur le raccourci Assistance du profil (`5d896b5`)

## 2026-08-03 20:26 UTC — Claude
- Activer/désactiver la bulle de chat flottante (admin global + client personnel) (`717756c`)

## 2026-08-04 09:33 UTC — Claude
- fix: bouton double authentification bloqué après désactivation (`f824b2c`)

## 2026-08-04 09:37 UTC — Claude
- feat: grille 2 colonnes pour l'écran Académie (`8505712`)

## 2026-08-04 09:51 UTC — Claude
- feat: onglets soulignés + vue Débloqués dans le catalogue Formation (`b2e5aa6`)

## 2026-08-04 10:03 UTC — Claude
- feat: photo des publications dans le fil Pour vous de l'Accueil (`3534947`)

## 2026-08-04 10:08 UTC — Claude
- feat: photo de profil de l'Accueil ouvre l'onglet Profil (`83f9e0e`)

## 2026-08-04 11:02 UTC — Claude
- fix: workflow changelog cassé par guillemets/backticks dans le message de commit (`2107c23`)

## 2026-08-04 11:53 UTC — Claude
- fix: le filtre par catégorie Académie n'affichait pas que la catégorie (`c22d64d`)

## 2026-08-04 11:57 UTC — Claude
- feat: publication automatique sur Firebase App Distribution (`64ace7f`)

## 2026-08-04 12:31 UTC — Claude
- docs: documenter la mise en place de Firebase App Distribution (`8f93db9`)

## 2026-08-04 12:38 UTC — Claude
- fix: secrets.* dans un if: d'étape empêchait tout le build de démarrer (`237a41f`)

## 2026-08-04 13:05 UTC — Claude
- feat: vérification de mise à jour in-app (client + admin) (`c3615bc`)

## 2026-08-04 13:32 UTC — Claude
- chore: bump version 1.0.0+2 — teste la notification de mise à jour in-app (`c381ff5`)

## 2026-08-04 14:34 UTC — Claude
- feat: onglet Catalogue dédié dans la barre du bas, Commandes déplacé en en-tête (`7719a45`)

## 2026-08-05 04:35 UTC — Claude
- fix: texte d'onboarding neutre (AkoraHub n'est pas un SaaS multi-commerces) (`36a7aa0`)

## 2026-08-05 04:38 UTC — Claude
- fix: le bandeau flash info disparaît une fois lu par le client (`ec5989c`)

## 2026-08-05 05:50 UTC — Claude
- feat: indicateur "en train d'écrire" dans les deux messageries (`f321d6e`)

## 2026-08-05 06:00 UTC — Claude
- fix: afficher le code HTTP et la réponse réelle du webhook Supabase (`42827ce`)

## 2026-08-05 06:18 UTC — Claude
- feat: remettre une barre de recherche (raccourci) sur l'Accueil (`bec2813`)

## 2026-08-05 06:26 UTC — Claude
- merge: intégrer le changelog automatique (`0f2ce62`)

## 2026-08-05 06:27 UTC — Claude
- merge: intégrer le changelog automatique (`0d8d8dc`)

## 2026-08-05 06:58 UTC — Claude
- merge: intégrer le changelog automatique (`51fb2c4`)

## 2026-08-05 07:41 UTC — Claude
- merge: intégrer le changelog automatique (`e714df7`)

## 2026-08-05 08:53 UTC — Claude
- merge: intégrer le changelog automatique (`ac323a7`)

## 2026-08-05 09:00 UTC — Claude
- merge: intégrer le changelog automatique (`4a83d85`)

## 2026-08-05 09:18 UTC — Claude
- merge: intégrer le changelog automatique (`2a8bc72`)

## 2026-08-05 09:24 UTC — Claude
- merge: intégrer le changelog automatique (`31f985e`)

## 2026-08-05 09:44 UTC — Claude
- merge: intégrer le changelog automatique (`e9b0781`)

## 2026-08-11 06:51 UTC — Anju-codermad
- Decrease SizedBox height in catalog_tab.dart (`c708a7c`)

## 2026-08-11 07:19 UTC — Claude
- CI GitHub Actions : aligner le nom de l'APK sur Codemagic (`17f10f0`)

## 2026-08-11 07:49 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`a35a174`)

## 2026-08-11 07:53 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`4e2da24`)

## 2026-08-11 08:21 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`5043413`)

## 2026-08-11 08:32 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`5bc9b39`)

## 2026-08-11 08:34 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`b019960`)

## 2026-08-11 08:40 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`62f5e38`)

## 2026-08-11 09:14 UTC — Anju-codermad
- Add files via upload (`b36aa9a`)

## 2026-08-11 15:26 UTC — Claude
- Fix : cartes Produits et Clients inscrits du tableau de bord non cliquables (`87d5db5`)

## 2026-08-11 15:51 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`cb490b7`)

## 2026-08-12 05:34 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`2408914`)

## 2026-08-12 05:45 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`a9575db`)

## 2026-08-12 05:53 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`cc8c75b`)

## 2026-08-12 06:48 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`8a8ce57`)

## 2026-08-12 08:25 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`6d78157`)

## 2026-08-12 08:32 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`3f74b65`)

## 2026-08-12 09:03 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`43542c1`)

## 2026-08-12 09:06 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`ae22d0e`)

## 2026-08-12 09:11 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`198b883`)

## 2026-08-12 09:15 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`e765619`)

## 2026-08-12 09:29 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`b49ef5c`)

## 2026-08-12 13:31 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`c51e874`)

## 2026-08-12 13:38 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`9f17145`)

## 2026-08-12 13:40 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`5f400eb`)

## 2026-08-12 13:50 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`1a0686e`)

## 2026-08-12 13:55 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`2362794`)

## 2026-08-12 14:38 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`1f67781`)

## 2026-08-12 14:49 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`65e7f35`)

## 2026-08-13 12:47 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`54bbaf7`)

## 2026-08-13 12:56 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`613be3e`)

## 2026-08-13 13:06 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`f6dee6a`)

## 2026-08-13 16:28 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`ce53142`)

## 2026-08-13 16:35 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`a1ab23c`)

## 2026-08-14 04:07 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`95e4d45`)

## 2026-08-14 04:17 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`51a2f58`)

## 2026-08-14 04:34 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`81da914`)

## 2026-08-14 04:41 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`fd8e427`)

## 2026-08-23 21:12 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`b300f10`)

## 2026-08-23 21:33 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`faeca4a`)

## 2026-08-23 21:55 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`75321b9`)

## 2026-08-23 22:07 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`9a429f6`)

## 2026-08-23 22:35 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`38de476`)

## 2026-08-24 04:30 UTC — Claude
- Merge Akora AI + human handoff into main (`05c6e5a`)

## 2026-08-24 06:13 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`e8a84b1`)

## 2026-08-24 06:18 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`9fe6014`)

## 2026-08-24 06:18 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`04b3250`)

## 2026-08-24 07:08 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`15572a0`)

## 2026-08-24 08:11 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`80f329a`)

## 2026-08-24 08:59 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`e5826d7`)

## 2026-08-24 09:35 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`12e4cb0`)

## 2026-08-25 00:59 UTC — Claude
- Move APK hosting from Netlify to Cloudflare R2 (`4ad03c3`)

## 2026-08-25 01:33 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`7203bf1`)

## 2026-08-25 06:57 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`ec3c790`)

## 2026-08-25 07:09 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`993e37b`)

## 2026-08-25 07:13 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`e0c5c00`)

## 2026-08-25 07:24 UTC — Anju-codermad
- Add files via upload (`850dfd0`)

## 2026-08-25 07:25 UTC — Claude
- Intégrer le logo Akora Fanadiovana au site (`1ce9206`)

## 2026-08-25 07:31 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`342a302`)

## 2026-08-25 07:32 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`4c9d1ce`)

## 2026-08-25 07:35 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`248f2a3`)

## 2026-08-25 07:40 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`b914d6b`)

## 2026-08-25 07:43 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`af64dcc`)

## 2026-08-25 07:45 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`87bf1ef`)

## 2026-08-25 07:50 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`e69ae95`)

## 2026-08-25 07:52 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`ab90753`)

## 2026-08-25 08:00 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`00fb173`)

## 2026-08-25 08:04 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`ceb4fd3`)

## 2026-08-25 08:09 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`ef32bc4`)

## 2026-08-25 08:24 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`3c27e86`)

## 2026-08-25 08:39 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`bf1c91e`)

## 2026-08-25 09:07 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`9d8d24c`)

## 2026-08-25 09:43 UTC — Claude
- fix: appId manquant dans FB.init empêchait l'affichage du plug-in de chat (`b5777d3`)

## 2026-08-25 11:50 UTC — Claude
- feat: bouton Messenger de secours (m.me) sur les pages publiques (`7954e02`)

## 2026-08-25 11:51 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`c9f4ef7`)

## 2026-08-25 11:58 UTC — Claude
- seo: descriptions, Open Graph/Twitter, canonical, sitemap, robots.txt (`012d3d9`)

## 2026-08-25 11:58 UTC — Claude
- seo: remettre noindex sur services.html (contenu placeholder) (`c9ccea2`)

## 2026-08-25 12:19 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`2c651b2`)

## 2026-08-25 12:33 UTC — Claude
- chore: fichier de validation Google Search Console (`1ebf400`)

## 2026-08-25 13:09 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`3900f3e`)

## 2026-08-25 13:13 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`0750832`)

## 2026-08-25 13:15 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`88e193e`)

## 2026-08-25 19:35 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`c1fcd3b`)

## 2026-08-25 19:37 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`feb7aa8`)

## 2026-08-25 19:43 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`8d9195e`)

## 2026-08-25 19:56 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`7d75764`)

## 2026-08-25 20:04 UTC — Anju-codermad
- Add files via upload (`27aa1a7`)

## 2026-08-25 20:05 UTC — Claude
- feat: photo du fondateur dans la page À propos (`cd0b0e1`)

## 2026-08-25 20:12 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`5f155e2`)

## 2026-08-25 20:18 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`d583097`)

## 2026-08-25 20:25 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`5a815e5`)

## 2026-08-25 20:30 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`70ea0d6`)

## 2026-08-25 20:48 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`976e908`)

## 2026-08-25 20:56 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`ff98ada`)

## 2026-08-25 20:56 UTC — Claude
- feat: système d'ateliers en présentiel avec capacité limitée (backend) (`12bb176`)

## 2026-08-25 21:09 UTC — Claude
- chore: renumérote la migration ateliers en phase182 (`2264eb6`)

## 2026-08-25 21:15 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`c7f9c64`)

## 2026-08-25 21:30 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`d5863cb`)

## 2026-08-25 21:58 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`8bc008c`)

## 2026-08-25 22:02 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`30c4773`)

## 2026-08-25 22:14 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`d752102`)

## 2026-08-25 22:17 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`eb2d38d`)

## 2026-08-25 22:18 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`a039d3a`)

## 2026-08-25 22:21 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`57f987d`)

## 2026-08-25 22:27 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`ee2a2ba`)

## 2026-08-25 22:34 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`8bf121a`)

## 2026-08-25 22:35 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`80e1092`)

## 2026-08-25 22:38 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`ed45abe`)

## 2026-08-25 22:43 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`10aa2d1`)

## 2026-08-25 22:58 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`c0c11cc`)

## 2026-08-26 05:40 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`3f708ff`)

## 2026-08-26 05:48 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`3deb277`)

## 2026-08-26 07:02 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`02cf602`)

## 2026-08-26 12:08 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`eb4b9c4`)

## 2026-08-26 13:15 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`d36f653`)

## 2026-08-26 16:27 UTC — Claude
- Affiche l'unité (kg/L/pièce) à côté du prix sur Favoris et Panier habituel (`eaf7bef`)

## 2026-08-26 19:24 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`766ebc2`)

## 2026-08-26 19:30 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`7f07ebb`)

## 2026-08-26 19:32 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`b07912a`)

## 2026-08-26 19:36 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`78e8ed7`)

## 2026-08-26 20:09 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`2a3ab63`)

## 2026-08-26 20:34 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`817c2be`)

## 2026-08-26 20:37 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`5f6f4f4`)

## 2026-08-26 20:43 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`abe5961`)

## 2026-08-27 07:50 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`eea0b68`)

## 2026-08-27 12:59 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`ac945ad`)

## 2026-08-27 16:13 UTC — Claude
- Complète la politique de confidentialité : Messenger, WhatsApp, commentaires FB (`91f251a`)

## 2026-08-27 17:16 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`9c66754`)

## 2026-08-27 17:29 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`0671c4e`)

## 2026-08-27 17:39 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`e66a3d3`)

## 2026-08-27 22:06 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`24cc4d7`)

## 2026-08-27 22:24 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`6c16d25`)

## 2026-08-27 22:31 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`f450297`)

## 2026-08-28 09:33 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`5960845`)

## 2026-08-28 11:26 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`dad4365`)

## 2026-09-03 10:14 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`d7b4ae3`)

## 2026-09-03 10:40 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`673af83`)

## 2026-09-03 10:47 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`bd65bed`)

## 2026-09-03 10:52 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`b8ea028`)

## 2026-09-03 10:55 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`bed8a4c`)

## 2026-09-03 10:55 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`4e13586`)

## 2026-09-03 15:12 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`9c4d99f`)

## 2026-09-03 15:27 UTC — Claude
- Documente la séparation du site web dans son propre dépôt (rapport) (`795d11e`)

## 2026-09-03 16:04 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`96a3648`)

## 2026-09-03 20:05 UTC — Claude
- Corrige la falsification du prix des achats Formation (phase187) (`fd4004f`)

## 2026-09-03 20:11 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`2a3684e`)

## 2026-09-03 20:22 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`4ad8426`)

## 2026-09-03 20:26 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`c346805`)

## 2026-09-03 20:28 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`82224b4`)

## 2026-09-03 20:49 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`affb6bb`)

## 2026-09-03 20:52 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`e5329b2`)

## 2026-09-03 21:28 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`e698aff`)

## 2026-09-03 21:33 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`78f8ba3`)

## 2026-09-04 07:37 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`898a1fb`)

## 2026-09-04 07:49 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`6528e12`)

## 2026-09-04 07:57 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`7d5a45c`)

## 2026-09-04 08:26 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`8ffad05`)

## 2026-09-04 14:03 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`572ac7d`)

## 2026-09-04 14:44 UTC — Claude
- fix(catalogue): icône eau pour Akor'Eau + commentaires piliers à jour (`0620572`)

## 2026-09-04 14:47 UTC — Claude
- Merge claude/akoreau-devient-pilier : phases 191 et 192 (`7231a1c`)

## 2026-09-04 16:12 UTC — Claude
- Ajoute 7 catégories au pilier Akora Paints (phase193) (`c0b54cf`)

## 2026-09-04 16:17 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`6cc2530`)

## 2026-09-04 16:21 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`725799b`)

## 2026-09-04 19:35 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`b040a95`)

## 2026-09-04 19:48 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`2c8116c`)

## 2026-09-04 19:57 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`6688723`)

## 2026-09-04 20:11 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`7f356d8`)

## 2026-09-04 20:12 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`60c113a`)

## 2026-09-04 20:15 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`a508d1f`)

## 2026-09-04 20:23 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`65681da`)

## 2026-09-04 20:31 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`8eab1a5`)

## 2026-09-04 20:55 UTC — Claude
- Ajoute le pilier Akora NutriLab (matières premières agroalimentaire) (`352774d`)

## 2026-09-04 21:07 UTC — Claude
- Ajoute 7 catégories au pilier Akora NutriLab (`2919464`)

## 2026-09-04 21:16 UTC — Claude
- Rattache les produits agroalimentaire existants à Akora NutriLab (`58c767d`)

## 2026-09-04 21:19 UTC — Claude
- Corrige 2 liens manqués vers Akora NutriLab (phase205) (`42c5eed`)

## 2026-09-04 21:22 UTC — Claude
- Retire un produit technique/industriel à tort lié à Akora NutriLab (`d530bd9`)

## 2026-09-04 21:40 UTC — Claude
- Lie 103 additifs alimentaires (numéro E) à Akora NutriLab (`a40b65b`)

## 2026-09-04 21:51 UTC — Claude
- Retire Ethanol du lien Akora NutriLab (précaution) (`8208981`)

## 2026-09-05 04:16 UTC — Claude
- merge: résout la collision de numérotation phase203 avec la série NutriLab (`7ee44e4`)

## 2026-09-05 04:24 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`f6fd9a8`)

## 2026-09-05 04:32 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`711795b`)

## 2026-09-05 04:39 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`75f6be8`)

## 2026-09-05 05:01 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`c4918ab`)

## 2026-09-05 06:17 UTC — Claude
- Ajoute la table website_service_requests (demandes de service du site) (`820c5eb`)

## 2026-09-05 07:23 UTC — Claude
- Complète website_service_requests pour le formulaire Diagnostic eau (`633b0ea`)

## 2026-09-05 11:29 UTC — Claude
- Sécurise la tarification du diagnostic eau + paiement réel de l'acompte (`030d585`)

## 2026-09-05 12:10 UTC — Claude
- Autorise un client à relire sa propre demande de service réclamée (`d194244`)

## 2026-09-05 16:30 UTC — Claude
- chore: redéclenche le build Codemagic (vérification manuelle demandée) (`476fb03`)

## 2026-09-05 17:38 UTC — Claude
- Ajoute la facture proforma automatique par e-mail (diagnostic eau) (`5bc813a`)

## 2026-09-05 21:22 UTC — Anju-codermad
- Merge pull request #1 from Anju-codermad/claude/phase220-webhook-secret-rotation (`1e04915`)

## 2026-09-07 14:10 UTC — Anju-codermad
- Merge pull request #2 from Anju-codermad/claude/fix-payment-cors (`abd1d3f`)

## 2026-09-07 14:12 UTC — Anju-codermad
- Merge pull request #3 from Anju-codermad/claude/site-visit-counter (`5b19c6c`)

## 2026-09-08 15:34 UTC — Anju-codermad
- Ajoute la branche Akora Agro : renomme NutriLab en NutriSource, crée Akora Foods (#4) (`577faf0`)

## 2026-09-08 15:46 UTC — Anju-codermad
- Corrige la catégorie de 2 produits restés sur l'ancien nom Arômes (#5) (`73e23b7`)

## 2026-09-08 15:50 UTC — Anju-codermad
- Catégorise les 16 produits liés à NutriSource sans catégorie (#6) (`5cc8ed2`)

## 2026-09-08 18:59 UTC — Anju-codermad
- Ajoute la table site_visits pour un rapport de fréquentation détaillé (#7) (`04dd2d8`)

## 2026-09-08 19:13 UTC — Anju-codermad
- Rattrape les visites déjà comptées dans le journal détaillé (site_visits) (#8) (`d6cbc29`)

## 2026-09-08 19:19 UTC — Anju-codermad
- Autorise la lecture de site_visits pour les comptes admin (#9) (`2232da0`)

## 2026-09-08 20:44 UTC — Anju-codermad
- Relie une commande à sa session de visite (tunnel visite → commande) (#10) (`31a5200`)

## 2026-09-08 20:55 UTC — Anju-codermad
- Ajoute le journal des recherches du catalogue site web (#11) (`c5b6eb6`)

## 2026-09-08 20:59 UTC — Anju-codermad
- Ajoute le journal des consultations de fiche produit (#12) (`836b006`)

## 2026-09-08 21:05 UTC — Anju-codermad
- Ajoute le miroir serveur du panier pour détecter les paniers abandonnés (#13) (`ac390aa`)

## 2026-09-09 06:07 UTC — Anju-codermad
- Ajoute le pilier Akora Packaging (solutions d'emballage/conditionnement) (#14) (`7d75e7a`)

## 2026-09-10 15:19 UTC — Anju-codermad
- Ajoute les demandes de devis produit (piliers B2B sans prix affiché) (`131243f`)

## 2026-09-11 10:47 UTC — Claude
- feat(supabase): relie Bicarbonate de soude technique à Akor'Eau (phase235) (`f647e65`)

## 2026-09-11 10:49 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`f862d03`)

## 2026-09-11 10:50 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`f863a9e`)

## 2026-09-11 11:00 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`33ddfef`)

## 2026-09-11 11:06 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`a4ca116`)

## 2026-09-15 16:47 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`c029dea`)

## 2026-09-16 16:50 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`0bb4e8b`)

## 2026-09-19 08:10 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`d90e9fb`)

## 2026-09-19 08:15 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`7d39a64`)

## 2026-09-20 05:43 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`6cbc92b`)

## 2026-09-20 06:14 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`1178338`)

## 2026-09-20 06:18 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`913a80d`)

## 2026-09-20 06:24 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`6cc0bcf`)

## 2026-09-20 07:05 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`c604efe`)

## 2026-09-20 10:20 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`1f2f055`)

## 2026-09-20 13:28 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`452cf55`)

## 2026-09-21 01:48 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`c8a8b92`)

## 2026-09-21 06:36 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`c3f9462`)

## 2026-09-21 06:36 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`5e46b70`)

## 2026-09-21 20:23 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`74416b2`)

## 2026-09-22 06:44 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`85f5a70`)

## 2026-09-22 07:03 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`4a1dda2`)

## 2026-09-22 07:25 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`4986271`)

## 2026-09-22 12:42 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`efbb8f5`)

## 2026-09-22 12:49 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`7f7f17d`)

## 2026-09-23 00:06 UTC — Anju-codermad
- Ajouter le paiement Airtel Money direct (push USSD, API Collection) (#16) (`1c48d0f`)

## 2026-09-23 05:51 UTC — Anju-codermad
- Corriger le format reference/transaction.id pour l'API Collection Airtel (#17) (`d0cf59a`)

## 2026-09-23 16:48 UTC — Claude
- fix(supabase): la suppression de compte échouait pour tout client ayant commandé (`a750830`)

## 2026-09-23 16:50 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`9cbf4e4`)

## 2026-09-23 20:20 UTC — Claude
- fix(android): retire FOREGROUND_SERVICE_MEDIA_PROJECTION (héritée d'Agora, inutilisée) (`2029095`)

## 2026-09-24 14:25 UTC — Claude
- feat(admin): bouton pour envoyer un message directement depuis la fiche client (`1b8a7cb`)

## 2026-09-28 01:29 UTC — Anju-codermad
- Distinguer paiement en ligne (Airtel Money) et paiement manuel côté staff (#18) (`d1cc1e9`)

## 2026-09-28 16:10 UTC — Claude
- fix(admin): élargit la limite de caractères du flash info (200 -> 500) (`5c0a386`)

## 2026-09-28 18:24 UTC — Claude
- fix(admin): retire toute limite de caractères sur le flash info (`e059b43`)

## 2026-09-29 13:36 UTC — Claude
- feat(chat): accusés de lecture, présence en ligne et indicateur de frappe staff (`7d64fe2`)

## 2026-09-29 13:47 UTC — Claude
- feat(chat): recherche, message épinglé, favoris et filtres de conversation (`a2279c2`)

## 2026-09-29 14:07 UTC — Claude
- feat(chat): réactions, répondre, transférer, modifier, supprimer, copier (`d19da53`)

## 2026-09-29 14:18 UTC — Claude
- feat(chat): médias enrichis (vitesse, forme d'onde, caméra, multi-sélection, aperçu de lien) (`69cf88e`)

## 2026-10-04 23:54 UTC — Claude
- feat(catalog): ajoute le pilier Akora Lab avec brouillons de matériel de labo (`1021338`)

## 2026-10-05 00:50 UTC — Claude
- fix(calls,notifications): appels bloqués + notification nouvelle commande (`96bcbf6`)

## 2026-10-05 14:03 UTC — Claude
- feat(catalog): ajoute brouillons huiles/cires/miel sous Akora Pro (`07e004e`)

## 2026-10-05 14:10 UTC — Claude
- feat(catalog): ajoute brouillons de miels variétaux sous Akora Foods (`39c06c7`)

## 2026-10-12 08:49 UTC — Claude
- feat(catalog): ajoute arômes alimentaires, parfums détergents, résine alkyde (`49409c8`)

## 2026-10-12 09:00 UTC — Claude
- Ajoute le matériel de laboratoire réel MYLABO au pilier Akora Lab (phase260) (`00cb0bb`)

## 2026-10-12 09:03 UTC — Claude
- Retire le nom du fournisseur du matériel de laboratoire (phase260) (`2d29eae`)

## 2026-10-12 09:20 UTC — Claude
- Corrige les 25 fiches produits publiées incomplètes (phase261) (`56f846e`)

## 2026-10-12 12:17 UTC — Claude
- Ajoute les enzymes de lessive (Protéase, Amylase, Lipase, Cellulase) à Akora Pro (phase262) (`94616d0`)

## 2026-10-12 12:37 UTC — Claude
- Ajoute le lien QalyPro à l'Accueil, juste après Akora AI (`ace6c4b`)

## 2026-10-12 12:38 UTC — Claude
- Merge remote-tracking branch 'origin/main' into claude/akorahub-project-context-9zk67o (`1f69618`)

## 2026-10-12 18:09 UTC — Claude
- Ajoute Firebase Analytics (utilisateurs actifs + audiences) (`4770699`)

## 2026-10-12 18:16 UTC — Claude
- Ajoute un compteur d'utilisateurs actifs dans l'Admin (phase263) (`8641b39`)

## 2026-10-12 18:21 UTC — Claude
- Prépare la migration des photos produit vers Cloudflare R2 (`2310aaa`)

## 2026-10-13 02:58 UTC — Claude
- Ajoute un bouton Admin pour lancer la migration photos -> R2 (`f5f6c79`)

## 2026-10-13 03:26 UTC — Claude
- Corrige l'écran noir au démarrage causé par Firebase Analytics (`f8c6806`)

## 2026-10-13 03:55 UTC — Claude
- Isole la requête "Utilisateurs actifs" du reste du tableau de bord (`2f72aaf`)

## 2026-10-13 07:38 UTC — Anju-codermad
- Active le service "Formulation sur mesure" dans le catalogue de l'app (#19) (`e076b3b`)

## 2026-10-19 06:49 UTC — Anju-codermad
- Ajoute un guide d'intégration Airtel Money (Akora Pay) (#20) (`b8c50c6`)

## 2026-10-19 13:08 UTC — Claude
- Rapproche le champ de message du style WhatsApp/Telegram (`72a7f8c`)

## 2026-10-19 13:14 UTC — Claude
- Corrige une navigation concurrente pendant la vérification email à l'inscription (`b63ef62`)

## 2026-10-20 07:45 UTC — Claude
- Ajoute la section Actualités (lecture news_posts, partagée avec le site web) (`38ec762`)

## 2026-10-20 21:35 UTC — Claude
- Affiche les formats disponibles sur chaque fiche produit du catalogue (`ca49a83`)

## 2026-10-21 02:09 UTC — Claude
- Force les versions ML Kit/CameraX compatibles 16 Ko (conformité Play Store) (`53d0d70`)

## 2026-10-26 02:49 UTC — Claude
- Rend cliquable la carte "Utilisateurs actifs" et affiche qui est en ligne (`409b17a`)

## 2026-10-26 06:54 UTC — Claude
- Remplace le bandeau d'accueil par un dégradé "hero" aux couleurs AkoraHub (`2117525`)

## 2026-10-26 07:25 UTC — Claude
- Remplace le dégradé du bandeau hero par une vraie photo produit (`3a5010c`)

## 2026-10-26 07:41 UTC — Claude
- Affiche chaque parfum/concentration comme sa propre carte au catalogue (`6429be2`)

## 2026-10-26 10:27 UTC — Claude
- Fusionne le bandeau de salutation et le carrousel promo en un seul hero (`3725aae`)

## 2026-10-26 17:28 UTC — Claude
- Met les photos produit en cache local (CachedNetworkImage) (`53dafaa`)

## 2026-10-26 17:31 UTC — Claude
- Ajoute le masquage des devis, comme c'était déjà possible pour les commandes (`8ec6198`)

## 2026-10-26 17:34 UTC — Claude
- Sort la barre de recherche du hero photo, la place sur fond blanc (`9407619`)

## 2026-10-26 17:41 UTC — Claude
- Agrandit la courbe du capuchon blanc sous le hero (`71a4e08`)

## 2026-10-27 02:13 UTC — Claude
- Simplifie les icônes du hero : contour blanc, sans pastille de fond (`5638eeb`)

## 2026-10-27 02:14 UTC — Claude
- Aligne la courbe du capuchon hero sur le style déjà utilisé côté Profil (`2c44534`)

## 2026-10-27 02:47 UTC — Claude
- Empêche le contenu du hero de déborder dans la zone de transition (`6a9044b`)

## 2026-10-27 02:55 UTC — Claude
- Retire le zoom sur l'icône active de la barre de navigation du bas (`564ed56`)

## 2026-10-27 03:01 UTC — Claude
- Ajoute le masquage (tout le staff) et la suppression définitive (Admin) des commandes (`748ed9b`)

## 2026-10-27 05:30 UTC — Claude
- Transforme le raccourci recherche de l'Accueil en vrai champ de texte (`11ececb`)

## 2026-10-27 06:21 UTC — Claude
- Rend les liens cliquables dans les flash infos et permet d'y joindre une photo (`5c9e64f`)

## 2026-10-27 06:25 UTC — Claude
- Ajoute la mise en forme (gras/italique/barré) dans les flash infos (`a58ecb2`)

## 2026-10-27 07:19 UTC — Claude
- Corrige les bandes grises sur les côtés de la carte sous la photo de couverture (`54d3cec`)

## 2026-10-27 07:42 UTC — Claude
- Agrandit légèrement le cadre du hero de l'Accueil (`33d21c1`)

## 2026-10-27 07:46 UTC — Claude
- Retire l'ombre portée grise du capuchon Accueil et de la barre de navigation (`0b283ce`)

## 2026-10-27 08:00 UTC — Claude
- Retire l'ombre (elevation) de la barre de recherche de l'Accueil (`632c63d`)

## 2026-10-27 08:42 UTC — Claude
- Corrige la vraie cause du contour vert sur la barre de recherche Accueil (`956d06d`)

## 2026-10-27 10:10 UTC — Claude
- Ajoute la saisie de commandes WhatsApp/directes pour un client existant (`206aac0`)

## 2026-10-27 10:59 UTC — Claude
- Corrige le prix affiché avec la mauvaise unité (ex. prix au kg avec libellé /100 g) (`519a6c0`)

## 2026-10-27 11:01 UTC — Claude
- Synchronise automatiquement le prix de base du produit avec sa variante la moins chère (`d3c9245`)

## 2026-10-27 12:49 UTC — Claude
- Importe le catalogue technique de démarrage (PDF fourni par l'utilisatrice) (`31f6bb5`)

## 2026-10-27 13:19 UTC — Claude
- Ajoute la modification des commandes et notifie le client des commandes manuelles (`c27e489`)

## 2026-10-27 13:26 UTC — Claude
- Ajoute le masquage (tout le staff) et la suppression définitive (Admin) des devis (`54ff295`)

## 2026-10-27 13:27 UTC — Claude
- Ajoute un bouton Réessayer sur les écrans Commandes/Devis en cas d'erreur (`4e029e6`)

## 2026-10-27 13:31 UTC — Claude
- Notifie tous les clients pour les services, formations et annonces publiés (`505af63`)

## 2026-10-27 15:09 UTC — Claude
- fix: un prix Gros non renseigné (0 Ar) pouvait rendre un produit gratuit (`55b77f1`)

## 2026-10-28 07:16 UTC — Claude
- data: ajoute la première formation Académie (Liquide vaisselle) (`3af3942`)

## 2026-10-28 07:19 UTC — Claude
- feat: upload de vidéos de formation directement depuis l'app (`76b7ee8`)

## 2026-10-28 07:25 UTC — Claude
- feat: ajoute plusieurs photos par module de formation Académie (`2c68585`)

## 2026-10-28 07:42 UTC — Claude
- feat: téléchargement hors-ligne des vidéos de formation (sandboxé dans l'app) (`ba1a6c1`)

## 2026-10-28 07:53 UTC — Claude
- feat: lien promo partageable par formation (jamais le contenu payant) (`55f7ffd`)

## 2026-10-28 08:00 UTC — Claude
- feat: filigrane et vérification par selfie pour les formations payantes (`4297943`)

## 2026-10-28 08:06 UTC — Claude
- feat: bucket formation privé + un seul appareil actif (protection max) (`6680e65`)

## 2026-10-28 11:53 UTC — Claude
- fix: erreur de compilation sur l'auto-attribution de l'appareil (`d8a30ad`)

## 2026-10-28 12:53 UTC — Claude
- feat: publication automatique sur Google Play à chaque build (`0708fac`)

## 2026-10-28 13:57 UTC — Claude
- Merge main (changelog auto-update) into feature branch (`9100bde`)

## 2026-10-28 14:22 UTC — Claude
- Merge main (changelog auto-update) into feature branch (`32c22ed`)

## 2026-10-28 14:29 UTC — Claude
- Merge main into feature branch (`fd3fef9`)

## 2026-10-28 15:05 UTC — Claude
- Merge main into feature branch (`05926d6`)

## 2026-10-28 15:08 UTC — Claude
- Merge main into feature branch (`0a7bc81`)

## 2026-10-28 15:09 UTC — Claude
- Merge main into feature branch (`10ed54b`)

## 2026-10-28 17:11 UTC — Claude
- Merge main into feature branch (`7c691f5`)

## 2026-10-29 02:39 UTC — Claude
- Merge main into feature branch (`06f0fe7`)

## 2026-10-29 02:56 UTC — Claude
- Merge main into feature branch (`2e8e2ef`)

## 2026-10-29 03:01 UTC — Claude
- Merge main into feature branch (`b5697d4`)

## 2026-10-29 03:04 UTC — Claude
- Merge main into feature branch (`3001543`)

## 2026-10-29 03:06 UTC — Claude
- Merge main into feature branch (`1274597`)

## 2026-10-29 03:08 UTC — Claude
- Merge main into feature branch (`44989ad`)

## 2026-10-29 03:09 UTC — Claude
- Merge main into feature branch (`072de5e`)

## 2026-10-29 03:11 UTC — Claude
- Merge main into feature branch (`9af4dbe`)

## 2026-10-29 03:12 UTC — Claude
- Merge main into feature branch (`bcbc159`)

## 2026-10-29 03:13 UTC — Claude
- Merge main into feature branch (`d336dd9`)

## 2026-10-29 03:15 UTC — Claude
- Merge main into feature branch (`6b0a2f4`)

## 2026-10-29 03:28 UTC — Claude
- Merge main into feature branch (`354bd10`)

## 2026-10-29 03:34 UTC — Claude
- Merge main into feature branch (`6d2b853`)

## 2026-10-29 03:54 UTC — Claude
- Merge main into feature branch (`d87b32f`)

## 2026-10-29 05:51 UTC — Claude
- Merge main into feature branch (`76a0b0f`)

## 2026-10-29 05:57 UTC — Claude
- Merge main into feature branch (`e7ef2d6`)

## 2026-10-29 06:04 UTC — Claude
- Merge main into feature branch (`f938cc0`)

## 2026-10-29 06:06 UTC — Claude
- Merge main into feature branch (`a78f303`)

## 2026-10-29 06:13 UTC — Claude
- Merge main into feature branch (`e2fb6a1`)

## 2026-10-29 06:15 UTC — Claude
- Merge main into feature branch (`f251111`)

## 2026-10-29 06:26 UTC — Claude
- Merge main into feature branch (`1f52137`)

## 2026-10-29 06:29 UTC — Claude
- Merge main into feature branch (`a734557`)

## 2026-10-29 07:48 UTC — Claude
- Merge main into feature branch (`6738b8f`)

## 2026-10-29 08:01 UTC — Claude
- Merge main into feature branch (`364bc5d`)

## 2026-10-29 08:13 UTC — Claude
- Merge main into feature branch (`a5e7d85`)

## 2026-10-29 08:31 UTC — Claude
- Merge main into feature branch (`d10ab3b`)

## 2026-10-29 08:40 UTC — Claude
- Merge main into feature branch (`a6a9fc7`)

## 2026-11-12 08:44 UTC — Anju-codermad
- Notification e-mail pour les nouvelles propositions producteur (#22) (`256d508`)

## 2026-11-23 13:29 UTC — Anju-codermad
- Photos produit au format horizontal 4:3 (#23) (`3248b1c`)

## 2026-11-23 13:30 UTC — Anju-codermad
- Wallet marchand Airtel : paiement direct + paiement manuel activable (#26) (`7177e43`)

## 2026-11-23 13:30 UTC — Anju-codermad
- Filigrane sur les photos produit + nom INCI proposé par Akora AI (#24) (`a01cc45`)

## 2026-11-23 13:30 UTC — Anju-codermad
- Mise à jour : passer par le Play Store pour les installations Play Store (#25) (`918f28c`)

## 2026-11-23 20:05 UTC — Anju-codermad
- Paiements : table unique payments + Edge Function payment-airtel (#27) (`84b35a0`)

## 2026-11-23 20:27 UTC — Anju-codermad
- App Airtel : nom du payeur et frais inscrits dans payments (#28) (`30d5579`)

## 2026-11-23 21:00 UTC — Anju-codermad
- Commande sans compte : phase311 + payment-airtel + nom de l'acheteur côté staff (#29) (`eb0d78e`)

## 2026-11-24 09:45 UTC — Anju-codermad
- Merge pull request #30 from Anju-codermad/claude/mvola-en-ligne (`68efbce`)

## 2026-11-24 12:59 UTC — Anju-codermad
- Merge pull request #31 from Anju-codermad/claude/mvola-036 (`2b6d4ca`)

## 2026-11-26 16:15 UTC — Anju-codermad
- Merge pull request #32 from Anju-codermad/claude/place-de-marche (`7f456b5`)

## 2026-11-30 08:34 UTC — Anju-codermad
- Merge pull request #33 from Anju-codermad/claude/analyses-labo (`cd8c4c7`)

## 2026-11-30 15:37 UTC — Claude
- Afficher les moyens de paiement acceptés à l'accueil (`d3c9f6d`)

## 2026-12-01 03:05 UTC — Claude
- Merge main into feature branch (`b4fd4a4`)

## 2026-12-01 03:37 UTC — Claude
- Merge main into feature branch (`b8b164b`)

## 2026-12-01 04:45 UTC — Claude
- Merge main into feature branch (`0592b04`)

## 2026-12-01 15:31 UTC — Claude
- Merge main into feature branch (`693cc7b`)

## 2026-12-01 15:34 UTC — Claude
- Merge main into feature branch (`a38cf33`)

## 2026-12-02 01:48 UTC — Claude
- Merge main into feature branch (`c41ccbd`)

## 2026-12-17 17:23 UTC — Anju-codermad
- Merge pull request #34 from Anju-codermad/claude/orange-money-webpay (`7d3d49e`)

## 2026-12-18 16:41 UTC — Claude
- Merge main into feature branch (`af29de2`)

## 2026-12-18 16:47 UTC — Claude
- Merge main into feature branch (`6f06874`)

## 2026-12-19 12:34 UTC — Anju-codermad
- Merge pull request #35 from Anju-codermad/claude/email-commandes (`0301133`)

## 2026-12-19 12:48 UTC — Anju-codermad
- Merge pull request #36 from Anju-codermad/claude/email-gmail (`486690d`)

## 2026-12-19 15:56 UTC — Claude
- Merge main into feature branch (`9dec4d7`)

## 2026-12-30 05:59 UTC — Claude
- Merge main into feature branch (`a1169f8`)

## 2026-12-30 06:05 UTC — Claude
- Merge main into feature branch (`f01fe39`)
