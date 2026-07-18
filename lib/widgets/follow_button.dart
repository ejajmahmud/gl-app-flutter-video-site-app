import 'package:flutter/material.dart';

class FollowButton extends StatefulWidget {
  final bool isFollowed;
  final VoidCallback? onFollow;
  final VoidCallback? onUnfollow;
  final double? width;
  final double? height;

  const FollowButton({
    super.key,
    required this.isFollowed,
    this.onFollow,
    this.onUnfollow,
    this.width,
    this.height,
  });

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });

    await _controller.forward();
    await _controller.reverse();

    if (widget.isFollowed) {
      widget.onUnfollow?.call();
    } else {
      widget.onFollow?.call();
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: SizedBox(
        width: widget.width,
        height: widget.height ?? 36,
        child: ElevatedButton(
          onPressed: _isLoading ? null : _handleTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.isFollowed
                ? Theme.of(context).colorScheme.surfaceContainerHighest
                : Theme.of(context).colorScheme.primary,
            foregroundColor: widget.isFollowed
                ? Theme.of(context).colorScheme.onSurface
                : Theme.of(context).colorScheme.onPrimary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: widget.isFollowed
                  ? BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    )
                  : BorderSide.none,
            ),
          ),
          child: _isLoading
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: widget.isFollowed
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context).colorScheme.onPrimary,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.isFollowed) ...[
                      Icon(
                        Icons.check,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      widget.isFollowed ? '已关注' : '关注',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const AnimatedBuilder({
    super.key,
    required super.listenable,
    required this.builder,
    this.child,
  }) : super();

  Animation<double> get _animation => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}
