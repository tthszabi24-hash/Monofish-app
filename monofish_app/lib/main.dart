import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }
  runApp(const MonofishApp());
}

bool get backendReady => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

class MonofishApp extends StatelessWidget {
  const MonofishApp({super.key});

  @override
  Widget build(BuildContext context) {
    const forest = Color(0xFF173B2A);
    return MaterialApp(
      title: 'MONOFISH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1410),
        colorScheme: ColorScheme.fromSeed(
          seedColor: forest,
          brightness: Brightness.dark,
          primary: const Color(0xFF6D9A73),
          secondary: const Color(0xFFD8BD78),
          surface: const Color(0xFF17231B),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF101A14),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF17231B),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  final pages = const [
    HomePage(),
    WeatherPage(),
    CatchPage(),
    LakesPage(),
    ChecklistPage(),
    CommunityPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          Icon(Icons.phishing, color: Color(0xFFD8BD78)),
          SizedBox(width: 9),
          Text('MONOFISH', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w900)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Profil',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage())),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Kezdőlap'),
          NavigationDestination(icon: Icon(Icons.cloud_outlined), label: 'Időjárás'),
          NavigationDestination(icon: Icon(Icons.set_meal_outlined), label: 'Fogások'),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Tavak'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Lista'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Közösség'),
        ],
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const PageTitle(this.title, this.subtitle, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(subtitle, style: TextStyle(color: Colors.grey.shade400)),
    ]),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const PageTitle('Üdv a vízparton!', 'Minden, amire egy jó pecához szükséged lehet.'),
    Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(colors: [Color(0xFF244C35), Color(0xFF14251B)]),
      ),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('MONOFISH WEATHER', style: TextStyle(letterSpacing: 1.4, fontWeight: FontWeight.bold)),
          Icon(Icons.wb_cloudy_outlined, color: Color(0xFFD8BD78), size: 32),
        ]),
        SizedBox(height: 14),
        Text('Horgász időjárás', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        SizedBox(height: 6),
        Text('Kapcsold be a helyadatokat vagy válassz horgászhelyet az előrejelzéshez.'),
      ]),
    ),
    const SizedBox(height: 14),
    const FeatureTile(Icons.camera_alt_outlined, 'Fogási napló', 'Fotózd le és mentsd el a halaidat.'),
    const FeatureTile(Icons.checklist, 'Bepakolólista', 'Indulás előtt ellenőrizd a felszerelésed.'),
    const FeatureTile(Icons.map_outlined, 'Magyar horgásztavak', 'Tóadatok, szabályzatok és medertérképek.'),
    const FeatureTile(Icons.groups_outlined, 'Monofish közösség', 'Oszd meg a fogásaidat más horgászokkal.'),
    if (!backendReady)
      const Card(child: Padding(
        padding: EdgeInsets.all(14),
        child: Text('Fejlesztői mód: a Supabase még nincs beállítva. A kapcsolódási lépéseket a README tartalmazza.'),
      )),
  ]);
}

class FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const FeatureTile(this.icon, this.title, this.subtitle, {super.key});
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: CircleAvatar(backgroundColor: const Color(0xFF294A35), child: Icon(icon, color: const Color(0xFFD8BD78))),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: const [
    PageTitle('Horgász időjárás', 'Helyszínhez kötött előrejelzés és vízparti körülmények.'),
    Card(child: ListTile(leading: Icon(Icons.location_on_outlined), title: Text('Horgászhely kiválasztása'), subtitle: Text('A pontos előrejelzéshez válassz települést vagy tavat.'))),
    Card(child: ListTile(leading: Icon(Icons.air), title: Text('Szél és széllökések'), subtitle: Text('Időjárási API bekötése szükséges.'))),
    Card(child: ListTile(leading: Icon(Icons.speed), title: Text('Légnyomás'), subtitle: Text('Óránkénti grafikon a következő fejlesztési körben.'))),
    Card(child: ListTile(leading: Icon(Icons.water), title: Text('Vízhőmérséklet'), subtitle: Text('Csak ott jelenik meg, ahol van megbízható adatforrás.'))),
  ]);
}

