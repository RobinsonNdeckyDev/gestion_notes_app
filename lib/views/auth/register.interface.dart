import 'package:flutter/material.dart';
import 'package:gestion_notes_app/models/user.dart';
import 'package:gestion_notes_app/services/auth.service.dart';
import 'package:gestion_notes_app/views/auth/login.interface.dart';

class RegisterInterface extends StatefulWidget {
  const RegisterInterface({super.key});

  @override
  State<RegisterInterface> createState() => _RegisterInterfaceState();
}

class _RegisterInterfaceState extends State<RegisterInterface> {

  // Formulaire de creation de compte
  final _formKey = GlobalKey<FormState>();
  // Injection de AuthService
  final authService = AuthService();
  // Variables pour stocker les données de creation de compte
  String prenom = '', nom = '', email = '', username = '', telephone = '', password = '';

  // Afficher un message de confirmation
  Future <void> _afficherMessage(String message, {bool isError = false}) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(title: const Text("Inscription")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              const Text(
                "Créer un compte",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0d25ff),
                ),
              ),

              const SizedBox(height: 30),
              
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: "Username",
                        labelStyle: const TextStyle(color: Colors.grey),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                      ),
                      onChanged: (v) => username = v,
                      validator: (v) => v!.isEmpty ? "Username requis" : null,
                    ),

                    const SizedBox(height: 10),

                    TextFormField(
                      decoration: InputDecoration(
                        labelText: "Prénom",
                        labelStyle: const TextStyle(color: Colors.grey),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                      ),
                      onChanged: (v) => prenom = v,
                      validator: (v) => v!.isEmpty ? "Prénom requis" : null,
                    ),

                    const SizedBox(height: 10),

                    TextFormField(
                      decoration: InputDecoration(
                        labelText: "Nom",
                        labelStyle: const TextStyle(color: Colors.grey),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                      ),
                      onChanged: (v) => nom = v,
                      validator: (v) => v!.isEmpty ? "Nom requis" : null,
                    ),
                    
                    const SizedBox(height: 10),

                    TextFormField(
                      decoration: InputDecoration(
                        labelText: "Email",
                        labelStyle: const TextStyle(color: Colors.grey),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                      ),
                      onChanged: (v) => email = v,
                      validator: (v) => v!.isEmpty ? "Email requis" : null,
                    ),
                    
                    const SizedBox(height: 10),

                    TextFormField(
                      decoration: InputDecoration(
                        labelText: "Téléphone",
                        labelStyle: const TextStyle(color: Colors.grey),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                      ),
                      onChanged: (v) => telephone = v,
                      validator: (v) => v!.isEmpty ? "Téléphone requis" : null,
                    ),
                    
                    const SizedBox(height: 10),

                    TextFormField(
                      decoration: InputDecoration(
                        labelText: "Mot de passe",
                        labelStyle: const TextStyle(color: Colors.grey),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: const BorderSide(color: Color(0xFF0d25ff)),
                        ),
                      ),
                      obscureText: true,
                      onChanged: (v) => password = v,
                      validator: (v) => v!.isEmpty ? "Mot de passe requis" : null,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF0d25ff),
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final success = await authService.register(
                      User(
                        prenom: prenom,
                        nom: nom,
                        email: email,
                        username: username,
                        telephone: telephone,
                        password: password,
                      ),
                      nom
                    );
                    if (success) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              LoginInterface(),
                        ),
                      );
                      _afficherMessage('Inscription réussie avec succès');
                    } else {
                      _afficherMessage('Email ou nom d\'utilisateur déjà utilisé', isError: true);
                    }
                  }
                },
                child: const Text(
                  "S'inscrire",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            
              const SizedBox(height: 40),
            
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Vous avez deja un compte ?"),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => const LoginInterface())
                    ),
                    child: const Text(
                      "Se connecter",
                      style: TextStyle(
                        color: Color(0xFF0d25ff),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      )
                    ),
                  ),
                ],
              ),
            
            ],
          ),
        ),
      ),
    );
  }
}