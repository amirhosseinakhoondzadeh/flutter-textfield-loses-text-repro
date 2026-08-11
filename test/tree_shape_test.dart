// Gate 1 claim check for v08. Five variants of the same screen, one
// identical script run against each: type, tap highlight, look.
//
// Variants:
//   A bug          no controller, wrapper appears and disappears
//   B amir         controller hoisted, wrapper still appears and disappears
//   C agent        controller hoisted, Container present in both states
//   D agentMinus   Container present in both states, NO controller hoist
//   E nearMiss     Container present in both states, but varies color: to null
//
// D is the question: is the controller hoist load-bearing in the agent's fix?
// E is the near-miss beat in the brief, which was verified from source and
// never filmed.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

enum Variant { bug, amir, agent, agentMinus, nearMiss, nearMissMinus }

class Screen extends StatefulWidget {
  const Screen(this.variant, {super.key});
  final Variant variant;
  @override
  State<Screen> createState() => _ScreenState();
}

class _ScreenState extends State<Screen> {
  bool highlighted = false;
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // The variants that hoist state pass the controller down; the others let
  // TextField create and own one inside its own State.
  bool get hoists =>
      widget.variant == Variant.amir ||
      widget.variant == Variant.agent ||
      widget.variant == Variant.nearMiss;

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: hoists ? controller : null,
      decoration: const InputDecoration(hintText: 'Type your meeting notes'),
    );

    late final Widget body;
    switch (widget.variant) {
      case Variant.bug:
      case Variant.amir:
        body = highlighted
            ? Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: field,
              )
            : field;
      case Variant.agent:
      case Variant.agentMinus:
        // The agent's patch, verbatim in shape: same widget in both states,
        // only the decoration changes. decoration is never null.
        body = Container(
          padding: highlighted ? const EdgeInsets.all(12) : EdgeInsets.zero,
          decoration: BoxDecoration(
            color: highlighted ? Colors.amber.shade100 : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: field,
        );
      case Variant.nearMiss:
      case Variant.nearMissMinus:
        // One property different: color: instead of the color inside
        // decoration:. Container.build inserts a ColoredBox only when color
        // is non-null (container.dart:405).
        body = Container(
          padding: highlighted ? const EdgeInsets.all(12) : EdgeInsets.zero,
          color: highlighted ? Colors.amber.shade100 : null,
          child: field,
        );
    }

    return MaterialApp(
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: body),
        floatingActionButton: FloatingActionButton(
          onPressed: () => setState(() => highlighted = !highlighted),
          child: const Icon(Icons.format_paint),
        ),
      ),
    );
  }
}

Future<({bool text, bool focus, bool keyboard})> run(
  WidgetTester tester,
  Variant v,
) async {
  await tester.pumpWidget(Screen(v));

  await tester.tap(find.byType(TextField));
  await tester.pump();
  await tester.enterText(find.byType(TextField), 'Budget meeting with Sarah');
  await tester.pump();

  expect(find.text('Budget meeting with Sarah'), findsOneWidget,
      reason: '$v: text was not there before the tap');
  expect(tester.testTextInput.isVisible, isTrue,
      reason: '$v: keyboard was not up before the tap');

  await tester.tap(find.byType(FloatingActionButton));
  await tester.pumpAndSettle();

  return (
    text: find.text('Budget meeting with Sarah').evaluate().isNotEmpty,
    focus: tester.binding.focusManager.primaryFocus?.context?.widget is EditableText ||
        (find.byType(EditableText).evaluate().isNotEmpty &&
            tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus),
    keyboard: tester.testTextInput.isVisible,
  );
}

void main() {
  testWidgets('A bug: text dies', (t) async {
    final r = await run(t, Variant.bug);
    debugPrint('A bug        text=${r.text} focus=${r.focus} keyboard=${r.keyboard}');
    expect(r.text, isFalse);
  });

  testWidgets('B amir: text survives, focus does not', (t) async {
    final r = await run(t, Variant.amir);
    debugPrint('B amir       text=${r.text} focus=${r.focus} keyboard=${r.keyboard}');
    expect(r.text, isTrue);
    expect(r.focus, isFalse);
  });

  testWidgets('C agent: text and focus both survive', (t) async {
    final r = await run(t, Variant.agent);
    debugPrint('C agent      text=${r.text} focus=${r.focus} keyboard=${r.keyboard}');
    expect(r.text, isTrue);
    expect(r.focus, isTrue);
  });

  testWidgets('D agent minus the hoist: is the controller load-bearing?', (t) async {
    final r = await run(t, Variant.agentMinus);
    debugPrint('D agentMinus text=${r.text} focus=${r.focus} keyboard=${r.keyboard}');
  });

  testWidgets('E near miss: color: instead of decoration:', (t) async {
    final r = await run(t, Variant.nearMiss);
    debugPrint('E nearMiss   text=${r.text} focus=${r.focus} keyboard=${r.keyboard}');
  });

  testWidgets('F near miss without the hoist: the whole bug is back', (t) async {
    final r = await run(t, Variant.nearMissMinus);
    debugPrint('F nearMiss-  text=${r.text} focus=${r.focus} keyboard=${r.keyboard}');
  });
}
