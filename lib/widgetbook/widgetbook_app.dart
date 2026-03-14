import 'package:accessibility_tools/accessibility_tools.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:widgetbook/widgetbook.dart';

class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      addons: [
        TextScaleAddon(min: 0.5, max: 4.0, divisions: 14),
        // ignore: experimental_member_use
        SemanticsAddon(),
        BuilderAddon(
          name: 'Accessibility',
          builder: (context, child) => AccessibilityTools(child: child),
        ),
      ],
      directories: [
        WidgetbookCategory(
          name: 'Accessibility Rules',
          children: [
            _touchTargetComponent(),
            _preferSemanticWidgetsComponent(),
            _allowTextScalingComponent(),
            _excludeDecorativeSemanticsComponent(),
            _customImageLabelsComponent(),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Touch targets must be at least 48x48 pixels
// ---------------------------------------------------------------------------
WidgetbookComponent _touchTargetComponent() {
  return WidgetbookComponent(
    name: 'Touch Target Size (48x48)',
    useCases: [
      WidgetbookUseCase(
        name: 'Good — IconButton with 48x48 target',
        builder: (context) => _ExampleFrame(
          verdict: _Verdict.good,
          description:
              'IconButton automatically enforces a 48x48 dp minimum touch '
              'target. The Accessibility addon will show no warnings here.',
          howToTest:
              'Enable the Accessibility addon in the right panel. It uses '
              'accessibility_tools to flag touch targets smaller than 48x48. '
              'This example should show no overlay warnings.',
          child: IconButton(
            icon: SvgPicture.asset(
              'assets/icons/favorite.svg',
              width: 24,
              height: 24,
              colorFilter:
                  const ColorFilter.mode(Colors.red, BlendMode.srcIn),
            ),
            onPressed: () => debugPrint('Good example tapped'),
            tooltip: 'Favourite',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Bad — GestureDetector with tiny target',
        builder: (context) => _ExampleFrame(
          verdict: _Verdict.bad,
          description:
              'A GestureDetector around a 24x24 SVG creates a touch target '
              'that is far too small. Screen reader users and people with '
              'motor impairments will struggle to activate it.',
          howToTest:
              'Enable the Accessibility addon — it will highlight the '
              'undersized touch target with a warning overlay. The target is '
              'only 24x24 dp instead of the required 48x48.',
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => debugPrint('Bad example tapped'),
              child: SvgPicture.asset(
                'assets/icons/favorite.svg',
                width: 24,
                height: 24,
                colorFilter:
                    const ColorFilter.mode(Colors.red, BlendMode.srcIn),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// 2. Prefer widgets with built-in semantics
// ---------------------------------------------------------------------------
WidgetbookComponent _preferSemanticWidgetsComponent() {
  return WidgetbookComponent(
    name: 'Prefer Semantic Widgets',
    useCases: [
      WidgetbookUseCase(
        name: 'Good — ElevatedButton',
        builder: (context) => _ExampleFrame(
          verdict: _Verdict.good,
          description:
              'ElevatedButton provides built-in semantics: screen readers '
              'announce "Submit, button", telling the user both the label '
              'and the role.',
          howToTest:
              'Toggle the Semantics addon on. You will see a semantic node '
              'with role "button" and label "Submit". Compare this to the '
              'bad example where no button role is present.',
          child: ElevatedButton(
            onPressed: () => debugPrint('Good example tapped'),
            child: const Text('Submit'),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Bad — Listener + Container (no semantics)',
        builder: (context) => _ExampleFrame(
          verdict: _Verdict.bad,
          description:
              'A Listener + Container looks like a button visually but is '
              'completely invisible to the accessibility system. Unlike '
              'GestureDetector (which at least registers an onTap action), '
              'Listener works at the raw pointer level and adds zero '
              'semantic information. Screen readers cannot discover or '
              'activate this "button" at all.',
          howToTest:
              'Toggle the Semantics addon on. The good example shows a '
              'semantic node with role "button", label "Submit", and a tap '
              'action. This bad example shows only a plain text node — no '
              'button role, no tap action. A screen reader user would have '
              'no way to know this is interactive.',
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Listener(
              onPointerUp: (_) => debugPrint('Bad example tapped'),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Submit',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// 3. Allow text scaling
// ---------------------------------------------------------------------------
WidgetbookComponent _allowTextScalingComponent() {
  return WidgetbookComponent(
    name: 'Allow Text Scaling',
    useCases: [
      WidgetbookUseCase(
        name: 'Good — flexible container',
        builder: (context) => _ExampleFrame(
          verdict: _Verdict.good,
          description:
              'This container has no fixed height — it grows naturally when '
              'the user increases their system font size. The text remains '
              'fully readable at any scale.',
          howToTest:
              'Use the Text Scale addon slider (in the right panel) to '
              'increase the scale factor to 2x, 3x, or even 4x. The '
              'container expands and the text stays fully visible and '
              'readable. No clipping occurs.',
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'This text respects your system font size setting.',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Bad — fixed height with clamped scale',
        builder: (context) => _ExampleFrame(
          verdict: _Verdict.bad,
          description:
              'This container overrides MediaQuery to force '
              'TextScaler.noScaling, and uses a fixed 30px SizedBox that '
              'clips. The user\'s font size preference is completely '
              'ignored.',
          howToTest:
              'Use the Text Scale addon slider to increase the scale. '
              'Notice the text inside the bordered box does NOT grow — it '
              'stays at 1x and clips. Compare with the good example at the '
              'same scale factor to see the difference.',
          child: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.noScaling),
            child: SizedBox(
              height: 30,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                clipBehavior: Clip.hardEdge,
                child: const Text(
                  'This text is locked at 1x scale and clips.',
                  style: TextStyle(fontSize: 16),
                  overflow: TextOverflow.clip,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// 4. Hide decorative / redundant elements from screen readers
// ---------------------------------------------------------------------------
WidgetbookComponent _excludeDecorativeSemanticsComponent() {
  return WidgetbookComponent(
    name: 'Hide Decorative Semantics',
    useCases: [
      WidgetbookUseCase(
        name: 'Good — ExcludeSemantics on decorative icon',
        builder: (context) => _ExampleFrame(
          verdict: _Verdict.good,
          description:
              'The green dot is wrapped in ExcludeSemantics so the screen '
              'reader only announces "Online" — clean and efficient.',
          howToTest:
              'Toggle the Semantics addon on. The semantic tree should show '
              'a single text node "Online" with no separate entry for the '
              'dot icon. Compare with the bad example to see the extra '
              'semantic node.',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(Icons.circle, size: 8,
                    color: Colors.green.shade600,
                    semanticLabel: 'Green status dot'),
              ),
              const SizedBox(width: 8),
              const Text('Online'),
            ],
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Bad — decorative icon exposed to screen reader',
        builder: (context) => _ExampleFrame(
          verdict: _Verdict.bad,
          description:
              'The green dot icon is in the semantic tree, so the screen '
              'reader announces "circle" before "Online" — unnecessary '
              'noise that slows down navigation.',
          howToTest:
              'Toggle the Semantics addon on. You will see two semantic '
              'nodes: one for the circle icon and one for "Online". A '
              'screen reader user would have to swipe through both.',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 8, color: Colors.green.shade600,
                  semanticLabel: 'Green status dot'),
              const SizedBox(width: 8),
              const Text('Online'),
            ],
          ),
        ),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// 5. Add descriptive labels to images
// ---------------------------------------------------------------------------
WidgetbookComponent _customImageLabelsComponent() {
  return WidgetbookComponent(
    name: 'Descriptive Image Labels',
    useCases: [
      WidgetbookUseCase(
        name: 'Good — Semantics label on image',
        builder: (context) => _ExampleFrame(
          verdict: _Verdict.good,
          description:
              'The image placeholder is wrapped in a Semantics widget with '
              'a descriptive label. A screen reader announces "Mountain '
              'landscape at sunset with orange and purple sky" instead of '
              'just "image".',
          howToTest:
              'Toggle the Semantics addon on. The semantic tree will show '
              'a node with the label "Mountain landscape at sunset with '
              'orange and purple sky". This is exactly what a screen reader '
              'would announce.',
          child: Semantics(
            label:
                'Mountain landscape at sunset with orange and purple sky',
            child: Container(
              width: 200,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.orange, Colors.deepPurple, Colors.indigo],
                ),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.landscape, size: 48,
                  color: Colors.white70),
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Bad — image with no semantic label',
        builder: (context) => _ExampleFrame(
          verdict: _Verdict.bad,
          description:
              'This image has no semantic label. A screen reader will '
              'either say "image" or skip it entirely — the user has no '
              'idea what the image shows.',
          howToTest:
              'Toggle the Semantics addon on. The semantic tree has no '
              'meaningful label for this image — only generic or missing '
              'information. Compare with the good example to see the '
              'descriptive label appear.',
          child: Container(
            width: 200,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.orange, Colors.deepPurple, Colors.indigo],
              ),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.landscape, size: 48,
                color: Colors.white70),
          ),
        ),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Shared helper widgets
// ---------------------------------------------------------------------------

enum _Verdict { good, bad }

class _ExampleFrame extends StatelessWidget {
  const _ExampleFrame({
    required this.verdict,
    required this.description,
    required this.howToTest,
    required this.child,
  });

  final _Verdict verdict;
  final String description;
  final String howToTest;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color =
        verdict == _Verdict.good ? Colors.green.shade700 : Colors.red.shade700;
    final icon =
        verdict == _Verdict.good ? Icons.check_circle : Icons.cancel;
    final label = verdict == _Verdict.good ? 'Good example' : 'Bad example';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Verdict badge
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Description
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),

          // How to test
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.science, size: 16, color: Colors.blue.shade700),
                    const SizedBox(width: 6),
                    Text(
                      'How to test in Widgetbook',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  howToTest,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.blue.shade900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Live widget preview
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Live preview',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 12),
                Center(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
