export 'custom_button.dart';
export 'custom_card.dart';
export 'custom_input.dart';
export 'custom_loading.dart';
export 'custom_state.dart';
export 'badge.dart';
export 'bottom_nav_bar.dart';

import 'package:flutter/material.dart';
import '../config/theme.dart';

class CustomDivider extends StatelessWidget {
  final double height;
  final Color? color;
  final double thickness;

  const CustomDivider({
    Key? key,
    this.height = 1,
    this.color,
    this.thickness = 1,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height,
      color: color ?? Theme.of(context).dividerColor.withOpacity(0.7),
      thickness: thickness,
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onViewAll;
  final String actionLabel;

  const SectionHeader({
    Key? key,
    required this.title,
    this.subtitle,
    this.onViewAll,
    this.actionLabel = 'View All',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: titleStyle),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                ),
              ],
            ],
          ),
        ),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
      ],
    );
  }
}

class ProgressRing extends StatelessWidget {
  final double value;
  final double size;
  final String label;
  final Color? color;
  final double strokeWidth;
  final String? subLabel;
  final bool showPercent;

  const ProgressRing({
    Key? key,
    required this.value,
    this.size = 110,
    this.label = '',
    this.color,
    this.strokeWidth = 10,
    this.subLabel,
    this.showPercent = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0).toDouble();
    final progressColor = color ?? Theme.of(context).primaryColor;
    final bgColor = Theme.of(context).dividerColor.withOpacity(0.25);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: clamped,
              strokeWidth: strokeWidth,
              strokeCap: StrokeCap.round,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              backgroundColor: bgColor,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showPercent)
                Text(
                  '${(clamped * 100).round()}%',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              if (label.isNotEmpty) ...[
                if (showPercent) const SizedBox(height: 2),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
              if (subLabel != null) ...[
                const SizedBox(height: 2),
                Text(
                  subLabel!,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class QuickActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool compact;

  const QuickActionChip({
    Key? key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.backgroundColor,
    this.foregroundColor,
    this.compact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? Theme.of(context).primaryColor.withOpacity(0.08);
    final fg = foregroundColor ?? Theme.of(context).primaryColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 12,
            vertical: compact ? 8 : 10,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: fg.withOpacity(0.18),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: compact ? 16 : 18, color: fg),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HorizontalScrollList extends StatelessWidget {
  final List<Widget> items;
  final EdgeInsetsGeometry padding;
  final double itemSpacing;

  const HorizontalScrollList({
    Key? key,
    required this.items,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    this.itemSpacing = AppSpacing.md,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: List.generate(
          items.length,
          (index) => Padding(
            padding: EdgeInsets.only(
              right: index < items.length - 1 ? itemSpacing : 0,
            ),
            child: items[index],
          ),
        ),
      ),
    );
  }
}