import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Menghitung jarak aman bawah untuk tombol navigasi bawaan Android
/// (3-button / gesture bar) di Android 10–16 (termasuk edge-to-edge)
/// sambil mengempis otomatis saat keyboard terbuka.
double computeSafeNavBottomInset(BuildContext context) {
  final mq = MediaQuery.of(context);
  final double keyboardInset = mq.viewInsets.bottom;
  final double systemBottomInset =
      math.max(mq.padding.bottom, mq.viewPadding.bottom);
  return math.max(0.0, systemBottomInset - keyboardInset);
}

/// Container wrapper untuk modal bottom sheet agar konten dan tombol aksi
/// tidak terpotong oleh tombol navigasi bawaan Android (3-button / gesture bar)
/// maupun keyboard.
///
/// - Background [Material] tetap mengisi penuh hingga tepi bawah layar agar
///   tidak ada celah gelap transparan di bawah sheet.
/// - Struktur widget tree dipertahankan tetap stabil (tidak conditional wrap)
///   agar [TextField] di dalam sheet tidak kehilangan fokus / menutup keyboard
///   saat tinggi keyboard berubah.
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

    // Selalu gunakan satu widget Padding yang sama (jangan conditional wrap!)
    // agar subtree child (termasuk TextField & FocusNode) tidak pernah di-unmount
    // ketika keyboard mulai muncul dan effectiveBottomSafe turun ke 0.
    Widget content = Padding(
      padding: contentPadding.add(EdgeInsets.only(bottom: effectiveBottomSafe)),
      child: child,
    );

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

/// Wrapper standar untuk area tombol submit/aksi di bagian paling bawah layar.
///
/// Menjamin tombol selalu memiliki jarak aman minimal [minBottomGap] (default 24dp)
/// DI ATAS tombol navigasi bawaan Android (3-button / gesture bar) sehingga tidak
/// pernah menempel maupun terpotong oleh tombol sistem.
///
/// Catatan: tempatkan langsung di `Scaffold.bottomNavigationBar` atau di dalam
/// `Column` yang tidak dibungkus `SafeArea(bottom: true)` agar background bar
/// mengisi rapi hingga tepi bawah layar tanpa padding ganda.
class SafeBottomActionContainer extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final EdgeInsetsGeometry padding;
  final List<BoxShadow>? boxShadow;
  final Border? border;
  final double minBottomGap;

  const SafeBottomActionContainer({
    super.key,
    required this.child,
    this.backgroundColor = Colors.white,
    this.padding = const EdgeInsets.fromLTRB(20, 14, 20, 24),
    this.boxShadow,
    this.border,
    this.minBottomGap = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    final double effectiveNavBar = computeSafeNavBottomInset(context);
    final EdgeInsets resolved = padding.resolve(Directionality.of(context));
    final double bottomGap = math.max(resolved.bottom, minBottomGap);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        resolved.left,
        resolved.top,
        resolved.right,
        bottomGap + effectiveNavBar,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: border,
        boxShadow: boxShadow,
      ),
      child: child,
    );
  }
}
