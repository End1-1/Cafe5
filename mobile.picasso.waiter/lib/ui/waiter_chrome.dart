import 'package:flutter/material.dart';
import 'package:picassowaiter/theme/app_lang.dart';
import 'package:picassowaiter/theme/ui_text.dart';
import 'package:picassowaiter/theme/waiter_colors.dart';

class WaiterMark extends StatelessWidget {
  final double size;
  const WaiterMark({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    final name = WaiterColors.brandName;
    final cut = name.length > 1 ? name.substring(0, name.length - 1) : name;
    final last = name.isEmpty ? '' : name.substring(name.length - 1);
    return Column(
      children: [
        CustomPaint(
          size: Size(size, size * 0.72),
          painter: _MarkPainter(),
        ),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: WaiterColors.ink,
              letterSpacing: -0.5,
            ),
            children: [
              TextSpan(text: cut),
              TextSpan(text: last, style: TextStyle(color: WaiterColors.primary)),
            ],
          ),
        ),
      ],
    );
  }
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = Paint()..color = WaiterColors.primaryDark;
    final green = Paint()..color = WaiterColors.primary;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.55, 0)
      ..lineTo(w * 0.78, 0)
      ..lineTo(w * 0.48, h)
      ..lineTo(w * 0.28, h)
      ..close();
    canvas.drawPath(path, dark);
    final smile = Path()
      ..moveTo(w * 0.18, h * 0.62)
      ..quadraticBezierTo(w * 0.34, h * 0.95, w * 0.52, h * 0.62)
      ..lineTo(w * 0.46, h * 0.55)
      ..quadraticBezierTo(w * 0.34, h * 0.78, w * 0.22, h * 0.55)
      ..close();
    canvas.drawPath(smile, green);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WaiterHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final VoidCallback? onMenu;
  final Widget? bottom;

  const WaiterHeader({
    super.key,
    required this.title,
    this.onBack,
    this.onMenu,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: WaiterColors.header),
      padding: EdgeInsets.fromLTRB(4, MediaQuery.paddingOf(context).top + 4, 4, bottom == null ? 14 : 8),
      child: Column(
        children: [
          Row(
            children: [
              if (onBack != null)
                IconButton(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                )
              else
                const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (onMenu != null)
                IconButton(
                  onPressed: onMenu,
                  icon: const Icon(Icons.menu, color: Colors.white),
                )
              else
                const SizedBox(width: 48),
            ],
          ),
          if (bottom != null) bottom!,
        ],
      ),
    );
  }
}

class WaiterPrimaryButton extends StatelessWidget {
  final String label;
  final String? caption;
  final VoidCallback? onPressed;

  const WaiterPrimaryButton({
    super.key,
    required this.label,
    this.caption,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            gradient: onPressed == null
                ? const LinearGradient(colors: [Color(0xFFB7C4BE), Color(0xFFB7C4BE)])
                : WaiterColors.button,
            borderRadius: BorderRadius.circular(16),
          ),
          child: SizedBox(
            height: caption == null ? 52 : 58,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (caption != null)
                    Text(
                      caption!,
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WaiterBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int>? onTap;

  const WaiterBottomNav({super.key, this.index = 0, this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.table_restaurant_outlined, UiText.t('Tables'), true),
      (Icons.restaurant_menu_outlined, UiText.t('Menu'), false),
      (Icons.receipt_long_outlined, UiText.t('Orders'), false),
      (Icons.more_horiz, UiText.t('More'), false),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE4EEE8))),
      ),
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: InkWell(
                onTap: items[i].$3 ? () => onTap?.call(i) : null,
                child: Opacity(
                  opacity: items[i].$3 ? 1 : 0.38,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[i].$1,
                        color: i == index ? WaiterColors.primary : const Color(0xFF7D8F88),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        items[i].$2,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                          color: i == index ? WaiterColors.primary : const Color(0xFF7D8F88),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LanguagePicker extends StatelessWidget {
  final VoidCallback? onChanged;
  const LanguagePicker({super.key, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLang.notifier,
      builder: (context, code, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              UiText.t('Language'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final c in AppLang.codes)
                  ChoiceChip(
                    label: Text(AppLang.nativeName(c)),
                    selected: code == c,
                    selectedColor: WaiterColors.mint,
                    onSelected: (_) {
                      AppLang.setCode(c);
                      onChanged?.call();
                    },
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class WaiterCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const WaiterCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: child,
    );
  }
}
