import 'dart:ui';
import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

class GlassSettingsScope extends InheritedWidget {
  final double blurStrength;

  const GlassSettingsScope({
    super.key,
    required this.blurStrength,
    required super.child,
  });

  static double blurOf(BuildContext context, double fallback) {
    final scope = context.dependOnInheritedWidgetOfExactType<GlassSettingsScope>();
    return scope?.blurStrength ?? fallback;
  }

  @override
  bool updateShouldNotify(covariant GlassSettingsScope oldWidget) =>
      oldWidget.blurStrength != blurStrength;
}

class LiquidGlassCard extends StatelessWidget {
  final KyyTheme theme;
  final bool glassEnabled;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double borderRadius;
  final VoidCallback? onTap;
  final Color? borderColorOverride;

  const LiquidGlassCard({
    super.key,
    required this.theme,
    required this.glassEnabled,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = EdgeInsets.zero,
    this.borderRadius = 20,
    this.onTap,
    this.borderColorOverride,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final isDark = theme.brightness == Brightness.dark;
    final fillOpacity = glassEnabled ? theme.glassOpacity : (isDark ? 0.88 : 0.90);
    final effectiveBlur = GlassSettingsScope.blurOf(context, theme.glassBlur).clamp(0.0, 32.0);
    final effectiveBorder = (borderColorOverride ?? theme.glassBorder)
        .withOpacity(glassEnabled ? 0.48 : 0.30);

    final innerContent = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: glassEnabled
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.glassTint.withOpacity((fillOpacity + 0.10).clamp(0.0, 0.92)),
                  theme.glassTint.withOpacity(fillOpacity.clamp(0.0, 0.85)),
                  theme.primary.withOpacity(isDark ? 0.06 : 0.04),
                ],
              )
            : null,
        color: glassEnabled ? null : theme.glassTint.withOpacity(fillOpacity),
        border: Border.all(color: effectiveBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.24 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );

    final wrapped = (glassEnabled && effectiveBlur > 0.5)
        ? ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: effectiveBlur, sigmaY: effectiveBlur),
              child: innerContent,
            ),
          )
        : innerContent;

    return Container(
      margin: margin,
      child: onTap == null
          ? wrapped
          : Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: radius,
                onTap: onTap,
                child: wrapped,
              ),
            ),
    );
  }
}

Future<T?> showLiquidGlassSheet<T>({
  required BuildContext context,
  required KyyTheme theme,
  required bool glassEnabled,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.45),
    builder: (ctx) {
      final bottom = MediaQuery.of(ctx).viewInsets.bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(10, 24, 10, bottom + 10),
        child: LiquidGlassCard(
          theme: theme,
          glassEnabled: glassEnabled,
          borderRadius: 26,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: theme.textSecondary.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                builder(ctx),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<T?> showLiquidGlassDialog<T>({
  required BuildContext context,
  required KyyTheme theme,
  required bool glassEnabled,
  required WidgetBuilder builder,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.50),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: LiquidGlassCard(
        theme: theme,
        glassEnabled: glassEnabled,
        borderRadius: 24,
        padding: const EdgeInsets.all(18),
        child: SingleChildScrollView(child: builder(ctx)),
      ),
    ),
  );
}

Future<T?> showLiquidGlassPicker<T>({
  required BuildContext context,
  required KyyTheme theme,
  required bool glassEnabled,
  required String title,
  required List<T> items,
  required String Function(T) labelBuilder,
  String Function(T)? subtitleBuilder,
  IconData Function(T)? iconBuilder,
  T? selectedValue,
}) {
  return showLiquidGlassSheet<T>(
    context: context,
    theme: theme,
    glassEnabled: glassEnabled,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: theme.textPrimary),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: items.length,
            itemBuilder: (_, i) {
              final item = items[i];
              final isSelected = item == selectedValue;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: LiquidGlassCard(
                  theme: theme,
                  glassEnabled: glassEnabled,
                  borderRadius: 14,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  borderColorOverride: isSelected ? theme.primary : null,
                  onTap: () => Navigator.pop(ctx, item),
                  child: Row(
                    children: [
                      if (iconBuilder != null) ...[
                        Icon(iconBuilder(item), color: isSelected ? theme.primary : theme.textSecondary, size: 20),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              labelBuilder(item),
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: theme.textPrimary,
                              ),
                            ),
                            if (subtitleBuilder != null)
                              Text(
                                subtitleBuilder(item),
                                style: TextStyle(fontSize: 12, color: theme.textSecondary),
                              ),
                          ],
                        ),
                      ),
                      if (isSelected) Icon(Icons.check_circle_rounded, color: theme.primary, size: 20),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class GlassSelectorField extends StatelessWidget {
  final KyyTheme theme;
  final bool glassEnabled;
  final String label;
  final String valueText;
  final IconData icon;
  final VoidCallback onTap;

  const GlassSelectorField({
    super.key,
    required this.theme,
    required this.glassEnabled,
    required this.label,
    required this.valueText,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      theme: theme,
      glassEnabled: glassEnabled,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: theme.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11, color: theme.textSecondary)),
                Text(
                  valueText,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: theme.textPrimary),
                ),
              ],
            ),
          ),
          Icon(Icons.expand_more_rounded, color: theme.textSecondary),
        ],
      ),
    );
  }
}
