# flutter-textfield-loses-text-repro

Type into a Flutter TextField, tap one button, and everything you typed
is gone. Nothing crashes. No exception, no red screen, no line in the
console. This repo reproduces the bug, instruments it, fixes it twice,
and proves which fix does the work.

Built on Flutter 3.44.1, Dart 3.12.1. The app is 48 lines: one text
field, one bool, and the conditional wrapper every Flutter codebase has
in it somewhere:

```dart
child: highlighted
    ? Container(
        decoration: BoxDecoration(color: Colors.amber.shade100),
        child: field,
      )
    : field,
```

## The mechanism

The tap toggles `highlighted`, and the wrapper changes what sits at that
slot in the element tree: a TextField before, a Container after. During
the rebuild, `Element.updateChild` calls `Widget.canUpdate`, which
compares runtimeType and key at the position. Different runtimeType
means false, false means no reuse: the old element is deactivated, a
fresh subtree is inflated, and at the end of the frame `finalizeTree`
unmounts the old one and calls `dispose` on its State.

A TextField you pass no controller to creates one for itself, inside
its own State, and disposes it there. One line above it in the same
`dispose` sits a FocusNode the field also made for itself. Your text
was never in the widget. It was in that State object, and three lines
of code kill the text and the focus together.

The field being `const` changes nothing. Reconciliation compares type
and key at a position, never object identity.

## Run the proof

```
flutter test test/tree_shape_test.dart
```

Six variants of the same screen, one scripted interaction each (type,
tap, then read the text, the focus, and the keyboard), about two
seconds total:

| Row | Variant | Text | Focus | Keyboard |
|---|---|---|---|---|
| A | the bug | lost | lost | closed |
| B | controller hoisted, tree still changes shape | kept | lost | closed |
| C | the full fix: stable tree, controller hoisted | kept | kept | open |
| D | stable tree only, controller left inside the field | kept | kept | open |
| E | near miss: `color:` on the Container instead of `decoration:` | kept | lost | closed |
| F | the near miss without the hoist | lost | lost | closed |

Row D is the finding. Strip the hoisted controller back out of the full
fix and all three readings stay green: the stable tree does all the
work for this bug, and the hoist is insurance against a tree change
that has not happened yet. Row E is the same lesson from the other
side: `Container` inserts a ColoredBox only when its `color` property
is not null, so one property name brings the whole bug back wearing a
fix.

## Branches and commits

`main` tells the story in four commits: the bug, the instrumented field
(a `debugPrint` when the State is created and one when it dies), the
hoisted-controller fix, and the six-variant test. Branch `agent-fix`
forks from the bug commit and carries an AI agent's two-part patch:
the same controller hoist, plus keeping the Container in both branches
so the tree never changes shape.

The walkthrough video is on the essential semicolon YouTube channel.
