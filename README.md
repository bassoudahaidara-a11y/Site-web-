# WhatsApp Bassouda

Prototype PWA mobile-first d'une messagerie légère, créé pour évoluer vers une vraie application de communication.

## État actuel
- Écran d'accueil et formulaires d'inscription / connexion (nom, téléphone, e-mail et mot de passe).
- Mode démo accessible sans créer de compte.
- Les formulaires d'authentification sont uniquement visuels : aucune vérification serveur ni création de compte réelle.
- Les mots de passe, numéros et e-mails saisis ne sont pas enregistrés par cette maquette.
- Interface responsive, liste de discussions, recherche, filtres Toutes / Non lues / Favoris et navigation mobile.
- Conversations améliorées : bulles plus lisibles, horodatage et indication visuelle des messages envoyés.
- Messages texte de démonstration conservés localement dans le navigateur (pas de synchronisation Internet).
- Enregistrement et lecture de notes vocales locales via le microphone, avec permission navigateur et limite de deux minutes ; les fichiers audio restent temporaires et ne sont pas transmis.
- Pièces jointes locales : aperçu image/vidéo/audio et accès aux PDF/fichiers texte, avec types autorisés et limite de 10 Mo ; aucun fichier n’est téléversé.
- Profil local de démonstration : nom, biographie, préférences et thème conservés dans le navigateur ; aperçu de photo disponible pendant la session.
- Espace Contacts avec recherche et raccourci vers les conversations de démonstration.
- Espace Groupes avec cartes de présentation et création de groupes en aperçu local, conservés dans le navigateur.
- Espaces Chaînes, Statuts et Appels avec cartes et historiques de démonstration ; les abonnements aux chaînes sont conservés localement, les actions réseau restent à connecter.
- Espace Paramètres avec préférences interactives conservées localement (économie de données, confirmations de lecture, affichage compact) et accès au profil.
- Navigation mobile inférieure dédiée, en complément de la navigation latérale sur grand écran.
- Interface visuelle harmonisée sur tous les espaces, avec cartes, états vides, retours d’action et adaptations aux petits écrans.
- Manifest PWA et service worker avec cache limité aux ressources de même origine, actualisation réseau de la page et suppression des anciens caches.
- Premières protections navigateur : politique CSP via meta, politique de référent, permissions caméra/micro et restrictions des objets intégrés.

## Important
Cette version est une **maquette interactive côté navigateur**, pas encore un service de messagerie Internet. Les pièces jointes et les notes vocales sont uniquement locales et temporaires ; elles ne sont pas téléversées. Aucun compte réel, message distant, notification push, chiffrement de bout en bout, transfert de média ni appel audio/vidéo n'est opérationnel. Les notes vocales sont des enregistrements temporaires sur l'appareil : elles ne sont ni envoyées ni synchronisées.

## Prochaines étapes techniques
1. Configurer un backend d'authentification (par exemple Supabase) et vérifier les e-mails / numéros selon les moyens disponibles.
2. Ajouter les profils et les paramètres de compte, avec des politiques de sécurité adaptées.
3. Créer les tables de conversations, membres, messages et accusés de réception, avec des règles d'accès (RLS).
4. Ajouter le stockage sécurisé des avatars et médias.
5. Ajouter la synchronisation incrémentale, la pagination et la compression pour réduire la consommation de données.
6. Ajouter les notifications push.
7. Ajouter WebRTC et un serveur de signalisation pour les appels audio/vidéo.
8. Concevoir et auditer un chiffrement de bout en bout avant de présenter les conversations comme privées/sécurisées.

## Tester
Servir le dossier avec un serveur web local ou publier le dépôt avec GitHub Pages. Le service worker exige localhost ou HTTPS.


