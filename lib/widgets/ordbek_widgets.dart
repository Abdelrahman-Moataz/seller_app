import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/theme/ordbek.dart';

/// The pieces every seller screen is built from: skeletons while the shop
/// answers, a card that dips under the finger, an empty state that says
/// something in Arabic, and a bar that confirms what the seller just did.

class Skeleton extends StatefulWidget {
  const Skeleton({Key? key, required this.child}) : super(key: key);
  final Widget child;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: widget.child,
    );
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    Key? key,
    this.width,
    this.height = 14,
    this.radius = 10,
  }) : super(key: key);

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE6EAEA),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// A row that looks like a product or an order while it is still loading.
class RowSkeleton extends StatelessWidget {
  const RowSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: whiteColor,
          borderRadius: Ordbek.cardRadius,
        ),
        child: Row(
          children: [
            const SkeletonBox(width: 64, height: 64, radius: 14),
            12.widthBox,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SkeletonBox(width: 150, height: 12),
                  SizedBox(height: 8),
                  SkeletonBox(width: 90, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A list of skeletons, so a loading screen keeps the shape of what is coming.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({Key? key, this.rows = 5}) : super(key: key);
  final int rows;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rows,
      itemBuilder: (_, __) => const RowSkeleton(),
    );
  }
}

/// A card that dips a little while a finger is on it.
class PressCard extends StatefulWidget {
  const PressCard({
    Key? key,
    required this.child,
    this.onTap,
    this.color = whiteColor,
    this.padding = const EdgeInsets.all(12),
  }) : super(key: key);

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final EdgeInsets padding;

  @override
  State<PressCard> createState() => _PressCardState();
}

class _PressCardState extends State<PressCard> {
  bool _down = false;

  void _set(bool value) {
    if (_down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _down ? 0.97 : 1,
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOut,
      child: Material(
        color: widget.color,
        borderRadius: Ordbek.cardRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => _set(true),
          onTapUp: (_) => _set(false),
          onTapCancel: () => _set(false),
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ),
    );
  }
}

/// One style for "there is nothing here yet", in Arabic, with a way forward.
class EmptyState extends StatelessWidget {
  const EmptyState({
    Key? key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  }) : super(key: key);

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: brandSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: brandColor, size: 30),
            ),
            14.heightBox,
            Text(title, textAlign: TextAlign.center, style: Ordbek.title),
            if (subtitle != null) ...[
              6.heightBox,
              Text(subtitle!,
                  textAlign: TextAlign.center, style: Ordbek.caption),
            ],
            if (actionLabel != null) ...[
              16.heightBox,
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The one action on a form. It answers the tap, says what happened, then goes
/// back to inviting the next one.
class ConfirmBar extends StatefulWidget {
  const ConfirmBar({
    Key? key,
    required this.label,
    required this.onPress,
    this.doneLabel,
  }) : super(key: key);

  final String label;
  final String? doneLabel;
  final Future<void> Function() onPress;

  @override
  State<ConfirmBar> createState() => _ConfirmBarState();
}

class _ConfirmBarState extends State<ConfirmBar> {
  bool _done = false;
  bool _busy = false;

  Future<void> _press() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onPress();
      if (!mounted) return;
      setState(() => _done = true);
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (mounted) setState(() => _done = false);
    } catch (error) {
      if (mounted) {
        VxToast.show(context, msg: tr('Could not save'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: whiteColor,
        boxShadow: [
          BoxShadow(
            color: const Color(0x14000000),
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _done ? brandDark : brandColor,
                shape:
                    RoundedRectangleBorder(borderRadius: Ordbek.pillRadius),
              ),
              onPressed: _busy ? null : _press,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                transitionBuilder: (Widget child, Animation<double> a) =>
                    ScaleTransition(
                  scale: Tween<double>(begin: 0.8, end: 1).animate(
                    CurvedAnimation(parent: a, curve: Curves.easeOutBack),
                  ),
                  child: FadeTransition(opacity: a, child: child),
                ),
                child: _done
                    ? Row(
                        key: const ValueKey<String>('done'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              color: whiteColor, size: 20),
                          8.widthBox,
                          Text(
                            widget.doneLabel ?? tr('Saved'),
                            style: const TextStyle(
                              fontFamily: Ordbek.font,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: whiteColor,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        widget.label,
                        key: const ValueKey<String>('idle'),
                        style: const TextStyle(
                          fontFamily: Ordbek.font,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: whiteColor,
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
