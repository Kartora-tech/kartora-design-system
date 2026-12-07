import 'package:flutter/material.dart';
import '../theme/kartora_theme.dart';

class KartoraCard extends StatelessWidget {
  const KartoraCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      decoration: BoxDecoration(
        color: color ?? t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      padding: padding,
      child: child,
    );
  }
}

enum TagTone { brand, warm, danger, neutral }

class StatusTag extends StatelessWidget {
  const StatusTag({super.key, required this.label, this.tone = TagTone.neutral});

  final String label;
  final TagTone tone;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg) = switch (tone) {
      TagTone.brand => (t.brandSoft, t.brand),
      TagTone.warm => (t.warmSoft, t.warm),
      TagTone.danger => (t.dangerSoft, t.danger),
      TagTone.neutral => (t.subtle, t.inkSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
