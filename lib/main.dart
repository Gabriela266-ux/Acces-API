import 'package:flutter/material.dart';
// Correction 1: Ajoutez 'as http' pour pouvoir utiliser http.get(...)
import 'package:http/http.dart' as http; 
import 'dart:convert';

void main() {
  runApp(const MonApplication());
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Application Météo', // [cite: 96]
      theme: ThemeData(
        // Utilisation de primarySwatch comme demandé dans l'activité pour la couleur bleue.
       primarySwatch: Colors.blue, // [cite: 99]
        // ColorScheme.fromSeed est une approche moderne, mais pour suivre l'activité:
        // colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), 
      ),
      // Correction d'un avertissement: ajouter 'const'
     home: const PrevisionInterface(), // [cite: 100]
    );
  }
}

class PrevisionInterface extends StatefulWidget {
  const PrevisionInterface({super.key}); // Ajout de la clé (bonne pratique)

  @override
  State<PrevisionInterface> createState() => _PrevisionInterfaceState();
}

// La classe d'état (où réside la logique)
class _PrevisionInterfaceState extends State<PrevisionInterface> {
  
  // Correction 2a: Déclarez le contrôleur comme 'final'
  final TextEditingController _cityController = TextEditingController();

  // Variable pour suivre l'état de chargement
  bool _isLoading = false;

  // Correction 2b: Utilisez la convention lowerCamelCase
  Map<String, dynamic>? _donneesMeteo; 

  // Correction 2c: Utilisez la convention lowerCamelCase
  Future<void> recupererDonnees() async {
    // La clé API que vous avez obtenue d'OpenWeather
    final String apiKey = "b6cb79e3f74bfb2ff22ac35afd1920ef";
    // Le nom de la ville entré par l'utilisateur
    final String cityName = _cityController.text;

    // Mise à jour de l'état pour indiquer le début du chargement
    setState(() {
      _isLoading = true;
      _donneesMeteo = null;
    });

    try {
      // Construction de l'URL de la requête OpenWeather
      final String url = 
      'https://api.openweathermap.org/data/2.5/weather?q=$cityName&units=metric&appid=$apiKey&lang=fr';
      
      // Utilisation correcte de http.get() grâce à l'alias dans l'import
      final response = await http.get(Uri.parse(url)); 

      if(response.statusCode == 200){
       // Succès : Décoder le corps de la réponse JSON en objet Dart (Map) [cite: 122]
        _donneesMeteo = json.decode(response.body);
      }
      else{
        // Gérer les erreurs de réponse (ville non trouvée, etc.)
        _donneesMeteo = {'error' : "Ville non trouvée ou erreur API (${response.statusCode})"};
      }
    } catch (e) {
      // Gérer les erreurs de connexion/réseau
      _donneesMeteo = {'error' : 'Erreur de connexion : $e'};
    } finally {
      // Mettre à jour l'état une dernière fois (fin du chargement)
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 3. Définir la méthode build pour l'interface utilisateur
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prévisions Météo', // Ajout de 'const'
        style: TextStyle(
          color: Colors.white,
          fontSize: 24,
        ),
        ),
        backgroundColor: Theme.of(context).primaryColor, // Utilisation de la couleur du thème
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            TextField(
              // Champ de texte pour la ville
              controller: _cityController,
              decoration: const InputDecoration( // Ajout de 'const'
                labelText: 'Entrez une ville', // [cite: 104, 17]
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => recupererDonnees(),// Lancer la recherche en appuyant sur Entrée
            ),
            const SizedBox(height: 20), // Ajout de 'const'
            ElevatedButton(
              // Le bouton est désactivé si _isLoading est true [cite: 106]
              onPressed: _isLoading ? null : recupererDonnees, 
                child: const Text('Obtenir la météo') // Ajout de 'const'
               ),
            const SizedBox(height: 30), // Ajout de 'const'
           
            // Affichage conditionnel
            if(_isLoading)
                // Afficher l'icône de chargement si _isLoading est true [cite: 107, 109, 110]
              const CircularProgressIndicator() // Ajout de 'const'
            // Correction 3: Utilisation de l'opérateur ! pour garantir que _donneesMeteo est non-null
            else if ( _donneesMeteo != null && _donneesMeteo! ['error'] == null)
              // Afficher le widget de données météo
              DonneesMeteoWidget (donneesMeteo : _donneesMeteo!) 
            else if (_donneesMeteo != null && _donneesMeteo!['error'] != null)
                 // Afficher le message d'erreur
                 Text(_donneesMeteo!['error'] as String) // Ajout du cast 'as String' pour la sécurité
            else
                 // Afficher le message par défaut au démarrage
                const Text('Aucune donnée météo disponible'), // [cite: 19] Ajout de 'const'
          ],
        ),
      ),
    );
  }
}

class DonneesMeteoWidget extends StatelessWidget {
  final Map<String, dynamic> donneesMeteo;

  // Correction 4: Ajout du paramètre 'key' au constructeur
  const DonneesMeteoWidget({super.key, required this.donneesMeteo}); 

  @override
  Widget build(BuildContext context) {
    // Extraction des données clés
    final double temperature = donneesMeteo['main']['temp']; // Exemple : 23.91 [cite: 31, 41]
    // Extraction de la description [cite: 31, 41]
    final String description = donneesMeteo['weather'][0]['description']; 
    
    // Affichage de la température et de la description 
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Ville: ${donneesMeteo['name']}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), // Ajout de 'const'
        ),
        const SizedBox(height: 8), // Ajout de 'const'
        Text(
          'Température: ${temperature.toStringAsFixed(1)}°C', // Afficher avec une décimale
          style: const TextStyle(fontSize: 16), // Ajout de 'const'
        ),
        const SizedBox(height: 8), // Ajout de 'const'
        Text(
          'Description: ${description.substring(0, 1).toUpperCase() + description.substring(1)}', // Majuscule à la première lettre
          style: const TextStyle(fontSize: 16), // Ajout de 'const'
        ),
      ],
    );
  }
}