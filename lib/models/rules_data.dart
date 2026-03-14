import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'accessibility_rule.dart';

final List<AccessibilityRule> accessibilityRules = [
  AccessibilityRule(
    id: 'touch-target-48',
    title: 'Touch targets must be at least 48x48 pixels',
    summary:
        'Interactive elements need a minimum 48x48 logical pixel touch target '
        'so users with motor impairments can activate them reliably.',
    description:
        'The Web Content Accessibility Guidelines (WCAG) and Material Design '
        'both recommend a minimum touch target size of 48x48 logical pixels. '
        'Small touch targets make it difficult for users with motor '
        'impairments, tremors, or limited dexterity to interact with your app.\n\n'
        'When using SVG icons, it\'s easy to create undersized touch targets. '
        'Wrapping a small SVG in a GestureDetector gives a tap area that '
        'matches only the SVG dimensions. Instead, use an IconButton with '
        'SvgPicture as its icon — IconButton enforces a 48x48 minimum '
        'automatically.\n\n'
        'Flutter\'s accessibility scanner will flag touch targets smaller than '
        '48x48 pixels.',
    exampleBuilder: () => IconButton(
      icon: SvgPicture.asset(
        'assets/icons/favorite.svg',
        width: 24,
        height: 24,
        colorFilter: const ColorFilter.mode(Colors.red, BlendMode.srcIn),
      ),
      onPressed: () => debugPrint('Good example tapped'),
      tooltip: 'Favourite',
    ),
    badExampleBuilder: () => MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => debugPrint('Bad example tapped'),
        child: SvgPicture.asset(
          'assets/icons/favorite.svg',
          width: 24,
          height: 24,
          colorFilter: const ColorFilter.mode(Colors.red, BlendMode.srcIn),
        ),
      ),
    ),
    goodExampleCode: '''
// Good: IconButton enforces a 48x48 minimum touch target
IconButton(
  icon: SvgPicture.asset(
    'assets/icons/favorite.svg',
    width: 24,
    height: 24,
  ),
  onPressed: () {},
  tooltip: 'Favourite',
)''',
    badExampleCode: '''
// Bad: GestureDetector around a small SVG — only 24x24
GestureDetector(
  onTap: () {},
  child: SvgPicture.asset(
    'assets/icons/favorite.svg',
    width: 24,
    height: 24,
  ),
)''',
    rationale:
        'A 48x48 dp target corresponds to roughly 9mm on most screens, which '
        'is the recommended minimum physical size for comfortable tapping. '
        'Users with Parkinson\'s disease, arthritis, or situational '
        'impairments (e.g. wearing gloves, using the app one-handed on a bus) '
        'all benefit from larger targets.',
  ),
  AccessibilityRule(
    id: 'prefer-semantic-widgets',
    title: 'Prefer widgets with built-in semantics',
    summary:
        'Use Material widgets like ElevatedButton instead of building '
        'tappable containers from scratch — they announce their role, '
        'label, and state to screen readers automatically.',
    description:
        'Flutter\'s Material widgets (ElevatedButton, TextButton, '
        'OutlinedButton, etc.) come with built-in semantics that announce '
        'the widget\'s role as a button, its label, and whether it is '
        'enabled or disabled. Screen readers like TalkBack and VoiceOver '
        'rely on this semantic information to describe the UI to users.\n\n'
        'When you build a "button" out of a GestureDetector and a '
        'Container, none of that information is present. The screen reader '
        'sees only a generic element with no role — the user has no idea '
        'it can be tapped, or what it does.\n\n'
        'If you must use a custom widget, you can add semantics manually '
        'with the Semantics widget, but it is almost always simpler and '
        'more reliable to start with a Material widget and style it to '
        'match your design.',
    exampleBuilder: () => ElevatedButton(
      onPressed: () => debugPrint('Good example tapped'),
      child: const Text('Submit'),
    ),
    badExampleBuilder: () => MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Listener(
        onPointerUp: (_) => debugPrint('Bad example tapped'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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
    goodExampleCode: '''
// Good: ElevatedButton provides semantics out of the box
// Screen reader announces: "Submit, button"
ElevatedButton(
  onPressed: () {},
  child: const Text('Submit'),
)''',
    badExampleCode: '''
// Bad: Listener + Container — invisible to screen readers
// Listener handles taps at the pointer level but adds
// zero semantic information (no role, no tap action).
Listener(
  onPointerUp: (_) {},
  child: Container(
    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.deepPurple,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text('Submit', style: TextStyle(color: Colors.white)),
  ),
)''',
    rationale:
        'Screen reader users depend on semantic roles to understand what '
        'they can interact with. A widget announced as "Submit, button" '
        'tells the user exactly what it does and that it is tappable. '
        'A widget announced as just "Submit" gives no indication that it '
        'is interactive. Material widgets also handle focus, hover, and '
        'disabled states accessibly — reimplementing all of that correctly '
        'in a custom widget is error-prone.',
  ),
  AccessibilityRule(
    id: 'allow-text-scaling',
    title: 'Allow text scaling',
    summary:
        'Never clamp or override the system text scale factor — users with '
        'low vision depend on larger text to read your app.',
    description:
        'Users can increase the text size in their device settings to make '
        'content readable. Flutter respects this automatically through '
        'MediaQuery.textScaleFactorOf(context).\n\n'
        'However, if you wrap a subtree in MediaQuery with a hardcoded '
        'textScaleFactor of 1.0, or use a Text widget with an explicit '
        'fontSize inside a fixed-height container that clips, you break '
        'text scaling. The user\'s preference is silently ignored.\n\n'
        'Instead, use flexible layouts (Expanded, Flexible, intrinsic '
        'sizing) that grow with the text, and never clamp the scale factor.',
    exampleBuilder: () => Builder(
      builder: (context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        // Height is flexible — grows with text size
        child: const Text(
          'This text respects your system font size setting.',
          style: TextStyle(fontSize: 16),
        ),
      ),
    ),
    badExampleBuilder: () => MediaQuery(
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
    goodExampleCode: '''
// Good: flexible container that grows with text size
Container(
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(
    border: Border.all(color: Colors.grey.shade300),
    borderRadius: BorderRadius.circular(8),
  ),
  child: const Text(
    'This text respects your system font size setting.',
    style: TextStyle(fontSize: 16),
  ),
)''',
    badExampleCode: '''
// Bad: forces textScaleFactor to 1.0 and clips overflow
MediaQuery(
  data: const MediaQueryData(textScaleFactor: 1.0),
  child: SizedBox(
    height: 30,
    child: Text(
      'This text is locked at 1x scale and clips.',
      style: TextStyle(fontSize: 16),
      overflow: TextOverflow.clip,
    ),
  ),
)''',
    rationale:
        'Approximately 1 in 6 people worldwide have a vision impairment. '
        'Many rely on larger text sizes set at the OS level. When an app '
        'overrides the text scale factor or uses fixed-height containers '
        'that clip enlarged text, those users cannot read the content. '
        'Flutter\'s layout system already handles dynamic text sizing — '
        'the key is to not fight it.',
  ),
  AccessibilityRule(
    id: 'exclude-decorative-semantics',
    title: 'Hide decorative or redundant elements from screen readers',
    summary:
        'Use ExcludeSemantics to hide purely decorative elements like '
        'dividers, background patterns, or redundant labels so the screen '
        'reader stays focused on meaningful content.',
    description:
        'Screen readers announce every semantic node in the tree. When '
        'decorative elements — icons used purely for visual flair, '
        'dividers, background images, or small helper text that repeats '
        'information already conveyed by a nearby label — are left in the '
        'semantic tree, they create noise.\n\n'
        'Users have to swipe through extra elements that add no value, '
        'making the experience slower and more confusing. Use '
        'ExcludeSemantics or Semantics(excludeSemantics: true) to remove '
        'decorative or redundant widgets from the accessibility tree.\n\n'
        'Note: only hide elements that are truly decorative or redundant. '
        'Never hide content that conveys meaning.',
    exampleBuilder: () => Row(
      children: [
        ExcludeSemantics(
          child: Icon(Icons.circle, size: 8, color: Colors.green.shade600,
              semanticLabel: 'Green status dot'),
        ),
        const SizedBox(width: 8),
        const Text('Online'),
      ],
    ),
    badExampleBuilder: () => Row(
      children: [
        Icon(Icons.circle, size: 8, color: Colors.green.shade600,
            semanticLabel: 'Green status dot'),
        const SizedBox(width: 8),
        const Text('Online'),
      ],
    ),
    goodExampleCode: '''
// Good: decorative dot is hidden from screen reader
// Screen reader announces: "Online"
Row(
  children: [
    ExcludeSemantics(
      child: Icon(Icons.circle, size: 8, color: Colors.green),
    ),
    const SizedBox(width: 8),
    const Text('Online'),
  ],
)''',
    badExampleCode: '''
// Bad: screen reader announces the dot icon separately
// Screen reader announces: "circle, Online"
Row(
  children: [
    Icon(Icons.circle, size: 8, color: Colors.green),
    const SizedBox(width: 8),
    const Text('Online'),
  ],
)''',
    rationale:
        'Every extra semantic node a screen reader user has to navigate '
        'adds time and cognitive load. A sighted user can instantly skip '
        'over a decorative dot, but a screen reader user must listen to '
        'each announcement sequentially. Hiding redundant elements keeps '
        'the experience clean and efficient. The WCAG guideline 1.1.1 '
        'explicitly notes that decorative images should have empty or no '
        'alternative text.',
  ),
  AccessibilityRule(
    id: 'custom-image-labels',
    title: 'Add descriptive labels to images',
    summary:
        'Wrap images in a Semantics widget with a meaningful label so '
        'screen readers describe the content instead of just saying "image".',
    description:
        'When a screen reader encounters an Image widget with no semantic '
        'label, it may announce nothing at all, or just say "image" — '
        'giving the user no idea what the image shows.\n\n'
        'Use the Semantics widget with a descriptive label to tell the '
        'screen reader what the image depicts. The label should convey '
        'the purpose or content of the image, not describe it literally '
        '(e.g. "Team celebrating a product launch" rather than "photo of '
        'people").\n\n'
        'For Image.network or Image.asset, you can also use the '
        'semanticLabel parameter directly. For decorative images that add '
        'no information, use ExcludeSemantics to hide them entirely.',
    exampleBuilder: () => Semantics(
      label: 'Mountain landscape at sunset with orange and purple sky',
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
        child: const Icon(Icons.landscape, size: 48, color: Colors.white70),
      ),
    ),
    badExampleBuilder: () => Container(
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
      child: const Icon(Icons.landscape, size: 48, color: Colors.white70),
    ),
    goodExampleCode: '''
// Good: Semantics label describes what the image depicts
// Screen reader announces: "Mountain landscape at sunset
//   with orange and purple sky"
Semantics(
  label: 'Mountain landscape at sunset with orange and purple sky',
  child: Image.asset('assets/images/sunset.jpg'),
)

// Also good: using the built-in semanticLabel parameter
Image.asset(
  'assets/images/sunset.jpg',
  semanticLabel: 'Mountain landscape at sunset',
)''',
    badExampleCode: '''
// Bad: no semantic label — screen reader says nothing useful
// Screen reader announces: "image" or nothing at all
Image.asset('assets/images/sunset.jpg')

// Also bad: label describes the element, not its content
Semantics(
  label: 'image',
  child: Image.asset('assets/images/sunset.jpg'),
)''',
    rationale:
        'WCAG guideline 1.1.1 requires that all non-text content has a '
        'text alternative that serves the equivalent purpose. For screen '
        'reader users, an unlabelled image is invisible — they have no '
        'way to know what it shows. Good image descriptions provide '
        'context that helps users understand the content, navigate the '
        'page, and participate in conversations about what is shown.',
  ),
];
