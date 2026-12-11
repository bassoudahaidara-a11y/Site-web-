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
- Profil local de démonstration avec aperçu de photo et choix de thème.
- Espace Contacts avec recherche et raccourci vers les conversations de démonstration.
- Espace Groupes avec cartes de présentation et création de groupes en aperçu local.
- Espaces Chaînes, Statuts et Appels avec cartes et historiques de démonstration ; les actions réseau restent à connecter.
- Espace Paramètres avec préférences interactives locales et accès au profil.
- Navigation mobile inférieure dédiée, en complément de la navigation latérale sur grand écran.
- Interface visuelle harmonisée sur tous les espaces, avec cartes, états vides, retours d’action et adaptations aux petits écrans.
- Manifest PWA et service worker pour la mise en cache de l'interface.

## Important
Cette version est une **maquette interactive côté navigateur**, pas encore un service de messagerie Internet. Aucun compte réel, message distant, notification push, chiffrement de bout en bout, transfert de média ni appel audio/vidéo n'est opérationnel. Les notes vocales sont des enregistrements temporaires sur l'appareil : elles ne sont ni envoyées ni synchronisées.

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
