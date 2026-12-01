import 'package:e_fuel/widgets/component/safe_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void setTestScreenSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetPadding();
      tester.view.resetViewPadding();
      tester.view.resetViewInsets();
    });
  }

  group('SafeBottomSheetContainer', () {
    testWidgets(
      'keeps bottom action button above Android 3-button nav bar while Material reaches screen bottom',
      (tester) async {
        const Size screenSize = Size(390, 844);
        const double navBarHeight = 48.0;
        setTestScreenSize(tester, screenSize);

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                size: screenSize,
                // Simulasi ModalBottomSheet yang mengonsumsi padding.bottom menjadi 0
                // tetapi viewPadding.bottom tetap menyimpan tinggi tombol navigasi Android.
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.only(top: 32, bottom: navBarHeight),
                viewInsets: EdgeInsets.zero,
              ),
              child: Scaffold(
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeBottomSheetContainer(
                    topRadius: 20,
                    contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                    child: SizedBox(
                      key: const Key('apply_btn'),
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {},
                        child: const Text('Terapkan Filter'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        final Rect materialRect = tester.getRect(
          find
              .descendant(
                of: find.byType(SafeBottomSheetContainer),
                matching: find.byType(Material),
              )
              .first,
        );
        final Rect buttonRect =
            tester.getRect(find.byKey(const Key('apply_btn')));

        // Background putih sheet menyentuh tepi bawah layar (tidak ada celah gelap)
        expect(materialRect.bottom, closeTo(screenSize.height, 0.01));
        // Tombol aksi berada bersih di atas 48dp tombol navigasi Android + 24dp padding konten
        expect(
          buttonRect.bottom,
          closeTo(screenSize.height - navBarHeight - 24.0, 0.01),
        );
      },
    );

    testWidgets(
      'lifts above keyboard without adding extra nav-bar dead gap when keyboard is open',
      (tester) async {
        const Size screenSize = Size(390, 844);
        const double navBarHeight = 48.0;
        const double keyboardHeight = 280.0;
        setTestScreenSize(tester, screenSize);

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                size: screenSize,
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.only(top: 32, bottom: navBarHeight),
                viewInsets: EdgeInsets.only(bottom: keyboardHeight),
              ),
              child: Scaffold(
                resizeToAvoidBottomInset: false,
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeBottomSheetContainer(
                    topRadius: 20,
                    contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                    child: SizedBox(
                      key: const Key('apply_btn'),
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {},
                        child: const Text('Terapkan Filter'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        final Rect materialRect = tester.getRect(
          find
              .descendant(
                of: find.byType(SafeBottomSheetContainer),
                matching: find.byType(Material),
              )
              .first,
        );
        final Rect buttonRect =
            tester.getRect(find.byKey(const Key('apply_btn')));

        expect(
          materialRect.bottom,
          closeTo(screenSize.height - keyboardHeight, 0.01),
        );
        // Hanya 24dp contentPadding di atas keyboard (tanpa tambahan 48dp nav bar)
        expect(buttonRect.bottom, closeTo(materialRect.bottom - 24.0, 0.01));
      },
    );

    testWidgets(
      'heightFactor sheet fits cleanly between status bar and keyboard without overflow',
      (tester) async {
        const Size screenSize = Size(390, 720);
        const double statusBarHeight = 32.0;
        const double navBarHeight = 48.0;
        const double keyboardHeight = 300.0;
        setTestScreenSize(tester, screenSize);

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                size: screenSize,
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.only(
                  top: statusBarHeight,
                  bottom: navBarHeight,
                ),
                viewInsets: EdgeInsets.only(bottom: keyboardHeight),
              ),
              child: Scaffold(
                resizeToAvoidBottomInset: false,
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeBottomSheetContainer(
                    heightFactor: 0.78,
                    contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Column(
                      children: [
                        const Text('Header'),
                        Expanded(
                          child: ListView.builder(
                            itemCount: 20,
                            itemBuilder: (_, i) =>
                                ListTile(title: Text('Item $i')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final Rect materialRect = tester.getRect(
          find
              .descendant(
                of: find.byType(SafeBottomSheetContainer),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(materialRect.top, greaterThanOrEqualTo(statusBarHeight - 0.01));
        expect(
          materialRect.bottom,
          closeTo(screenSize.height - keyboardHeight, 0.01),
        );
      },
    );

    testWidgets(
      'works inside real showModalBottomSheet with Android 3-button nav bar',
      (tester) async {
        const Size screenSize = Size(390, 844);
        const double navBarHeight = 48.0;
        setTestScreenSize(tester, screenSize);
        tester.view.padding = const FakeViewPadding(top: 32, bottom: navBarHeight);
        tester.view.viewPadding =
            const FakeViewPadding(top: 32, bottom: navBarHeight);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (ctx) => Center(
                  child: ElevatedButton(
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: ctx,
                        isScrollControlled: true,
                        useSafeArea: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => SafeBottomSheetContainer(
                          topRadius: 20,
                          contentPadding:
                              const EdgeInsets.fromLTRB(24, 24, 24, 24),
                          child: SizedBox(
                            key: const Key('modal_btn'),
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () {},
                              child: const Text('Terapkan Filter'),
                            ),
                          ),
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final Rect materialRect = tester.getRect(
          find
              .descendant(
                of: find.byType(SafeBottomSheetContainer),
                matching: find.byType(Material),
              )
              .first,
        );
        final Rect buttonRect =
            tester.getRect(find.byKey(const Key('modal_btn')));

        expect(materialRect.bottom, closeTo(screenSize.height, 0.01));
        expect(
          buttonRect.bottom,
          lessThanOrEqualTo(screenSize.height - navBarHeight - 24.0 + 0.01),
        );
      },
    );
  });
}
