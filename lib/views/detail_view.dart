import 'package:flutter/material.dart';
import '../controllers/mbolospot_controller.dart';
import '../models/structure.dart';
import '../models/commentaire.dart';
import '../models/media_menu.dart';

class DetailView extends StatefulWidget {
  final MboloSpotController controller;
  final Structure structure;

  const DetailView({super.key, required this.controller, required this.structure});

  @override
  State<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<DetailView> {
  static const Color bgColor = Color(0xFFF6F8F5);
  static const Color emeraldGreen = Color(0xFF0E5A3E);
  static const Color solarGold = Color(0xFFF4A261);

  late Future<List<Commentaire>> _futureCommentaires;
  late Future<List<MediaMenu>> _futureMenus;

  @override
  void initState() {
    super.initState();
    _rafraichirTout();
  }

  void _rafraichirTout() {
    setState(() {
      _futureCommentaires = widget.controller.getCommentaires(widget.structure.id);
      _futureMenus = widget.controller.getMediaMenus(widget.structure.id);
    });
  }

  // Popup réservé au GESTIONNAIRE pour ajouter un plat/chambre
  void _afficherPopupAjoutMenu(BuildContext context) {
    final _titreController = TextEditingController();
    final _prixController = TextEditingController();
    final _photoController = TextEditingController(text: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=500&q=80');
    bool _isLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStatePopup) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Text('Ajouter un plat / chambre', style: TextStyle(color: emeraldGreen, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _titreController,
                      decoration: InputDecoration(
                        labelText: 'Titre (Ex: Poulet Nyembwe)',
                        filled: true,
                        fillColor: bgColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _prixController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Prix (FCFA)',
                        filled: true,
                        fillColor: bgColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _photoController,
                      decoration: InputDecoration(
                        labelText: 'URL de l\'image',
                        filled: true,
                        fillColor: bgColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: solarGold,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isLoading ? null : () async {
                    if (_titreController.text.isEmpty || _prixController.text.isEmpty) return;
                    setStatePopup(() => _isLoading = true);
                    try {
                      await widget.controller.ajouterMenuOuChambre(
                        structure: widget.structure,
                        titre: _titreController.text,
                        prix: double.parse(_prixController.text),
                        photoUrl: _photoController.text,
                      );
                      Navigator.pop(context);
                      _rafraichirTout();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Menu ajouté avec succès !'), backgroundColor: emeraldGreen));
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Erreur : $e'), backgroundColor: Colors.red));
                    } finally {
                      setStatePopup(() => _isLoading = false);
                    }
                  },
                  child: _isLoading 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Ajouter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Popup pour ajouter un avis (Client)
  void _afficherPopupAvis(BuildContext context) {
    final _nomController = TextEditingController(text: widget.controller.utilisateurConnecte?.nom ?? '');
    final _messageController = TextEditingController();
    int _noteSaisie = 5;
    bool _isLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStatePopup) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Text('Laisser un avis', style: TextStyle(color: emeraldGreen, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _nomController,
                      decoration: InputDecoration(
                        labelText: 'Votre nom',
                        filled: true,
                        fillColor: bgColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Votre note', style: TextStyle(color: Colors.grey)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < _noteSaisie ? Icons.star : Icons.star_border,
                            color: solarGold,
                            size: 32,
                          ),
                          onPressed: () => setStatePopup(() => _noteSaisie = index + 1),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _messageController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Votre message',
                        filled: true,
                        fillColor: bgColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: emeraldGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isLoading ? null : () async {
                    if (_nomController.text.isEmpty || _messageController.text.isEmpty) return;
                    setStatePopup(() => _isLoading = true);
                    try {
                      await widget.controller.posterCommentaire(
                        structureId: widget.structure.id,
                        clientNom: _nomController.text,
                        note: _noteSaisie.toDouble(),
                        message: _messageController.text,
                      );
                      Navigator.pop(context);
                      _rafraichirTout();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Avis publié avec succès !'), backgroundColor: emeraldGreen));
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Erreur : $e'), backgroundColor: Colors.red));
                    } finally {
                      setStatePopup(() => _isLoading = false);
                    }
                  },
                  child: _isLoading 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Publier', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final estGestionnaire = widget.controller.utilisateurConnecte?.id == widget.structure.gestionnaireId;

    return Scaffold(
      backgroundColor: bgColor,
      body: Scrollbar(
        radius: const Radius.circular(10),
        child: CustomScrollView(
        slivers: [
          // Header immersif avec image
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: emeraldGreen,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.structure.nom,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, shadows: [
                  Shadow(color: Colors.black45, blurRadius: 6)
                ]),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    widget.structure.photoPrincipale, 
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: Colors.grey[300]),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black.withOpacity(0.85), Colors.transparent],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Contenu principal
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges (Catégorie, Quartier & Prix)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(color: emeraldGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                            child: Text(widget.structure.categorie, style: const TextStyle(color: emeraldGreen, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(16)),
                            child: Text(widget.structure.quartier, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(color: solarGold, borderRadius: BorderRadius.circular(16)),
                        child: Text('${widget.structure.prixMoyen.toInt()} FCFA', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Barre d'actions interactives (Appeler, Itinéraire, Partager)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildActionButton(Icons.phone, 'Appeler', () {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('📞 Appel vers l\'établissement...')));
                        }),
                        _buildActionButton(Icons.map, 'Itinéraire', () {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('📍 Itinéraire vers ${widget.structure.quartier}...')));
                        }),
                        _buildActionButton(Icons.share, 'Partager', () {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('🔗 Lien de ${widget.structure.nom} copié !')));
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  
                  const Text('À propos', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: emeraldGreen)),
                  const SizedBox(height: 8),
                  Text(
                    widget.structure.description,
                    style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.6),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Section Menus / Chambres
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Menus & Services', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: emeraldGreen)),
                      if (estGestionnaire)
                        ElevatedButton.icon(
                          onPressed: () => _afficherPopupAjoutMenu(context),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Ajouter'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: solarGold,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Menus réels depuis XMLForge
                  FutureBuilder<List<MediaMenu>>(
                    future: _futureMenus,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: solarGold));
                      }
                      final menus = snapshot.data ?? [];
                      if (menus.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                          child: Row(
                            children: const [
                              Icon(Icons.restaurant_menu, color: Colors.grey),
                              SizedBox(width: 12),
                              Expanded(child: Text('Aucun menu ou service enregistré pour l\'instant.', style: TextStyle(color: Colors.grey, fontSize: 13))),
                            ],
                          ),
                        );
                      }

                      return SizedBox(
                        height: 160,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: menus.length,
                          itemBuilder: (context, index) {
                            return _buildMenuCard(menus[index]);
                          },
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // Section Avis
                  const Text('Avis Clients', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: emeraldGreen)),
                  const SizedBox(height: 14),
                  
                  // Avis réels depuis XMLForge
                  FutureBuilder<List<Commentaire>>(
                    future: _futureCommentaires,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: solarGold));
                      }
                      final avis = snapshot.data ?? [];
                      if (avis.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                          child: const Text('Aucun avis pour le moment. Soyez le premier à donner votre opinion ! 🌴', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                        );
                      }

                      return Column(
                        children: avis.map((c) => _buildAvisCard(c)).toList(),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 100),
                ],
              ),
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _afficherPopupAvis(context),
        backgroundColor: emeraldGreen,
        icon: const Icon(Icons.rate_review, color: Colors.white),
        label: const Text('Laisser un avis', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: emeraldGreen, size: 22),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildMenuCard(MediaMenu menu) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.network(
              menu.photoUrl,
              height: 95,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: Colors.grey[300], child: const Icon(Icons.restaurant, color: Colors.grey)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(menu.titre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${menu.prix.toInt()} FCFA', style: const TextStyle(color: solarGold, fontWeight: FontWeight.w900, fontSize: 12)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAvisCard(Commentaire commentaire) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(commentaire.clientNom, style: const TextStyle(fontWeight: FontWeight.bold, color: emeraldGreen, fontSize: 15)),
              Row(
                children: List.generate(5, (index) => Icon(
                  index < commentaire.note ? Icons.star : Icons.star_border,
                  size: 16, color: solarGold,
                )),
              )
            ],
          ),
          const SizedBox(height: 6),
          Text(commentaire.message, style: const TextStyle(color: Colors.black87, height: 1.4, fontSize: 13)),
        ],
      ),
    );
  }
}
