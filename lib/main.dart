import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ToolboxApp());
}

class ToolboxApp extends StatelessWidget {
  const ToolboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentIndex = 0;

  final screens = const [
    HomeScreen(),
    GenderScreen(),
    AgeScreen(),
    UniversityScreen(),
    PokemonScreen(),
    WordpressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Colors.deepPurple,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Inicio"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Género"),
          BottomNavigationBarItem(icon: Icon(Icons.cake), label: "Edad"),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: "Uni"),
          BottomNavigationBarItem(icon: Icon(Icons.catching_pokemon), label: "Pokémon"),
          BottomNavigationBarItem(icon: Icon(Icons.article), label: "WP"),
        ],
      ),
    );
  }
}

/* HOME */

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Caja de Herramientas")),
      body: Center(
        child: Image.asset(
          'assets/images/toolboxapp.jpg',
          width: 200,
        ),
      ),
    );
  }
}

/* GENDER */

class GenderScreen extends StatefulWidget {
  const GenderScreen({super.key});

  @override
  State<GenderScreen> createState() => _GenderScreenState();
}

class _GenderScreenState extends State<GenderScreen> {
  final controller = TextEditingController();
  String? gender;

  Future<void> predictGender(String name) async {
    final response =
        await http.get(Uri.parse("https://api.genderize.io/?name=$name"));

    final data = json.decode(response.body);

    setState(() {
      gender = data["gender"];
    });
  }

  @override
  Widget build(BuildContext context) {
    Color bgColor = Colors.white;

    if (gender == "male") bgColor = Colors.blue.shade200;
    if (gender == "female") bgColor = Colors.pink.shade200;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(title: const Text("Predicción Género")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: "Nombre"),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  predictGender(controller.text.trim());
                }
              },
              child: const Text("Predecir"),
            ),
            if (gender != null)
              Text("Resultado: $gender", style: const TextStyle(fontSize: 22))
          ],
        ),
      ),
    );
  }
}

/* AGE */

class AgeScreen extends StatefulWidget {
  const AgeScreen({super.key});

  @override
  State<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends State<AgeScreen> {
  final controller = TextEditingController();
  int? age;

  Future<void> predictAge(String name) async {
    final response =
        await http.get(Uri.parse("https://api.agify.io/?name=$name"));

    final data = json.decode(response.body);

    setState(() {
      age = data["age"];
    });
  }

  String category(int age) {
    if (age < 18) return "Joven";
    if (age < 60) return "Adulto";
    return "Anciano";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Predicción Edad")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: "Nombre"),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  predictAge(controller.text.trim());
                }
              },
              child: const Text("Predecir"),
            ),
            if (age != null)
              Column(
                children: [
                  Text("Edad: $age", style: const TextStyle(fontSize: 22)),
                  Text(category(age!), style: const TextStyle(fontSize: 20)),
                ],
              )
          ],
        ),
      ),
    );
  }
}

/* UNIVERSIDADES */

class UniversityScreen extends StatefulWidget {
  const UniversityScreen({super.key});

  @override
  State<UniversityScreen> createState() => _UniversityScreenState();
}

class _UniversityScreenState extends State<UniversityScreen> {
  final controller = TextEditingController();
  List universities = [];

  Future<void> getUniversities(String country) async {
    final response = await http.get(
      Uri.parse("http://universities.hipolabs.com/search?country=$country"),
    );

    final data = json.decode(response.body);

    setState(() {
      universities = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Universidades")),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration:
                  const InputDecoration(labelText: "Country in English"),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  getUniversities(controller.text);
                }
              },
              child: const Text("Buscar"),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: universities.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(universities[index]["name"]),
                    subtitle:
                        Text(universities[index]["domains"].join(", ")),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}

/* POKEMON */

class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  final controller = TextEditingController();

  String? image;
  int? experience;
  List abilities = [];

  Future<void> getPokemon(String name) async {
    final response =
        await http.get(Uri.parse("https://pokeapi.co/api/v2/pokemon/$name"));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        image = data["sprites"]["front_default"];
        experience = data["base_experience"];
        abilities = data["abilities"];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pokémon")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration:
                  const InputDecoration(labelText: "Nombre del Pokémon"),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  getPokemon(controller.text.trim().toLowerCase());
                }
              },
              child: const Text("Buscar"),
            ),
            if (image != null) Image.network(image!, height: 120),
            if (experience != null)
              Text("Experiencia base: $experience"),
            if (abilities.isNotEmpty)
              Column(
                children: abilities
                    .map((a) => Text(a["ability"]["name"]))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}

/* WORDPRESS */

class WordpressScreen extends StatefulWidget {
  const WordpressScreen({super.key});

  @override
  State<WordpressScreen> createState() => _WordpressScreenState();
}

class _WordpressScreenState extends State<WordpressScreen> {

  List posts = [];

  Future<void> getPosts() async {

    final response = await http.get(
      Uri.parse("https://kinsta.com/wp-json/wp/v2/posts?per_page=3"),
    );

    final data = json.decode(response.body);

    setState(() {
      posts = data;
    });

  }

  @override
  void initState() {
    super.initState();
    getPosts();
  }

  String cleanHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Noticias WordPress")),
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [

          Image.network(
            "https://kinsta.com/wp-content/uploads/2020/01/kinsta-logo.png",
            height: 80,
          ),

          const SizedBox(height: 20),

          ...posts.map((post) {

            String title = post["title"]["rendered"];
            String excerpt = post["excerpt"]["rendered"];
            String link = post["link"];

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      cleanHtml(title),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(cleanHtml(excerpt)),

                    const SizedBox(height: 10),

                    Text(
                      link,
                      style: const TextStyle(color: Colors.blue),
                    ),

                  ],
                ),
              ),
            );

          }).toList()

        ],
      ),
    );
  }
}