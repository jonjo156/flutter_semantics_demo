# Flutter Accessibility Rules

## 1. Touch targets must be at least 48x48 pixels

Interactive elements need a minimum 48x48 logical pixel touch target so users with motor impairments can activate them reliably.

Wrapping a small SVG in a `GestureDetector` gives a tap area that matches only the SVG dimensions. Use `IconButton` instead — it enforces 48x48 automatically.

```dart
// Good
IconButton(
  icon: SvgPicture.asset('assets/icons/favorite.svg', width: 24, height: 24),
  onPressed: () {},
  tooltip: 'Favourite',
)

// Bad — touch target is only 24x24
GestureDetector(
  onTap: () {},
  child: SvgPicture.asset('assets/icons/favorite.svg', width: 24, height: 24),
)
```

## 2. Prefer widgets with built-in semantics

Material widgets like `ElevatedButton` announce their role, label, and state to screen readers automatically. A `Listener` + `Container` that looks like a button is invisible to the accessibility system.

```dart
// Good — screen reader announces: "Submit, button"
ElevatedButton(
  onPressed: () {},
  child: const Text('Submit'),
)

// Bad — screen reader announces: "Submit" (no role, no tap action)
Listener(
  onPointerUp: (_) {},
  child: Container(
    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    decoration: BoxDecoration(color: Colors.deepPurple, borderRadius: BorderRadius.circular(8)),
    child: Text('Submit', style: TextStyle(color: Colors.white)),
  ),
)
```

## 3. Allow text scaling

Never override the system text scale factor. Users with low vision depend on larger text. Use flexible layouts that grow with the text instead of fixed-height containers that clip.

```dart
// Good — container grows with text size
Container(
  padding: const EdgeInsets.all(12),
  child: const Text('This text respects your system font size setting.'),
)

// Bad — forces scale to 1.0 and clips overflow
MediaQuery(
  data: const MediaQueryData(textScaler: TextScaler.noScaling),
  child: SizedBox(
    height: 30,
    child: Text('This text is locked at 1x scale and clips.', overflow: TextOverflow.clip),
  ),
)
```

## 4. Hide decorative elements from screen readers

Use `ExcludeSemantics` to remove purely decorative widgets (status dots, dividers, background patterns) from the accessibility tree. Only hide elements that are truly decorative — never hide content that conveys meaning.

```dart
// Good — screen reader announces: "Online"
Row(
  children: [
    ExcludeSemantics(
      child: Icon(Icons.circle, size: 8, color: Colors.green),
    ),
    const SizedBox(width: 8),
    const Text('Online'),
  ],
)

// Bad — screen reader announces: "Green status dot", then "Online"
Row(
  children: [
    Icon(Icons.circle, size: 8, color: Colors.green, semanticLabel: 'Green status dot'),
    const SizedBox(width: 8),
    const Text('Online'),
  ],
)
```

## 5. Add descriptive labels to images

Wrap images in a `Semantics` widget with a meaningful label, or use the `semanticLabel` parameter. Describe what the image depicts, not what the element is.

```dart
// Good — screen reader announces: "Mountain landscape at sunset"
Semantics(
  label: 'Mountain landscape at sunset with orange and purple sky',
  child: Image.asset('assets/images/sunset.jpg'),
)

// Also good
Image.asset(
  'assets/images/sunset.jpg',
  semanticLabel: 'Mountain landscape at sunset',
)

// Bad — screen reader announces: "image" or nothing
Image.asset('assets/images/sunset.jpg')
```
