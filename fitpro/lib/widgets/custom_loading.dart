import 'package:flutter/material.dart';
import '../config/theme.dart';

class LoadingWidget extends StatelessWidget {
  final String? message;
  final bool fullscreen;
  final double indicatorSize;

  const LoadingWidget({
    Key? key,
    this.message,
    this.fullscreen = false,
    this.indicatorSize = 28,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final content = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: indicatorSize,
            height: indicatorSize,
            child: CircularProgressIndicator(
              strokeWidth: 2.6,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).primaryColor,
              ),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ],
      ),
    );

    if (!fullscreen) return content;

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(child: content),
    );
  }
}

class SkeletonLoader extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final EdgeInsetsGeometry? padding;

  const SkeletonLoader({
    Key? key,
    this.itemCount = 5,
    required this.itemBuilder,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: padding,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }
}

class ShimmerLoader extends StatefulWidget {
  final double height;
  final double? width;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const ShimmerLoader({
    Key? key,
    this.height = 100,
    this.width,
    this.borderRadius = AppRadius.md,
    this.margin,
  }) : super(key: key);

  @override
  State<ShimmerLoader> createState() => _ShimmerLoaderState();
}

class _ShimmerLoaderState extends State<ShimmerLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _slide = Tween<double>(begin: -1.6, end: 1.6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.65);
    final highlight = Theme.of(context).colorScheme.surface.withOpacity(0.95);

    return Container(
      margin: widget.margin,
      height: widget.height,
      width: widget.width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: _slide,
        builder: (context, _) {
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(_slide.value - 1, 0),
                end: Alignment(_slide.value + 1, 0),
                colors: [base, highlight, base],
                stops: const [0.2, 0.5, 0.8],
              ),
            ),
          );
        },
      ),
    );
  }
}

class PageSkeleton extends StatelessWidget {
  final int lines;
  final bool includeHeader;

  const PageSkeleton({
    Key? key,
    this.lines = 5,
    this.includeHeader = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        if (includeHeader) ...[
          const ShimmerLoader(height: 28, width: 180, borderRadius: 10),
          const SizedBox(height: 10),
          const ShimmerLoader(height: 16, width: 240, borderRadius: 8),
          const SizedBox(height: 20),
        ],
        ...List.generate(
          lines,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ShimmerLoader(
              height: 16,
              width: index.isEven ? double.infinity : 220,
              borderRadius: 8,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const ShimmerLoader(height: 120, borderRadius: 16),
      ],
    );
  }
}