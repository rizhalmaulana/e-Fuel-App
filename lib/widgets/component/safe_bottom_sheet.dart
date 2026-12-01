import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Container wrapper untuk modal bottom sheet agar konten dan tombol aksi
/// tidak terpotong oleh tombol navigasi bawaan Android (3-button / gesture bar)
/// maupun keyboard.
///
/// - Background [Material] tetap mengisi penuh hingga tepi bawah layar agar
///   tidak ada celah gelap transparan di bawah sheet.
/// - Konten di dalam mendapat ruang aman bawah dari [MediaQueryData.viewPadding]
///   saat keyboard tertutup, dan otomatis mengempis saat keyboard terbuka karena
///   sheet sudah terangkat oleh [MediaQueryData.viewInsets].
class SafeBottomSheetContainer extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final double topRadius;
  final EdgeInsetsGeometry contentPadding;
  final double? heightFactor;

  const SafeBottomSheetContainer({
    super.key,
    required this.child,
    this.backgroundColor = Colors.white,
    this.topRadius = 20,
    this.contentPadding = EdgeInsets.zero,
    this.heightFactor,
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final double keyboardInset = mq.viewInsets.bottom;
    final double systemBottomInset =
        math.max(mq.padding.bottom, mq.viewPadding.bottom);
    final double effectiveBottomSafe =
        math.max(0.0, systemBottomInset - keyboardInset);

    Widget content = Padding(
      padding: contentPadding,
      child: child,
    );

    if (effectiveBottomSafe > 0) {
      content = Padding(
        padding: EdgeInsets.only(bottom: effectiveBottomSafe),
        child: content,
      );
    }

    if (heightFactor != null) {
      final double availableHeight = math.max(
        180.0,
        mq.size.height - mq.viewPadding.top - keyboardInset,
      );
      final double targetHeight = math.min(
        mq.size.height * heightFactor! + effectiveBottomSafe,
        availableHeight,
      );
      content = SizedBox(
        height: targetHeight,
        child: content,
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(topRadius)),
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
    );
  }
}
