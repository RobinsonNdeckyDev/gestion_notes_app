import 'package:flutter/material.dart';
import 'package:gestion_notes_app/database/daos/note_dao.dart';
import 'package:gestion_notes_app/models/note.dart';
import 'package:gestion_notes_app/services/auth.service.dart';
import 'package:gestion_notes_app/views/auth/login.interface.dart';
import 'package:gestion_notes_app/views/create.interface.dart';
import 'package:gestion_notes_app/views/profile.interface.dart';
import 'package:gestion_notes_app/views/update.interface.dart';

class DetailsInterface extends StatefulWidget {
  final Note note;
  const DetailsInterface({super.key, required this.note});

  @override
  State<DetailsInterface> createState() => _DetailsInterfaceState();
}

class _DetailsInterfaceState extends State<DetailsInterface> {

  // DAO
  final noteDao = NoteDao();

  // Injection de AuthService
  final authService = AuthService();

  // Redirection pour modifier une note
  Future<void> _navigateToUpdateNote(Note note) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UpdateInterface(
          note: note,
        ),
      ),
    );
  }

  // Afficher un message de confirmation
  Future<void> _afficherMessage(String message, {bool isError = false}) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  // Suppression d'une note
  Future<void> _deleteNote(int id) async {
    await noteDao.deleteNote(id);
    // Retour à la liste des notes
    Navigator.pop(context);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // App Bar
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Details de la note',
          style: TextStyle(
            color: Colors.white, 
            fontSize: 25, 
            fontWeight: FontWeight.bold
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: Colors.white),
            onPressed: authService.logout,
          ),
        ],
        backgroundColor: Color(0xFF0d25ff),
      ),

      // Body
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 30),
            
            // Date de création
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Date: ${widget.note.createdAt.day}/${widget.note.createdAt.month}/${widget.note.createdAt.year}',
                style: const TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                ),
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Libellé
            Text(
              'Libellé:',
              style: const TextStyle(
                color: Color(0xFF0d25ff),
                fontWeight: FontWeight.w500,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              widget.note.libelle,
              style: const TextStyle(fontSize: 16),
            ),
            
            const SizedBox(height: 40),

            // Description
            Text(
              'Description:',
              style: const TextStyle(
                color: Color(0xFF0d25ff),
                fontWeight: FontWeight.w500,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              widget.note.description,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 100),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: () => _navigateToUpdateNote(widget.note),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF0d25ff),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Modifier',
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
                    child: ElevatedButton(
                      onPressed: () => _deleteNote(widget.note.id!),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Supprimer',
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
            )

          ]
        ),
      ),

    );
  }
}