## Sécurité : état et limites
- Ne saisissez pas de vrais mots de passe ou données confidentielles dans la maquette : les formulaires de compte ne sont pas reliés à un serveur.
- La politique CSP actuelle est déclarée dans le HTML et autorise encore les scripts et styles intégrés, nécessaires à cette version monofichier. Elle constitue une première barrière, pas une configuration idéale.
- Les directives de sécurité qui doivent être envoyées comme en-têtes HTTP (notamment `Content-Security-Policy` avec `frame-ancestors`, `Strict-Transport-Security`, `X-Content-Type-Options` et `Permissions-Policy`) doivent être configurées chez l’hébergeur. Une balise meta ne remplace pas ces en-têtes.
- Le service worker ne met en cache que les requêtes GET de même origine, évite les chemins API et utilise le réseau en priorité pour la page principale. Il ne doit jamais être considéré comme un système d'authentification ou de chiffrement.
- Avant le lancement public : backend d'authentification, règles d'accès serveur (RLS), validation côté serveur, limitation de débit, journalisation sans secrets, stockage privé des médias, HTTPS et audit indépendant du chiffrement de bout en bout.


### Interface et icônes
- Les commandes principales utilisent désormais des icônes SVG vectorielles intégrées (navigation, appels audio/vidéo, pièces jointes, emoji, microphone, envoi et réglages). Elles restent nettes sur écran haute densité et ne dépendent pas d'une police d'icônes ou d'un service externe.
- Les boutons d'action ont des zones tactiles, des états de survol/focus et des libellés accessibles. Les appels restent des commandes de démonstration tant que la téléphonie réelle n'est pas intégrée.


### Espace Vidéos (première version)
- Rubrique Vidéos dans les navigations ordinateur et mobile.
- Ajout de liens YouTube publics et lecture intégrée via le lecteur YouTube sans cookies.
- Bibliothèque locale des liens enregistrés, recherche dans cette bibliothèque et retrait des éléments.
- Limites : la recherche globale dans le catalogue YouTube nécessite l’API YouTube Data et une configuration serveur ; aucun téléchargement de vidéos YouTube n’est proposé. Le téléchargement hors connexion devra être réservé aux fichiers appartenant à l’utilisateur ou autorisés par leur auteur.


### Amélioration générale — navigation mobile
- Ajout d’une barre de navigation mobile fixe avec accès direct aux Messages, Groupes, Statuts, Vidéos et Paramètres.
- Icônes SVG cohérentes avec la navigation de bureau, états actifs visibles et attributs d’accessibilité (`aria-label`, `aria-current`).
- Prise en compte de la zone de sécurité inférieure des téléphones et masquage de la barre pendant une conversation ouverte.
- Cette amélioration concerne l’interface ; les fonctions nécessitant un serveur restent signalées comme démonstratives.


### Amélioration générale — profil et préférences
- La photo de profil choisie dans l’aperçu local est désormais conservée sur l’appareil avec une limite de 1 Mo.
- Le nom et la biographie sont restaurés à l’ouverture de l’application et rechargés dans la fenêtre de profil.
- Le profil et sa photo restent locaux à cet appareil ; ils ne sont pas synchronisés avec d’autres utilisateurs.
- Le thème choisi reste enregistré localement.


### Troisième et dernière amélioration générale — fiabilité de l’interface
- Suppression d’une seconde barre de navigation mobile qui faisait apparaître des commandes en double.
- Les notifications d’action sont désormais affichées au-dessus de toutes les rubriques, y compris lorsque la conversation n’est pas ouverte, et annoncées aux lecteurs d’écran.
- L’ouverture de l’onglet Paramètres ne déclenche plus automatiquement la fenêtre Profil ; celle-ci reste accessible depuis le bouton de modification du profil.
- Correction de l’actualisation de la photo miniature après l’enregistrement du profil.
- Cache du service worker actualisé pour que les appareils récupèrent la nouvelle interface.
- Ces corrections améliorent la maquette locale ; elles ne remplacent pas un serveur de comptes, de messages, d’appels ou de stockage.


