import 'package:flutter/material.dart';

void main() {
  runApp(const OnikApp());
  

const bg = Color(0xFF101827);
const panel = Color(0xFF1C293B);
const accent = Color(0xFFB8A1FF);

class OnikApp extends StatelessWidget {
  const OnikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ONIK go learn',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selected = 0;
  int xp = 120;
  String language = 'German';

  final languages = [
    ['🇩🇪', 'German', 'A1 – C1'],
    ['🇯🇵', 'Japanese', 'Beginner – Advanced'],
    ['🇬🇧', 'English', 'All levels'],
    ['🇪🇸', 'Spanish', 'All levels'],
    ['🇫🇷', 'French', 'All levels'],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        title: const Text(
          'ONIK go learn',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Icon(Icons.account_circle_outlined, size: 29),
          )
        ],
      ),
      body: IndexedStack(
        index: selected,
        children: [
          dashboard(),
          languagesPage(),
          lessonsPage(),
          profilePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: accent.withOpacity(0.2),
        selectedIndex: selected,
        onDestinationSelected: (i) {
          setState(() => selected = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.language),
            label: 'Languages',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Lessons',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget dashboard() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'YOUR JOURNEY STARTS HERE',
          style: TextStyle(
            color: accent,
            letterSpacing: 2,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Learn a new language.',
          style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 7),
        const Text(
          'Small lessons. Big progress.',
          style: TextStyle(color: Colors.white60),
        ),
        const SizedBox(height: 25),
        Row(
          children: [
            Expanded(child: statCard('🔥', '7 days', 'Streak')),
            const SizedBox(width: 12),
            Expanded(child: statCard('⭐', '$xp XP', 'Total points')),
          ],
        ),
        const SizedBox(height: 30),
        sectionTitle('Continue learning'),
        const SizedBox(height: 13),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF57448D), Color(0xFF292D52)],
            ),
            borderRadius: BorderRadius.circular(23),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('🇩🇪  YOUR CURRENT COURSE'),
              const SizedBox(height: 12),
              const Text(
                'German A1',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const Text('Beginner level'),
              const SizedBox(height: 15),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: const LinearProgressIndicator(
                  value: 0.25,
                  minHeight: 8,
                  backgroundColor: Colors.white24,
                  color: accent,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => setState(() => selected = 2),
                child: const Text('Continue lesson →'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        sectionTitle('Explore languages'),
        const SizedBox(height: 12),
        ...languages.map((l) => languageTile(l)),
      ],
    );
  }

  Widget languagesPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Choose your language',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        const Text('Start learning at your own pace.',
            style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 20),
        ...languages.map((l) => languageTile(l)),
      ],
    );
  }

  Widget languageTile(List<String> l) {
    final active = language == l[1];
    return Card(
      color: panel,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Text(l[0], style: const TextStyle(fontSize: 32)),
        title: Text(l[1],
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(l[2]),
        trailing: Icon(
          active ? Icons.check_circle : Icons.arrow_forward_ios,
          color: active ? accent : Colors.white54,
        ),
        onTap: () {
          setState(() => language = l[1]);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l[1]} selected!')),
          );
        },
      ),
    );
  }

  Widget lessonsPage() {
    final words = {
      'German': ['Hallo', 'Danke', 'Guten Morgen', 'Wie geht es dir?'],
      'Japanese': ['こんにちは', 'ありがとう', 'おはよう', '元気ですか'],
      'English': ['Hello', 'Thank you', 'Good morning', 'How are you?'],
      'Spanish': ['Hola', 'Gracias', 'Buenos días', '¿Cómo estás?'],
      'French': ['Bonjour', 'Merci', 'Bon matin', 'Comment ça va?'],
    };

    final translations = {
      'German': ['Hello', 'Thank you', 'Good morning', 'How are you?'],
      'Japanese': ['Hello', 'Thank you', 'Good morning', 'How are you?'],
      'English': ['Hello', 'Thank you', 'Good morning', 'How are you?'],
      'Spanish': ['Hello', 'Thank you', 'Good morning', 'How are you?'],
      'French': ['Hello', 'Thank you', 'Good morning', 'How are you?'],
    };

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Your lessons',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('$language • Beginner course',
            style: const TextStyle(color: Colors.white60)),
        const SizedBox(height: 20),
        ...List.generate(4, (i) => Card(
          color: panel,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: accent.withOpacity(0.2),
              child: Text('${i + 1}',
                  style: const TextStyle(color: Colors.white)),
            ),
            title: Text(words[language]![i]),
            subtitle: Text(translations[language]![i]),
            trailing: const Icon(Icons.play_circle_outline, color: accent),
            onTap: () => showDialog(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: panel,
                title: Text(words[language]![i]),
                content: Text('Meaning: ${translations[language]![i]}'),
                actions: [
                  TextButton(
                    onPressed: () {
                      setState(() => xp += 10);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(content: Text('+10 XP earned!')),
                      );
                    },
                    child: const Text('Complete +10 XP'),
                  )
                ],
              ),
            ),
          ),
        )),
      ],
    );
  }

  Widget profilePage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 42,
            backgroundColor: panel,
            child: Icon(Icons.person, size: 45, color: accent),
          ),
          const SizedBox(height: 15),
          const Text('ONIK LEARNER',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('$xp XP earned'),
          const SizedBox(height: 20),
          const Text('Keep learning every day!'),
        ],
      ),
    );
  }

  Widget statCard(String emoji, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 27)),
          const SizedBox(height: 7),
          Text(value, style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 19)),
          Text(label, style: const TextStyle(color: Colors.white60)),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold));
  }
}