class CatchPage extends StatefulWidget {
  const CatchPage({super.key});
  @override
  State<CatchPage> createState() => _CatchPageState();
}

class _CatchPageState extends State<CatchPage> {
  final species = TextEditingController(text: 'Ponty');
  final weight = TextEditingController();
  final lake = TextEditingController();
  bool isPublic = true;

  @override
  void dispose() { species.dispose(); weight.dispose(); lake.dispose(); super.dispose(); }

  Future<void> saveCatch() async {
    if (weight.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add meg a hal súlyát.')));
      return;
    }
    final parsedWeight = double.tryParse(weight.text.trim().replaceAll(',', '.'));
    if (parsedWeight == null || parsedWeight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Érvényes, nullánál nagyobb súlyt adj meg kilogrammban.')));
      return;
    }
    if (species.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add meg a halfajt.')));
      return;
    }
    if (!backendReady || Supabase.instance.client.auth.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('A mentéshez előbb be kell állítani a Supabase-t és be kell jelentkezni.')));
      return;
    }
    try {
      await Supabase.instance.client.from('catches').insert({
        'species': species.text.trim(),
        'weight_kg': parsedWeight,
        'lake_name': lake.text.trim().isEmpty ? null : lake.text.trim(),
        'is_public': isPublic,
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fogás elmentve.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Nem sikerült menteni: $error')));
    }
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const PageTitle('Fogási napló', 'Rögzítsd a fogásaidat és építsd a saját horgásztörténetedet.'),
    TextField(controller: species, decoration: const InputDecoration(labelText: 'Halfaj')),
    const SizedBox(height: 10),
    TextField(controller: weight, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Súly (kg)')),
    const SizedBox(height: 10),
    TextField(controller: lake, decoration: const InputDecoration(labelText: 'Horgásztó (opcionális)')),
    SwitchListTile(value: isPublic, onChanged: (v) => setState(() => isPublic = v), title: const Text('Megosztás a közösséggel')),
    OutlinedButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('A képfeltöltés a következő fejlesztési lépésben készül el.'))), icon: const Icon(Icons.add_a_photo), label: const Text('Fénykép hozzáadása')),
    const SizedBox(height: 10),
    FilledButton.icon(onPressed: saveCatch, icon: const Icon(Icons.save_outlined), label: const Text('Fogás mentése')),
  ]);
}

class LakesPage extends StatelessWidget {
  const LakesPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: const [
    PageTitle('Magyar horgásztavak', 'Fedezd fel a vizeket megyék és szolgáltatások szerint.'),
    Card(child: ListTile(leading: Icon(Icons.search), title: Text('Tó keresése'), subtitle: Text('A tóadatbázis feltöltése szükséges.'))),
    Card(child: ListTile(leading: Icon(Icons.terrain), title: Text('3D medertérképek'), subtitle: Text('Csak ellenőrzött, felhasználható térképadatokkal jelenítjük meg.'))),
    Card(child: ListTile(leading: Icon(Icons.rule), title: Text('Szabályzat és jegyárak'), subtitle: Text('A tó üzemeltetője által megadott, dátumozott adatok.'))),
  ]);
}