### Vérifications et fondations — décembre 2026
- Autorisation navigateur de la caméra limitée à la même origine, afin de ne pas bloquer une future intégration d'appels vidéo ; l'accès effectif reste soumis à l'autorisation explicite de l'utilisateur.
- Politique CSP : autorisation explicite du lecteur YouTube sans cookies. Les connexions réseau restent limitées à la même origine tant que l'URL exacte du projet Supabase n'est pas configurée ; aucun domaine externe générique n'est autorisé.
- Ajout d'une icône SVG et déclaration PWA complète (nom, portée, couleurs et icône).
- Cache hors connexion version 12 : la page, le manifeste et l'icône de l'application sont pré-mis en cache. Les médias externes et les appels ne sont pas téléchargés en arrière-plan.
- Architecture cible : Supabase Auth pour les comptes, Postgres avec RLS pour les conversations et membres, Realtime pour les nouveaux messages, Storage privé pour les médias, Web Push pour les notifications et WebRTC avec signalisation serveur pour les appels.
- Économie de données : pagination des conversations, synchronisation incrémentale par curseur, images miniatures, chargement des médias uniquement à la demande, compression côté client avant envoi lorsque possible, et file d'attente hors connexion. Ces mécanismes nécessitent le backend et le stockage distant ; ils ne sont pas encore présentés comme actifs.
- Limite importante : aucun compte Supabase n'est configuré dans le dépôt. Les clés privées ne doivent jamais être placées dans le code du navigateur. L'intégration réelle nécessitera l'URL et la clé publique anon du projet, puis des politiques RLS vérifiées ; les secrets serveur resteront côté serveur.


## Assistant IA Groq et préparation Android — décembre 2026
- Ajout d'un panneau d'assistant IA dans l'en-tête des conversations, pensé pour l'aide aux exercices en français.
- Le navigateur appelle uniquement la fonction Supabase `groq-assistant`. La clé `GROQ_API_KEY` doit être ajoutée comme secret dans Supabase Edge Function Secrets ; elle ne doit jamais être copiée dans `config.js`, l'APK ou GitHub.
- La fonction exige une session utilisateur Supabase valide, limite le nombre et la taille des messages et appelle l'API Groq avec le modèle `llama-3.3-70b-versatile`. Les quotas et disponibilités dépendent du compte Groq ; « gratuit » ne signifie pas illimité.
- Ajout d'une migration SQL initiale : profils, conversations, membres, messages, index, règles RLS et bucket privé pour médias. Cette migration doit être exécutée dans le projet Supabase avant l'utilisation réelle.
- Authentification e-mail Supabase raccordée dans le navigateur. L'inscription peut nécessiter la confirmation e-mail ; la connexion par numéro nécessite encore un fournisseur SMS et n'est pas activée.
- Les valeurs `SUPABASE_URL` et `SUPABASE_ANON_KEY` de `config.js` sont des paramètres publics à renseigner après création du projet. Aucun secret serveur n'y est autorisé.
- Ajout de Capacitor et d'un workflow GitHub Actions pour générer un APK Android de test et le publier comme artefact de compilation.
- Le profil ne reçoit plus automatiquement le nom du propriétaire du projet : chaque personne choisit son propre nom d'affichage.
- Le workflow Android doit être exécuté et son artefact vérifié avant de déclarer l'APK prêt. Le backend doit être configuré séparément.


## Hors connexion et SMS (mise à jour)
- La coque de l’application est mise en cache par le service worker et les messages texte de démonstration déjà enregistrés restent sur le même téléphone. Cela permet de consulter l’historique local sans Internet, dans la limite du stockage disponible.
- L’envoi vers un autre téléphone n’est pas possible sans aucun réseau. Les messages ne sont pas encore synchronisés entre utilisateurs ou appareils ; une file d’attente serveur nécessitera l’activation complète du backend.
- Le bouton **SMS** dans une conversation ouvre l’application SMS Android avec le numéro demandé et le texte prérempli. L’utilisateur vérifie puis confirme lui-même l’envoi. Le réseau mobile et les éventuels frais de l’opérateur restent nécessaires.
- Dans Paramètres, **Exporter mes messages** crée une sauvegarde JSON locale. Les pièces jointes temporaires et les notes vocales ne sont pas incluses dans cette sauvegarde.
- Les appels vidéo nécessitent une connexion Internet ; ils ne fonctionnent pas par SMS ni hors connexion.
