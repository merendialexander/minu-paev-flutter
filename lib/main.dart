import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MinuPaevApp());
}

const purple = Color(0xFF603BC8);
const ink = Color(0xFF29243F);
const page = Color(0xFFFAF9FD);
const lilac = Color(0xFFEDE5FF);
const border = Color(0xFFE8E1F2);

class MinuPaevApp extends StatelessWidget {
  const MinuPaevApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Minu päev', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: page,
      colorScheme: ColorScheme.fromSeed(seedColor: purple, primary: purple),
      fontFamily: 'Roboto'),
    home: const HomePage(),
  );
}

class Task {
  Task({required this.id, required this.title, this.done = false});
  final String id;
  final String title;
  bool done;
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};
  factory Task.fromJson(Map<String, dynamic> j) =>
    Task(id: j['id'], title: j['title'], done: j['done'] ?? false);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const storageKey = 'minu_paev_tasks';
  final tasks = <Task>[];
  int tab = 0;
  bool loading = true;

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null) {
      tasks.addAll([
        Task(id: '1', title: 'Matemaatika kodutöö'),
        Task(id: '2', title: 'Eesti keele õppimine', done: true),
        Task(id: '3', title: 'Tuba koristada'),
        Task(id: '4', title: 'Poes käimine', done: true),
      ]);
      await save();
    } else {
      try { tasks.addAll((jsonDecode(raw) as List).map((e) => Task.fromJson(e))); } catch (_) {}
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(storageKey, jsonEncode(tasks.map((t) => t.toJson()).toList()));
  }
  Future<void> toggle(Task task, bool? value) async {
    setState(() => task.done = value ?? !task.done); await save();
  }
  Future<void> remove(Task task) async {
    setState(() => tasks.removeWhere((t) => t.id == task.id)); await save();
  }
  Future<void> addTask(String title) async {
    if (title.trim().isEmpty) return;
    setState(() => tasks.add(Task(id: DateTime.now().microsecondsSinceEpoch.toString(), title: title.trim())));
    await save();
  }

  String get dateText {
    const months = ['jaanuar', 'veebruar', 'märts', 'aprill', 'mai', 'juuni',
      'juuli', 'august', 'september', 'oktoober', 'november', 'detsember'];
    final d = DateTime.now();
    return '${d.day}. ${months[d.month - 1]} ${d.year}';
  }

  void showAddDialog() {
    final controller = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      title: const Text('Lisa ülesanne', style: TextStyle(color: ink, fontWeight: FontWeight.bold)),
      content: TextField(controller: controller, autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: 'Kirjuta ülesande nimi',
          filled: true, fillColor: page,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
        onSubmitted: (_) { addTask(controller.text); Navigator.pop(ctx); }),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Loobu')),
        FilledButton(onPressed: () { addTask(controller.text); Navigator.pop(ctx); }, child: const Text('Lisa')),
      ],
    )).then((_) => controller.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final done = tasks.where((t) => t.done).length;
    final total = tasks.length;
    return Scaffold(
      body: SafeArea(child: loading ? const Center(child: CircularProgressIndicator()) :
        IndexedStack(index: tab, children: [homeView(done, total), tasksView(), profileView(done, total)])),
      bottomNavigationBar: NavigationBar(height: 80, backgroundColor: Colors.white,
        indicatorColor: lilac, selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Avaleht'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment_rounded), label: 'Ülesanded'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profiil'),
        ]),
    );
  }

  Widget topBar() => Padding(padding: const EdgeInsets.fromLTRB(26, 18, 26, 28),
    child: Row(children: [
      Container(width: 37, height: 37,
        decoration: BoxDecoration(color: lilac, borderRadius: BorderRadius.circular(13)),
        child: const Icon(Icons.event_available_outlined, color: purple, size: 21)),
      const SizedBox(width: 10),
      const Text('Minu päev', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ink)),
    ]));

  Widget homeView(int done, int total) => ListView(padding: EdgeInsets.zero, children: [
    topBar(),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Container(padding: const EdgeInsets.fromLTRB(19, 25, 18, 24),
        decoration: BoxDecoration(color: lilac, borderRadius: BorderRadius.circular(24)),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF594581)),
              const SizedBox(width: 8),
              Text(dateText, style: const TextStyle(fontSize: 12, color: Color(0xFF594581), fontWeight: FontWeight.w500)),
            ]),
            const SizedBox(height: 12),
            Row(children: const [
              Text('Tere!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: ink, letterSpacing: -1)),
              SizedBox(width: 9), Text('😊', style: TextStyle(fontSize: 25)),
            ]),
            const SizedBox(height: 8),
            const Text('Väikesed sammud loevad.', style: TextStyle(fontSize: 13, color: Color(0xFF594581))),
          ])),
          const SizedBox(width: 8),
          SizedBox(width: 84, height: 84, child: Stack(alignment: Alignment.center, children: [
            SizedBox.expand(child: CircularProgressIndicator(value: total == 0 ? 0 : done / total,
              strokeWidth: 5.5, backgroundColor: const Color(0xFFD8CDED),
              valueColor: const AlwaysStoppedAnimation(purple), strokeCap: StrokeCap.round)),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text('$done / $total', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ink)),
              const Text('tehtud', style: TextStyle(fontSize: 10, color: Color(0xFF594581))),
            ]),
          ])),
        ]))),
    const Padding(padding: EdgeInsets.fromLTRB(26, 27, 26, 12),
      child: Text('Minu tänased tegemised', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ink, letterSpacing: -.5))),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 26), child: taskCard(tasks)),
    Padding(padding: const EdgeInsets.fromLTRB(26, 32, 26, 20),
      child: SizedBox(height: 49, child: FilledButton.icon(onPressed: showAddDialog,
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Lisa ülesanne', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        style: FilledButton.styleFrom(backgroundColor: purple, foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))))),
  ]);

  Widget taskCard(List<Task> items) => Container(
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: border), borderRadius: BorderRadius.circular(18)),
    child: items.isEmpty
      ? const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Ülesandeid pole veel. Lisa esimene!')))
      : Column(children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: border),
          Dismissible(key: ValueKey(items[i].id), direction: DismissDirection.endToStart,
            onDismissed: (_) => remove(items[i]),
            background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(color: const Color(0xFFFFE8E8), borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.delete_outline, color: Colors.red)),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
              child: Row(children: [
                SizedBox(width: 29, height: 44, child: Checkbox(value: items[i].done,
                  onChanged: (v) => toggle(items[i], v),
                  side: const BorderSide(color: Color(0xFF9A82C8), width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  fillColor: WidgetStateProperty.resolveWith((states) =>
                    states.contains(WidgetState.selected) ? purple : Colors.white))),
                const SizedBox(width: 10),
                Expanded(child: Text(items[i].title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: ink,
                  decoration: items[i].done ? TextDecoration.lineThrough : TextDecoration.none,
                  decorationColor: const Color(0xFF81768F)))),
                if (tab == 1) IconButton(visualDensity: VisualDensity.compact, tooltip: 'Kustuta',
                  onPressed: () => remove(items[i]),
                  icon: const Icon(Icons.delete_outline, color: Color(0xFF9A91A8), size: 20)),
              ]))),
        ],
      ]),
  );

  Widget tasksView() => ListView(padding: const EdgeInsets.fromLTRB(26, 28, 26, 24), children: [
    const Text('Ülesanded', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: ink)),
    const SizedBox(height: 7),
    const Text('Kõik sinu tegemised ühes kohas.', style: TextStyle(color: Color(0xFF777187))),
    const SizedBox(height: 22), taskCard(tasks), const SizedBox(height: 20),
    SizedBox(height: 49, child: FilledButton.icon(onPressed: showAddDialog,
      icon: const Icon(Icons.add), label: const Text('Lisa ülesanne'),
      style: FilledButton.styleFrom(backgroundColor: purple,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
  ]);

  Widget profileView(int done, int total) => ListView(padding: const EdgeInsets.fromLTRB(26, 28, 26, 24), children: [
    const Text('Profiil', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: ink)),
    const SizedBox(height: 24),
    Container(padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: lilac, borderRadius: BorderRadius.circular(22)),
      child: Column(children: const [
        CircleAvatar(radius: 34, backgroundColor: Colors.white, child: Icon(Icons.person_rounded, color: purple, size: 36)),
        SizedBox(height: 12), Text('Minu päev', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: ink)),
        SizedBox(height: 4), Text('Sinu igapäevaste tegemiste abiline', style: TextStyle(color: Color(0xFF594581), fontSize: 12)),
      ])),
    const SizedBox(height: 18),
    Container(padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)),
      child: Column(children: [
        statRow('Kõik ülesanded', '$total'), const Divider(height: 22, color: border),
        statRow('Tehtud ülesanded', '$done'), const Divider(height: 22, color: border),
        statRow('Veel tegemata', '${total - done}'),
      ])),
  ]);

  Widget statRow(String label, String value) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(label, style: const TextStyle(color: Color(0xFF686176), fontSize: 14)),
    Text(value, style: const TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.bold)),
  ]);
}
