import 'package:emart_seller/const/const.dart';
import 'package:flutter/material.dart';

/// One number on the dashboard, counting up when it first appears so the
/// screen feels alive instead of printing a static figure.
class StatCard extends StatelessWidget {
  const StatCard({
    Key? key,
    required this.label,
    required this.value,
    this.icon,
    this.numericValue,
    this.suffix = '',
    this.color = const Color(0xFF3F3D9E),
    this.onTap,
  }) : super(key: key);

  final String label;
  final String value;

  /// When given, the card animates from 0 to this number.
  final num? numericValue;
  final IconData? icon;
  final String suffix;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [color, Color.lerp(color, Colors.black, 0.22)!],
          ),
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.28),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (icon != null)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius:
                          const BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Icon(icon, color: Colors.white, size: 16),
                  ),
                const Spacer(),
                // Only a card that opens something carries the arrow: an
                // arrow on a card that does nothing is a promise the tap
                // breaks.
                if (onTap != null)
                  Icon(Icons.arrow_outward_rounded,
                      color: Colors.white.withOpacity(0.92), size: 16),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                numericValue == null
                    ? Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                            begin: 0, end: numericValue!.toDouble()),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (context, animated, _) => Text(
                          '${animated.round()}$suffix',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A seven-bar column chart drawn by hand: no chart package, no dependency.
class MiniBarChart extends StatelessWidget {
  const MiniBarChart({
    Key? key,
    required this.values,
    required this.labels,
    this.height = 120,
    this.color = const Color(0xFF3F3D9E),
  }) : super(key: key);

  final List<double> values;
  final List<String> labels;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double peak = values.isEmpty
        ? 0
        : values.reduce((a, b) => a > b ? a : b);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        return SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(values.length, (i) {
              final double ratio =
                  peak <= 0 ? 0 : (values[i] / peak).clamp(0.0, 1.0);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        values[i].round().toString(),
                        style: const TextStyle(
                          fontSize: 10,
                          // Half-transparent black measured 3.4:1 on the card.
                          color: fontGrey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Flexible(
                        child: FractionallySizedBox(
                          heightFactor: (0.12 + ratio * 0.88) * progress,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  color,
                                  Color.lerp(color, Colors.white, 0.35)!,
                                ],
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                                bottom: Radius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Seven labels across a narrow phone: one line each,
                      // or the longest one wraps into the bar above it.
                      Text(
                        labels.length > i ? labels[i] : '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 9,
                          color: fontGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
