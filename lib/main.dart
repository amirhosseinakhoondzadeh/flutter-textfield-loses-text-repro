import 'package:flutter/material.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) =>
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: NoteScreen(),
      );
}

class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key});
  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  bool highlighted = false;

  @override
  Widget build(BuildContext context) {
    const field = TracedField();

    return Scaffold(
      appBar: AppBar(title: const Text('Meeting notes')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: highlighted
            ? Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: field,
              )
            : field,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => highlighted = !highlighted),
        child: const Icon(Icons.format_paint),
      ),
    );
  }
}

class TracedField extends StatefulWidget {
  const TracedField({super.key});
  @override
  State<TracedField> createState() => _TracedFieldState();
}

class _TracedFieldState extends State<TracedField> {
  @override
  void initState() {
    super.initState();
    debugPrint('FIELD CREATED, memory empty');
  }

  @override
  void dispose() {
    debugPrint('FIELD DESTROYED, your text died here');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const TextField(
        decoration: InputDecoration(hintText: 'Type your meeting notes'),
      );
}
