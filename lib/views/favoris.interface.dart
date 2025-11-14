import 'package:flutter/material.dart';
import 'package:gestion_notes_app/services/auth.service.dart';
import 'package:gestion_notes_app/views/auth/login.interface.dart';
import 'package:gestion_notes_app/views/create.interface.dart';
import 'package:gestion_notes_app/views/details.interface.dart';
import 'package:gestion_notes_app/views/notes.interface.dart';
import '../models/user.dart';
import '../models/note.dart';
import '../database/daos/note_dao.dart';

class FavorisInterface extends StatefulWidget {
  final User user;
  final Note note;
  const FavorisInterface({super.key, required this.user, required this.note});

  @override
  State<FavorisInterface> createState() => _FavorisInterfaceState();
}

class _FavorisInterfaceState extends State<FavorisInterface> {

  // État de chargement
  bool _isLoading = false;

  // DAO
  final noteDao = NoteDao();

  // Injection de AuthService
  final authService = AuthService();

  // Notes
  List<Note> notesFavoris = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  // Chargement de la liste des notes
  Future<void> _loadNotes() async {
    final data = await noteDao.getNotesByUser(widget.user.id!);
    setState(() {
      notesFavoris = data.where((note) => note.isFavoris).toList();
    });
  }

  // Redirection vers la page details d'une note favoris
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

  // Suppression d'une note favoris
  Future<void> _deleteNote(int id) async {
    await noteDao.deleteNote(id);
    _loadNotes();
  }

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
            icon: const Icon(Icons.logout_outlined, color: Colors.white, size: 30),
            tooltip: 'Logout',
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
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NotesInterface(
                              user: widget.user,
                              note: widget.note,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade100,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Mes notes',
                        style: TextStyle(
                          color: Color(0xFF0d25ff),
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
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        backgroundColor: Color(0xFF0d25ff),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Favoris',
                        style: TextStyle(
                          color: Colors.white,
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
                  : notesFavoris.isEmpty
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
                        'Aucune note en favoris pour le moment',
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
                itemCount: notesFavoris.length,
                itemBuilder: (context, index) {
                  final note = notesFavoris[index];

                  // Carte pour chaque note avec swipe pour supprimer
                  return Dismissible(
                    key: Key(note.id.toString()),
                    direction: DismissDirection.horizontal,
                    onDismissed: (direction) {
                      _deleteNote(note.id!);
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
                      color: note.isFavoris ? Colors.grey.shade50 : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2),
                        side: note.isFavoris
                            ? BorderSide(color: Colors.grey.shade200, width: 1)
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
                            vertical: 5,
                          ),

                          // Libellé de la note
                          title: Text(
                            note.libelle.truncate(20),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: note.isFavoris ? Colors.black87 : Colors.grey.shade600,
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
                                  color: note.isFavoris ? Colors.blue.shade600 : Colors.black,
                                ),
                                tooltip: 'Favoris',
                                onPressed: () => _toggleFavoris(note),
                              ),

                              // Bouton Supprimer note
                              IconButton(
                                icon: const Icon(Icons.delete),
                                color: Colors.red,
                                tooltip: 'Supprimer',
                                onPressed: () => _deleteNote(note.id!),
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
            label: 'Profil',
          ),
        ],
        onTap: (index) {
          // Gérer la navigation selon l'index
          switch (index) {
            case 0:
            // Déjà sur la page d'accueil
              break;
            case 1:
            // Naviguer vers les favoris
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateInterface(
                      user: widget.user
                  ),
                ),
              );
              break;
            case 3:
            // Naviguer vers le profil
            // TODO: Implémenter la page de profil
              break;
          }
        },
      ),

    );
  }
}
