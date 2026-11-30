import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../controllers/mbolospot_controller.dart';
import '../models/structure.dart';
import '../models/utilisateur.dart';
import 'detail_view.dart';
import 'form_structure_view.dart';

class HomeView extends StatefulWidget {
  final MboloSpotController controller;

  const HomeView({super.key, required this.controller});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  // Palette Premium Tropical Chic
  static const Color bgColor = Color(0xFFF6F8F5);
  static const Color emeraldGreen = Color(0xFF0E5A3E);
  static const Color solarGold = Color(0xFFF4A261);

  String? quartierSelectionne;
  String? categorieSelectionnee;
  double budgetMax = 200000;
  String rechercheTexte = '';

  // Position GPS et état du chargement GPS
  Position? _currentPosition;
  bool _isLoadingGps = false;

  // Coordonnées approximatives des quartiers de Libreville pour le calcul de distance
  final Map<String, Map<String, double>> quartierCoords = {
    'Glass': {'lat': 0.3845, 'lng': 9.4412},
    'Louis': {'lat': 0.3925, 'lng': 9.4531},
    'Sablière': {'lat': 0.4350, 'lng': 9.3850},
    'Charbonnages': {'lat': 0.4520, 'lng': 9.3750},
    'Angondjé': {'lat': 0.4850, 'lng': 9.4150},
    'Nzeng-Ayong': {'lat': 0.3950, 'lng': 9.4700},
    'Akanda': {'lat': 0.5000, 'lng': 9.4300},
  };

  // Liste des favoris locaux
  final Set<String> favorisIds = {};

  final List<String> quartiers = ['Tous', 'Glass', 'Louis', 'Sablière', 'Charbonnages', 'Angondjé', 'Nzeng-Ayong', 'Akanda'];
  
  final List<Map<String, String>> categories = [
    {'nom': 'Restaurant', 'icon': '🍽️'},
    {'nom': 'Hôtel', 'icon': '🏨'},
    {'nom': 'Salle de sport', 'icon': '🏋️'},
    {'nom': 'Bar', 'icon': '🍹'},
    {'nom': 'Aire de jeu', 'icon': '🎠'},
    {'nom': 'Pharmacie', 'icon': '💊'},
    {'nom': 'Librairie', 'icon': '📚'},
    {'nom': 'Station', 'icon': '⛽'},
    {'nom': 'Banque', 'icon': '🏧'},
  ];

  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    quartierSelectionne = 'Tous';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _rafraichirRecherche() {
    setState(() {}); 
  }

