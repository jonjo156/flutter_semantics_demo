import 'package:flutter/material.dart';

class AccessibilityRule {
  final String id;
  final String title;
  final String summary;
  final String description;
  final Widget Function() exampleBuilder;
  final Widget Function() badExampleBuilder;
  final String goodExampleCode;
  final String badExampleCode;
  final String rationale;

  const AccessibilityRule({
    required this.id,
    required this.title,
    required this.summary,
    required this.description,
    required this.exampleBuilder,
    required this.badExampleBuilder,
    required this.goodExampleCode,
    required this.badExampleCode,
    required this.rationale,
  });
}
