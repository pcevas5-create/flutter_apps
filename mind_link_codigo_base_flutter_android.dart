// MindLink PRO — Flutter (Android)
// Uso personal / mentalismo

import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

void main() {
  runApp(const MindLinkApp());
}

class MindLinkApp extends StatelessWidget {
  const MindLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const RoutineSelector(),
    );
  }
}

// ===============================
// MODELO DE RUTINA
// ===============================
class CustomRoutine {
  String title;
  List<String> items;
  CustomRoutine(this.title, this.items);
}

List<CustomRoutine> customRoutines = [];

// ===============================
// SELECTOR DE RUTINAS
// ===============================
class RoutineSelector extends StatelessWidget {
  const RoutineSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MindLink')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RoutineEditor()),
        ),
      ),
      body: ListView(
        children: [
          ...customRoutines.map((r) => ListTile(
                title: Text(r.title),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GenericRoutine(routine: r),
                  ),
                ),
              )),
          const Divider(),
          ListTile(
            title: const Text('Fecha pensada'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DateRoutine()),
            ),
          ),
        ],
      ),
    );
  }
}

// ===============================
// EDITOR DE RUTINAS
// ===============================
class RoutineEditor extends StatefulWidget {
  const RoutineEditor({super.key});

  @override
  State<RoutineEditor> createState() => _RoutineEditorState();
}

class _RoutineEditorState extends State<RoutineEditor> {
  final titleCtrl = TextEditingController();
  final itemCtrl = TextEditingController();
  final List<String> items = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Rutina')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Nombre de la rutina')),
          TextField(controller: itemCtrl, decoration: const InputDecoration(labelText: 'Agregar ítem')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                items.add(itemCtrl.text);
                itemCtrl.clear();
              });
            },
            child: const Text('Agregar'),
          ),
          Expanded(child: ListView(children: items.map((e) => ListTile(title: Text(e))).toList())),
          ElevatedButton(
            onPressed: () {
              customRoutines.add(CustomRoutine(titleCtrl.text, items));
              Navigator.pop(context);
            },
            child: const Text('Guardar Rutina'),
          ),
        ]),
      ),
    );
  }
}

// ===============================
// RUTINA GENÉRICA (NOMBRES / CIUDADES)
// ===============================
class GenericRoutine extends StatefulWidget {
  final CustomRoutine routine;
  const GenericRoutine({super.key, required this.routine});

  @override
  State<GenericRoutine> createState() => _GenericRoutineState();
}

class _GenericRoutineState extends State<GenericRoutine> {
  String selected = '';

  @override
  void initState() {
    selected = widget.routine.items.first;
    super.initState();
  }

  void _secret(BuildContext context) async {
    await Future.delayed(const Duration(seconds: 2));
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 80);
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PerformerScreen(title: widget.routine.title, result: selected),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: () => _secret(context),
      child: Scaffold(
        appBar: AppBar(title: Text(widget.routine.title)),
        body: ListView.builder(
          itemCount: widget.routine.items.length,
          itemBuilder: (_, i) => ListTile(
            title: Text(widget.routine.items[i]),
            onTap: () => setState(() => selected = widget.routine.items[i]),
          ),
        ),
      ),
    );
  }
}

// ===============================
// RUTINA FECHA
// ===============================
class DateRoutine extends StatefulWidget {
  const DateRoutine({super.key});

  @override
  State<DateRoutine> createState() => _DateRoutineState();
}

class _DateRoutineState extends State<DateRoutine> {
  DateTime date = DateTime.now();

  void _secret(BuildContext context) async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(pattern: [0, 40, 80, 40]);
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PerformerScreen(
          title: 'FECHA',
          result: '${date.day}/${date.month}/${date.year}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _secret(context),
      child: Scaffold(
        appBar: AppBar(title: const Text('Piensa una fecha')),
        body: Center(
          child: ElevatedButton(
            child: const Text('Seleccionar fecha'),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                firstDate: DateTime(1980),
                lastDate: DateTime(2035),
                initialDate: date,
              );
              if (picked != null) setState(() => date = picked);
            },
          ),
        ),
      ),
    );
  }
}

// ===============================
// PANTALLA PERFORMER
// ===============================
class PerformerScreen extends StatelessWidget {
  final String title;
  final String result;

  const PerformerScreen({super.key, required this.title, required this.result});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(title, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 10),
          Text(result, style: const TextStyle(fontSize: 46, color: Colors.greenAccent)),
          const SizedBox(height: 30),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('VOLVER')),
        ]),
      ),
    );
  }
}

/*
MODO CLOSE-UP + VIBRACIÓN CODIFICADA

TOGGLE SECRETO CLOSE-UP:
- Mantén presionada la esquina superior izquierda 4 segundos
- Vibración larga = modo CLOSE-UP ON
- Dos vibraciones cortas = modo SHOW OFF

VIBRACIÓN CODIFICADA:
- 1 vibración corta  -> Palabra / Nombre
- 2 vibraciones      -> Ciudad
- 3 vibraciones      -> Fecha

DEPENDENCIA:
Agrega en pubspec.yaml:
  vibration: ^1.8.4
*/