  // Activer la géolocalisation réelle via Geolocator
  Future<void> _trierParGeolocalisation() async {
    setState(() => _isLoadingGps = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Le GPS du téléphone est désactivé.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Permissions de localisation refusées.');
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        _isLoadingGps = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('📍 Position GPS active : Lieux triés par proximité !'), backgroundColor: emeraldGreen),
        );
      }
    } catch (e) {
      setState(() => _isLoadingGps = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Erreur GPS : $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // BottomSheet pour changer de rôle en direct
  void _afficherSelecteurDeRole() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('🎭 Simulateur de Rôle (Démo)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: emeraldGreen)),
              const SizedBox(height: 8),
              const Text('Choisissez un rôle pour tester les droits d\'accès :', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),
              _buildRoleOption('👑 Super Admin', 'SUPER_ADMIN', 'admin_001', 'Marc (Admin)', 'admin@mbolospot.ga', 'Accès total + Création d\'établissements'),
              _buildRoleOption('👔 Gestionnaire', 'GESTIONNAIRE', 'gest2', 'Gérant Mayena', 'gerant@mayena.ga', 'Gestion des menus du restaurant'),
              _buildRoleOption('👤 Client / Visiteur', 'CLIENT', 'client_101', 'Paul (Client)', 'paul@gmail.com', 'Consultation, avis et favoris'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRoleOption(String titre, String role, String id, String nom, String email, String desc) {
    final isSelected = widget.controller.utilisateurConnecte?.role == role;
    return GestureDetector(
      onTap: () {
        setState(() {
          widget.controller.utilisateurConnecte = Utilisateur(id: id, nom: nom, email: email, role: role);
        });
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Rôle changé pour : $titre'), backgroundColor: emeraldGreen),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? emeraldGreen.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? emeraldGreen : Colors.grey.shade200, width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isSelected ? emeraldGreen : Colors.black87)),
                  Text(desc, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: emeraldGreen),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.controller.utilisateurConnecte;
    
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Interactif
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _afficherSelecteurDeRole,
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: emeraldGreen,
                            child: Text(user?.nom[0] ?? 'M', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        user?.nom ?? 'Invité', 
                                        style: const TextStyle(color: Colors.black87, fontSize: 15, fontWeight: FontWeight.bold),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(color: solarGold.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                                      child: Text(user?.role ?? 'CLIENT', style: const TextStyle(color: solarGold, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                const Text('Changer de rôle 🔄', style: TextStyle(color: Colors.grey, fontSize: 11)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Bouton GPS "Autour de moi"
                      Container(
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: _currentPosition != null ? solarGold : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                        ),
                        child: IconButton(
                          icon: _isLoadingGps 
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: emeraldGreen, strokeWidth: 2))
                              : Icon(Icons.near_me, color: _currentPosition != null ? Colors.white : emeraldGreen),
                          tooltip: "Trier par proximité GPS",
                          onPressed: _trierParGeolocalisation,
                        ),
                      ),
                      // Bouton Super Admin (+)
                      if (user?.role == 'SUPER_ADMIN')
                        Container(
                          decoration: BoxDecoration(
                            color: emeraldGreen,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: emeraldGreen.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.add, color: Colors.white),
                            tooltip: "Ajouter un établissement",
                            onPressed: () async {
                              final resultat = await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => FormStructureView(controller: widget.controller)),
                              );
                              if (resultat == true) _rafraichirRecherche();
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Barre de Recherche
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 6.0),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => rechercheTexte = val.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Rechercher un établissement...',
                  prefixIcon: const Icon(Icons.search, color: emeraldGreen),
                  suffixIcon: rechercheTexte.isNotEmpty 
                      ? IconButton(icon: const Icon(Icons.clear, color: Colors.grey), onPressed: () { _searchController.clear(); setState(() => rechercheTexte = ''); }) 
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                ),
              ),
            ),

            // Filtres (Quartier + Budget)
            _buildFiltresCompact(),
            
            const SizedBox(height: 8),
            
            // Catégories (avec services publics)
            _buildCategories(),
            
            const SizedBox(height: 8),
            
            // Liste des lieux
            Expanded(child: _buildListeStructures()),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltresCompact() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 6.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: emeraldGreen.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            const Icon(Icons.location_on, color: emeraldGreen, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: quartierSelectionne,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 18),
                  style: const TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.w600),
                  items: quartiers.map((q) => DropdownMenuItem(value: q, child: Text(q))).toList(),
                  onChanged: (val) {
                    setState(() => quartierSelectionne = val);
                    _rafraichirRecherche();
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(height: 20, width: 1, color: Colors.grey.shade200),
            const SizedBox(width: 12),
            Text(
              '${budgetMax.toInt() ~/ 1000}k FCFA',
              style: const TextStyle(color: emeraldGreen, fontWeight: FontWeight.bold, fontSize: 13),
            ),
            SizedBox(
              width: 100,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                ),
                child: Slider(
                  value: budgetMax,
                  min: 5000,
                  max: 200000,
                  divisions: 39,
                  activeColor: solarGold,
                  inactiveColor: Colors.grey.shade200,
                  onChanged: (val) => setState(() => budgetMax = val),
                  onChangeEnd: (val) => _rafraichirRecherche(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = categorieSelectionnee == cat['nom'];

          return GestureDetector(
            onTap: () {
              setState(() {
                categorieSelectionnee = isSelected ? null : cat['nom'];
              });
              _rafraichirRecherche();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isSelected ? solarGold : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: isSelected 
                    ? [BoxShadow(color: solarGold.withOpacity(0.4), blurRadius: 6, offset: const Offset(0, 3))]
                    : [const BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1))],
              ),
              alignment: Alignment.center,
              child: Text(
                '${cat['icon']} ${cat['nom']}',
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildListeStructures() {
    return FutureBuilder<List<Structure>>(
      future: widget.controller.chercherStructures(
        quartier: quartierSelectionne == 'Tous' ? null : quartierSelectionne,
        categorie: categorieSelectionnee,
        budgetMax: budgetMax.toInt(),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: emeraldGreen));
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
        }

        var structures = snapshot.data ?? [];
        
        // Filtre texte
        if (rechercheTexte.isNotEmpty) {
          structures = structures.where((s) => 
            s.nom.toLowerCase().contains(rechercheTexte) || 
            s.description.toLowerCase().contains(rechercheTexte)
          ).toList();
        }

        // Tri par proximité GPS si activé
        if (_currentPosition != null) {
          structures.sort((a, b) {
            final coordA = quartierCoords[a.quartier] ?? {'lat': 0.39, 'lng': 9.45};
            final coordB = quartierCoords[b.quartier] ?? {'lat': 0.39, 'lng': 9.45};
            
            double distA = Geolocator.distanceBetween(_currentPosition!.latitude, _currentPosition!.longitude, coordA['lat']!, coordA['lng']!);
            double distB = Geolocator.distanceBetween(_currentPosition!.latitude, _currentPosition!.longitude, coordB['lat']!, coordB['lng']!);
            
            return distA.compareTo(distB);
          });
        }

        if (structures.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.travel_explore, size: 70, color: emeraldGreen.withOpacity(0.3)),
                const SizedBox(height: 12),
                const Text("Aucun spot trouvé", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: emeraldGreen)),
                const SizedBox(height: 4),
                const Text("Modifiez vos filtres ou votre recherche 🌴", style: TextStyle(color: Colors.grey, fontSize: 14)),
              ],
            ),
          );
        }

        return Scrollbar(
          radius: const Radius.circular(10),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            itemCount: structures.length,
            itemBuilder: (context, index) {
              return _buildStructureCard(structures[index]);
            },
          ),
        );
      },
    );
  }

  Widget _buildStructureCard(Structure structure) {
    final estFavori = favorisIds.contains(structure.id);

    // Calcul de la distance si le GPS est actif
    String? distanceStr;
    if (_currentPosition != null) {
      final coord = quartierCoords[structure.quartier] ?? {'lat': 0.39, 'lng': 9.45};
      final meters = Geolocator.distanceBetween(_currentPosition!.latitude, _currentPosition!.longitude, coord['lat']!, coord['lng']!);
      distanceStr = '${(meters / 1000).toStringAsFixed(1)} km';
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => DetailView(controller: widget.controller, structure: structure),
        ));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        height: 230,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: emeraldGreen.withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 8))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                structure.photoPrincipale,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[200], child: const Center(child: Icon(Icons.broken_image, color: Colors.grey))),
              ),
              Positioned(
                bottom: 0, left: 0, right: 0,
                height: 130,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black87, Colors.transparent],
                    ),
                  ),
                ),
              ),
              // Bouton Favori
              Positioned(
                top: 16, left: 16,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (estFavori) favorisIds.remove(structure.id); else favorisIds.add(structure.id);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Colors.black26, shape: BoxShape.circle),
                    child: Icon(estFavori ? Icons.favorite : Icons.favorite_border, color: estFavori ? Colors.red : Colors.white, size: 20),
                  ),
                ),
              ),
              // Badge Prix ou Distance GPS
              Positioned(
                top: 16, right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: distanceStr != null ? emeraldGreen : solarGold, 
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    distanceStr ?? '${structure.prixMoyen.toInt()} FCFA',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                ),
              ),
              Positioned(
                bottom: 16, left: 20, right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      structure.nom,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: solarGold, size: 16),
                        const SizedBox(width: 4),
                        Text(structure.quartier, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
                          child: Text(structure.categorie, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        )
                      ],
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
}
