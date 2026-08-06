import 'package:flutter/material.dart';

enum CalcButtonKind { digit, operator, function, accent }

class CalcButton extends StatelessWidget {
  const CalcButton({
    super.key,
    required this.label,
    required this.onTap,
    this.kind = CalcButtonKind.digit,
    this.flex = 1,
    this.fontSize = 24,
  });

  final String label;
  final VoidCallback onTap;
  final CalcButtonKind kind;
  final int flex;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Color bg;
    Color fg;
    switch (kind) {
      case CalcButtonKind.digit:
        bg = scheme.surfaceContainerHighest;
        fg = scheme.onSurface;
        break;
      case CalcButtonKind.operator:
        bg = scheme.primary;
        fg = scheme.onPrimary;
        break;
      case CalcButtonKind.function:
        bg = scheme.secondaryContainer;
        fg = scheme.onSecondaryContainer;
        break;
      case CalcButtonKind.accent:
        bg = scheme.tertiaryContainer;
        fg = scheme.onTertiaryContainer;
        break;
    }
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: SizedBox(
          height: 60,
          child: Material(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: fontSize,
                    color: fg,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
