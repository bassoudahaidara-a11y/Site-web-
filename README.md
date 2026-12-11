# WhatsApp Bassouda

Prototype PWA mobile-first d'une messagerie légère, créé pour évoluer vers une vraie application de communication.

## État actuel
- Interface responsive inspirée des habitudes des applications de messagerie.
- Liste de discussions de démonstration, recherche et navigation mobile.
- Conversation locale de démonstration (les messages restent dans la mémoire de la page).
- Onglets Discussions, Statuts et Appels.
- Manifest PWA et service worker pour la mise en cache de l'interface.

## Important
Cette première version est une **maquette interactive côté navigateur**, pas encore un service de messagerie Internet. Aucun compte réel, message distant, notification push, chiffrement de bout en bout, transfert de média ni appel audio/vidéo n'est opérationnel.

## Prochaines étapes
1. Choisir et configurer un backend (par exemple Supabase) pour authentification, base de données temps réel et stockage.
2. Ajouter les profils, contacts, conversations privées et groupes avec règles de sécurité.
3. Ajouter la synchronisation incrémentale, la compression et les limites de médias pour réduire la consommation de données.
4. Ajouter notifications push.
5. Ajouter WebRTC et un serveur de signalisation pour les appels audio/vidéo.
6. Concevoir et auditer un chiffrement de bout en bout avant de présenter les conversations comme privées/sécurisées.

## Tester
Servir le dossier avec un serveur web local ou publier le dépôt avec GitHub Pages. Le service worker exige localhost ou HTTPS.
