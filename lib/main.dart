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
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = TracedField(controller: controller);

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
  const TracedField({super.key, required this.controller});
  final TextEditingController controller;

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
  Widget build(BuildContext context) => TextField(
        controller: widget.controller,
        decoration: const InputDecoration(hintText: 'Type your meeting notes'),
      );
}
