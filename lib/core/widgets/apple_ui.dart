import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../features/tickets/domain/ticket.dart';
import '../theme/mudi_theme.dart';

const List<String> _esShortMonths = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

String formatSpanishShortDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = _esShortMonths[date.month - 1];
  return '$day $month ${date.year}';
}

Color statusColor(TicketStatus status) {
  return switch (status) {
    TicketStatus.borrador => MudiColors.textTertiary,
    TicketStatus.cotizado => MudiColors.lavender,
    TicketStatus.aprobado => MudiColors.teal,
    TicketStatus.enProceso => MudiColors.skyBlue,
    TicketStatus.cerrado => MudiColors.graphite,
  };
}

class ApplePressable extends StatefulWidget {
  const ApplePressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
    this.hoverScale = 1.0,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final double hoverScale;
  final BorderRadius? borderRadius;

  @override
  State<ApplePressable> createState() => _ApplePressableState();
}

class _ApplePressableState extends State<ApplePressable> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final scale = !enabled
        ? 1.0
        : _pressed
            ? widget.pressedScale
            : _hovered
                ? widget.hoverScale
                : 1.0;

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
      onExit: enabled
          ? (_) => setState(() {
                _hovered = false;
                _pressed = false;
              })
          : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

class AppleCard extends StatefulWidget {
  const AppleCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 20,
    this.onTap,
    this.color = MudiColors.surface,
    this.hoverLift = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color color;
  final bool hoverLift;

  @override
  State<AppleCard> createState() => _AppleCardState();
}

class _AppleCardState extends State<AppleCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null && widget.hoverLift;
    final borderRadius = BorderRadius.circular(widget.radius);

    final card = MouseRegion(
      onEnter: interactive ? (_) => setState(() => _hovered = true) : null,
      onExit: interactive ? (_) => setState(() => _hovered = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: borderRadius,
          border: Border.all(
            color: _hovered
                ? MudiColors.teal.withValues(alpha: 0.22)
                : MudiColors.hairline,
            width: 0.7,
          ),
          boxShadow: [
            BoxShadow(
              color: _hovered
                  ? const Color(0x14000000)
                  : MudiColors.shadowSoft,
              blurRadius: _hovered ? 26 : 18,
              offset: Offset(0, _hovered ? 10 : 6),
            ),
            const BoxShadow(
              color: MudiColors.shadowLight,
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: widget.child,
      ),
    );

    if (widget.onTap == null) return card;

    return ApplePressable(
      onTap: widget.onTap,
      pressedScale: 0.985,
      hoverScale: widget.hoverLift ? 1.006 : 1.0,
      borderRadius: borderRadius,
      child: card,
    );
  }
}

class AppleFadeSlideIn extends StatefulWidget {
  const AppleFadeSlideIn({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.durationMs = 320,
    this.offsetY = 14,
  });

  final Widget child;
  final int delayMs;
  final int durationMs;
  final double offsetY;

  @override
  State<AppleFadeSlideIn> createState() => _AppleFadeSlideInState();
}

class _AppleFadeSlideInState extends State<AppleFadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    final totalMs = widget.durationMs + widget.delayMs;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );
    final start = totalMs == 0 ? 0.0 : widget.delayMs / totalMs;
    _curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(start.clamp(0.0, 0.95), 1.0, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final t = _curve.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, widget.offsetY * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }
}

class AppleStatusPill extends StatelessWidget {
  const AppleStatusPill({
    super.key,
    required this.status,
    this.selected = false,
    this.showAsSelectable = false,
    this.onTap,
  });

  final TicketStatus status;
  final bool selected;
  final bool showAsSelectable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    final isSolid = showAsSelectable && selected;

    final pill = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.symmetric(
        horizontal: showAsSelectable ? 14 : 10,
        vertical: showAsSelectable ? 8 : 4,
      ),
      decoration: BoxDecoration(
        color: isSolid
            ? color
            : showAsSelectable
                ? MudiColors.fillSoft
                : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: isSolid ? MudiColors.white : color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontSize: showAsSelectable ? 12.5 : 11,
                  fontWeight: FontWeight.w600,
                  color: isSolid ? MudiColors.white : color,
                ),
          ),
        ],
      ),
    );

    if (onTap == null) return pill;
    return ApplePressable(
      onTap: onTap,
      pressedScale: 0.94,
      child: pill,
    );
  }
}

class AppleSegmentedFilter extends StatelessWidget {
  const AppleSegmentedFilter({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TicketStatus? selected;
  final ValueChanged<TicketStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = <TicketStatus?>[null, ...TicketStatus.values];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: MudiColors.segmentBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: options.map((status) {
            final isSelected = selected == status;
            final label = status == null ? 'Todos' : status.label;

            return ApplePressable(
              pressedScale: 0.96,
              onTap: () => onChanged(status),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? MudiColors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected
                      ? const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontSize: 12.5,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected
                            ? MudiColors.graphite
                            : MudiColors.textSecondary,
                      ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class AppleAnimatedCurrency extends StatelessWidget {
  const AppleAnimatedCurrency({
    super.key,
    required this.value,
    this.style,
  });

  final double value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'es_MX', symbol: '\$');

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return Text(
          currency.format(animatedValue),
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}

class ApplePillButton extends StatelessWidget {
  const ApplePillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = true,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final bgColor = primary
        ? (enabled ? MudiColors.teal : MudiColors.textTertiary)
        : MudiColors.surface;
    final fgColor = primary ? MudiColors.white : MudiColors.graphite;

    return ApplePressable(
      onTap: onPressed,
      pressedScale: 0.96,
      hoverScale: 1.02,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 15 : 20,
          vertical: compact ? 10 : 13,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(999),
          border: primary
              ? null
              : Border.all(color: MudiColors.hairline, width: 0.9),
          boxShadow: primary && enabled
              ? [
                  BoxShadow(
                    color: MudiColors.teal.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: MudiColors.shadowLight,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: compact ? 15 : 17, color: fgColor),
              const SizedBox(width: 7),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: compact ? 12.5 : 13.5,
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppleIconCircleButton extends StatefulWidget {
  const AppleIconCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color = MudiColors.textSecondary,
    this.hoverBg = MudiColors.fillSoft,
    this.size = 38,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color color;
  final Color hoverBg;
  final double size;

  @override
  State<AppleIconCircleButton> createState() => _AppleIconCircleButtonState();
}

class _AppleIconCircleButtonState extends State<AppleIconCircleButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
        onExit: enabled ? (_) => setState(() => _hovered = false) : null,
        child: ApplePressable(
          onTap: widget.onPressed,
          pressedScale: 0.90,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: _hovered
                  ? widget.hoverBg
                  : MudiColors.fillSoft.withValues(alpha: 0.65),
              shape: BoxShape.circle,
            ),
            child: Icon(
              widget.icon,
              size: 17,
              color: enabled
                  ? widget.color
                  : MudiColors.textTertiary.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}

PageRouteBuilder<T> applePageRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final slide = Tween<Offset>(
        begin: const Offset(0.06, 0),
        end: Offset.zero,
      ).animate(curved);

      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: slide,
          child: child,
        ),
      );
    },
  );
}

void showAppleToast(
  BuildContext context,
  String message, {
  IconData icon = CupertinoIcons.check_mark_circled_solid,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      content: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: MudiColors.teal, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    ),
  );
}
