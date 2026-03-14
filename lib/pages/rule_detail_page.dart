import 'package:flutter/material.dart';
import '../models/accessibility_rule.dart';

class RuleDetailPage extends StatelessWidget {
  final AccessibilityRule rule;

  const RuleDetailPage({super.key, required this.rule});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rule Detail'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rule.title, style: textTheme.headlineSmall),
                const SizedBox(height: 16),
                Text(rule.description, style: textTheme.bodyLarge),
                const SizedBox(height: 32),
                _SectionHeader(title: 'Good Example', color: Colors.green),
                const SizedBox(height: 12),
                _ExamplePanel(
                  widgetBuilder: rule.exampleBuilder,
                  code: rule.goodExampleCode,
                  borderColor: Colors.green,
                  colorScheme: colorScheme,
                ),
                const SizedBox(height: 24),
                _SectionHeader(title: 'Bad Example', color: Colors.red),
                const SizedBox(height: 12),
                _ExamplePanel(
                  widgetBuilder: rule.badExampleBuilder,
                  code: rule.badExampleCode,
                  borderColor: Colors.red,
                  colorScheme: colorScheme,
                ),
                const SizedBox(height: 32),
                _SectionHeader(
                  title: 'Why This Matters',
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(rule.rationale, style: textTheme.bodyMedium),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color color;

  const _SectionHeader({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _ExamplePanel extends StatelessWidget {
  final Widget Function() widgetBuilder;
  final String code;
  final Color borderColor;
  final ColorScheme colorScheme;

  const _ExamplePanel({
    required this.widgetBuilder,
    required this.code,
    required this.borderColor,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: borderColor.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(11),
              ),
            ),
            child: Center(child: widgetBuilder()),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(11),
              ),
            ),
            child: SelectableText(
              code,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