class ChecklistPage extends StatefulWidget {
  const ChecklistPage({super.key});
  @override
  State<ChecklistPage> createState() => _ChecklistPageState();
}
class _ChecklistPageState extends State<ChecklistPage> {
  final items = <String, bool>{
    'Botok és orsók': false, 'Rod pod és jelzők': false, 'Bojlik és etetőanyag': false,
    'Előkék és horgok': false, 'Merítő és bölcső': false, 'Sátor és hálózsák': false,
  };
  @override
  Widget build(BuildContext context) {
    final done = items.values.where((v) => v).length;
    return ListView(padding: const EdgeInsets.all(16), children: [
      const PageTitle('Bepakolólista', 'Pipáld ki, amit már bepakoltál.'),
      Text('$done / ${items.length} kész', style: const TextStyle(color: Color(0xFFD8BD78), fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      LinearProgressIndicator(value: done / items.length, color: const Color(0xFFD8BD78), backgroundColor: const Color(0xFF26372B)),
      const SizedBox(height: 10),
      ...items.keys.map((name) => Card(child: CheckboxListTile(
        value: items[name], onChanged: (v) => setState(() => items[name] = v ?? false), title: Text(name),
      ))),
      OutlinedButton.icon(onPressed: () => setState(() { for (final k in items.keys) { items[k] = false; } }), icon: const Icon(Icons.refresh), label: const Text('Lista visszaállítása')),
    ]);
  }
}

class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: const [
    PageTitle('Monofish közösség', 'Fogások, élmények és inspirációk.'),
    Card(child: ListTile(leading: Icon(Icons.public), title: Text('Közösségi hírfolyam'), subtitle: Text('A nyilvános fogások itt jelennek majd meg.'))),
    Card(child: ListTile(leading: Icon(Icons.favorite_border), title: Text('Kedvelések és hozzászólások'), subtitle: Text('A közösségi interakciók adatbázis-táblái előkészítve.'))),
  ]);
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profil')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const PageTitle('Saját Monofish profil', 'Belépés Google-lel, Apple-lel vagy e-mail címmel.'),
      const Card(child: ListTile(leading: Icon(Icons.verified_user_outlined), title: Text('Hitelesített fiók'), subtitle: Text('Supabase Auth integráció szükséges.'))),
      FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthPage())), icon: const Icon(Icons.login), label: const Text('Bejelentkezés / regisztráció')),
    ]),
  );
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}
class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool registering = false;

  Future<void> emailAuth() async {
    if (!backendReady) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Előbb állítsd be a Supabase projektet a README alapján.')));
      return;
    }
    if (email.text.trim().isEmpty || password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Adj meg egy e-mail címet és legalább 6 karakteres jelszót.')));
      return;
    }
    try {
      final auth = Supabase.instance.client.auth;
      if (registering) {
        await auth.signUp(email: email.text.trim(), password: password.text);
      } else {
        await auth.signInWithPassword(email: email.text.trim(), password: password.text);
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sikertelen művelet: $error')));
    }
  }

  Future<void> oauth(OAuthProvider provider) async {
    if (!backendReady) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Az OAuth szolgáltatókat a Supabase irányítópultján is be kell állítani.')));
      return;
    }
    try {
      await Supabase.instance.client.auth.signInWithOAuth(provider);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Nem sikerült elindítani a bejelentkezést: $error')));
    }
  }

  @override
  void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Monofish fiók')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const PageTitle('Csatlakozz a Monofishhez', 'A fogásaid és listáid a fiókodhoz kapcsolódnak.'),
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'E-mail cím')),
      const SizedBox(height: 10),
      TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Jelszó')),
      const SizedBox(height: 12),
      FilledButton(onPressed: emailAuth, child: Text(registering ? 'Regisztráció' : 'Bejelentkezés')),
      TextButton(onPressed: () => setState(() => registering = !registering), child: Text(registering ? 'Már van fiókom – belépek' : 'Új fiókot hozok létre')),
      const Divider(height: 30),
      OutlinedButton.icon(onPressed: () => oauth(OAuthProvider.google), icon: const Icon(Icons.g_mobiledata), label: const Text('Folytatás Google-lel')),
      OutlinedButton.icon(onPressed: () => oauth(OAuthProvider.apple), icon: const Icon(Icons.apple), label: const Text('Folytatás Apple-lel')),
      const SizedBox(height: 10),
      Text('Az Apple és Google bejelentkezéshez külön szolgáltatói konfiguráció, valamint iOS/Android redirect beállítás szükséges.', style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
    ]),
  );
}
