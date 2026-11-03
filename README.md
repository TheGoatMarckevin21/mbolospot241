# 🌴 MboloSpot241

Bienvenue sur le dépôt de **MboloSpot241**, l'application qui répertorie les meilleurs restaurants, hôtels, bars, salles de sport et aires de jeu au Gabon (Libreville : Glass, Louis, Sablière, Charbonnages, Angondjé).

---

## 🎨 Guide pour l'intégration du Design (Style)

Ce projet respecte strictement l'architecture **MVC** (Modèle - Vue - Contrôleur).
Pour modifier le visuel, tu n'as pas besoin de toucher à la logique de la base de données ! Tout se passe dans le dossier **`lib/views/`**.

### L'identité visuelle : "Tropical Chic" 🇬🇦
Nous utilisons une palette moderne et haut de gamme. Voici les couleurs définies dans les Vues :
*   **Fond de l'application (Gris-Vert très doux)** : `Color(0xFFF6F8F5)`
*   **Vert Émeraude profond (Textes principaux, Icônes)** : `Color(0xFF0E5A3E)`
*   **Or Solaire (Prix, Boutons d'action, Étoiles)** : `Color(0xFFF4A261)`
*   **Angles** : Les cartes utilisent des bords très arrondis `BorderRadius.circular(24)` ou `28`.

### Où modifier les écrans ?
1.  **L'accueil** : `lib/views/home_view.dart` (C'est ici qu'il y a la barre de recherche, les catégories et la liste des établissements).
2.  **La page de détails** : `lib/views/detail_view.dart` (C'est la page qui s'ouvre quand on clique sur un établissement. Elle a une grande image qui se fond dans le menu du haut, et la liste des avis clients).

### Comment tester tes modifications en direct ?
1.  Assure-toi d'avoir installé Flutter et Android Studio.
2.  Ouvre le projet.
3.  Ouvre le terminal et tape `flutter pub get` pour installer les dépendances (comme le package crypto).
4.  Lance un émulateur Android.
5.  Appuie sur **Play**.
6.  **Magie du Hot Reload** : À chaque fois que tu fais Ctrl+S (Sauvegarder) après avoir modifié une couleur ou une marge, l'écran de ton émulateur se mettra à jour instantanément sans avoir à recharger toute l'application !

---

## 🛠️ Côté Technique (Base de données)

Le Backend fonctionne via **XMLForge** avec une connexion TCP sur le port `3307`. 
*   `lib/services/xmlforge_service.dart` : Gère le réseau.
*   `lib/controllers/mbolospot_controller.dart` : Contient toutes les requêtes SQL (Recherche, Ajout d'avis, Ajout de structure).
*   `lib/models/` : Contient les plans de nos données (Structure, Commentaire, Utilisateur).

### 🔑 Astuce : Le mode Super Admin
Pour tester l'affichage des boutons cachés (comme le bouton d'ajout de restaurant), va dans `lib/main.dart` et vérifie que le `role` de l'utilisateur simulé est bien défini sur `'SUPER_ADMIN'` (et non `'CLIENT'`).
