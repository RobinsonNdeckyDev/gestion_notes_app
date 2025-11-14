import 'package:flutter/material.dart';
import 'package:gestion_notes_app/services/auth.service.dart';
import 'package:gestion_notes_app/views/auth/login.interface.dart';
import 'package:gestion_notes_app/views/create.interface.dart';
import 'package:gestion_notes_app/views/details.interface.dart';
import 'package:gestion_notes_app/views/favoris.interface.dart';
import 'package:gestion_notes_app/views/profile.interface.dart';
import 'package:gestion_notes_app/views/update.interface.dart';
import '../models/user.dart';
import '../models/note.dart';
import '../database/daos/note_dao.dart';

// Extension pour tronquer les chaînes de caractères
extension StringExtension on String {
  String truncate(int maxLength) {
    if (length <= maxLength) {
      return this;
    }
    return '${substring(0, maxLength)}...';
  }
}

class NotesInterface extends StatefulWidget {
  final User user;
  final Note note;
  const NotesInterface({super.key, required this.user, required this.note});

  @override
  State<NotesInterface> createState() => _NotesInterfaceState();
}

class _NotesInterfaceState extends State<NotesInterface> {
  // État de chargement
  bool _isLoading = false;

  // DAO
  final noteDao = NoteDao();

  // Injection de AuthService
  final authService = AuthService();
  // Notes
  List<Note> notes = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  // Chargement de la liste des notes
  Future<void> _loadNotes() async {
    final data = await noteDao.getNotesByUser(widget.user.id!);
    setState(() {
      notes = data;
    });
  }

  // Redirection vers la page details d'une note
  Future<void> _navigateToDetailsNote(Note note) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsInterface(
          note: note,
        ),
      ),
    );
    _loadNotes();
  }

  // Mettre en favoris une note
  Future<void> _toggleFavoris(Note note) async {
    note.isFavoris = !note.isFavoris;
    await noteDao.updateNote(note);
    _loadNotes();
  }

  // Méthode pour supprimer une note avec confirmation
  Future<void> _supprimerNote(Note note) async {
    // Afficher dialogue de confirmation
    bool? confirmer = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          title: const Text('Confirmation'),
          content: Text(
            'Voulez-vous vraiment supprimer ${note.libelle} ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'Annuler',
                style: TextStyle(color: Colors.blue),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade600),
              child: const Text(
                'Supprimer',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    // Si confirmé, supprimer la note
    if (confirmer == true) {
      try {
        await noteDao.deleteNote(note.id!);

        _afficherMessage('Note supprimé avec succès');
      } catch (e) {
        _afficherMessage('Erreur lors de la suppression', isError: true);
      }
    }
  }

  // Méthode pour se déconnecter
  Future<void> _logout() async {
    await authService.logout();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LoginInterface(),
      ),
    );
    _afficherMessage('Deconnecté avec succès');
  }

  // Méthode pour afficher un message SnackBar
  Future<void> _afficherMessage(String message, {bool isError = false}) async {
    await ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.blue.shade800,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  // Affichage de la liste des notes
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // App Bar
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Liste de mes notes',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Sn', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: Colors.white),
            onPressed: _logout,
          ),
        ],
        backgroundColor: Color(0xFF0d25ff),
      ),

      // Body
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),

        child: Column(
          children: [

            const SizedBox(height: 5),

            // Mot de bienvenue à l'utilisateur
            Align(
              alignment: Alignment.center,
              child: Text(
                'Bienvenue ${widget.user.username} !',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Banner image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                "assets/images/ban-sen-notes-v2.gif",
                alignment: Alignment.center,
                scale: 0.5,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 100),
              ),
            ),

            const SizedBox(height: 15),

            //
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF0d25ff),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Mes notes',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 50),

                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FavorisInterface(
                              user: widget.user,
                              note: widget.note,
                            ),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.grey.shade100,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Favoris',
                        style: TextStyle(
                          color: Color(0xFF0d25ff),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Section de la liste des notes
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : notes.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.note_add,
                      size: 80,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        'Aucune note enregistrée, créez en une',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                  final note = notes[index];

                  // Carte pour chaque note avec swipe pour supprimer
                  return Dismissible(
                    key: Key(note.id.toString()),
                    direction: DismissDirection.horizontal,
                    onDismissed: (direction) {
                      _supprimerNote(note);
                    },
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    secondaryBackground: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: Card(
                      elevation: 3,
                      color: note.isFavoris ? Color(0xFF0d25ff) : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: note.isFavoris
                            ? BorderSide(color: Colors.white30, width: 1)
                            : BorderSide.none,
                      ),
                      margin: const EdgeInsets.symmetric(
                        vertical: 5,
                        horizontal: 5,
                      ),
                      child: InkWell(
                        onTap: () => _navigateToDetailsNote(note),
                        borderRadius: BorderRadius.circular(2),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),

                          // Libellé de la note
                          title: Text(
                            note.libelle.truncate(20),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: note.isFavoris ? Colors.white : Colors.grey.shade600,
                            ),
                          ),

                          // Boutons d'action
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Icone note favoris
                              IconButton(
                                icon: Icon(
                                  note.isFavoris ? Icons.favorite : Icons.favorite_outline,
                                  color: note.isFavoris ? Colors.white : Colors.black,
                                ),
                                tooltip: 'Favoris',
                                onPressed: () => _toggleFavoris(note),
                              ),

                              // Bouton Supprimer note
                              IconButton(
                                icon: const Icon(Icons.delete),
                                color: Colors.red,
                                tooltip: 'Supprimer',
                                onPressed: () => _supprimerNote(note),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

          ],

        ),
      ),

      // Bouton flottant
      floatingActionButton: FloatingActionButton(
        tooltip: 'Ajouter une note',
        backgroundColor: Color(0xFF0d25ff),
        foregroundColor: Colors.white,
        elevation: 5,
        shape: const CircleBorder(),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateInterface(
                user: widget.user,
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Color(0xFF0d25ff),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Creer',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        onTap: (index) {
          // Gérer la navigation selon l'index
          switch (index) {
            case 0:
              // Déjà sur la page d'accueil
              break;
            case 1:
              // Naviguer vers la page de creation
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateInterface(
                    user: widget.user
                  ),
                ),
              );
              break;
            case 2:
              // Naviguer vers le profil
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfileInterface(
                      user: widget.user
                  ),
                ),
              );
              break;
          }
        },
      ),

    );
  }
}
