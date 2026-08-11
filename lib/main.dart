import 'package:flutter/material.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) =>
      const MaterialApp(debugShowCheckedModeBanner: false, home: NoteScreen());
}

class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key});
  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  bool highlighted = false;
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      decoration: const InputDecoration(hintText: 'Type your meeting notes'),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Meeting notes')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        // Same widget structure in both states so the TextField's element (and
        // its focus) survives the toggle; only the decoration changes.
        child: Container(
          padding: highlighted ? const EdgeInsets.all(12) : EdgeInsets.zero,
          decoration: BoxDecoration(
            color: highlighted ? Colors.amber.shade100 : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: field,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => highlighted = !highlighted),
        child: const Icon(Icons.format_paint),
      ),
    );
  }
}
