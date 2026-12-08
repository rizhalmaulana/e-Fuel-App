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

    testWidgets(
      'preserves TextField focus when keyboard animates past system nav bar inset (no auto-close bug)',
      (tester) async {
        const Size screenSize = Size(390, 844);
        const double navBarHeight = 48.0;
        setTestScreenSize(tester, screenSize);

        final controller = TextEditingController();
        final focusNode = FocusNode();
        addTearDown(() {
          controller.dispose();
          focusNode.dispose();
        });

        Widget buildSheet(double keyboardInset) {
          return MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: screenSize,
                padding: EdgeInsets.zero,
                viewPadding:
                    const EdgeInsets.only(top: 32, bottom: navBarHeight),
                viewInsets: EdgeInsets.only(bottom: keyboardInset),
              ),
              child: Scaffold(
                resizeToAvoidBottomInset: false,
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeBottomSheetContainer(
                    heightFactor: 0.78,
                    contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: Column(
                      children: [
                        TextField(
                          key: const Key('unit_search_field'),
                          controller: controller,
                          focusNode: focusNode,
                          decoration: const InputDecoration(
                            hintText: 'Cari Nama Unit / No IO / Plat...',
                          ),
                        ),
                        const Expanded(child: SizedBox()),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        // 1. Buka sheet dengan keyboard tertutup (effectiveBottomSafe == 48 > 0)
        await tester.pumpWidget(buildSheet(0.0));
        await tester.tap(find.byKey(const Key('unit_search_field')));
        await tester.pump();
        expect(focusNode.hasFocus, isTrue);

        // 2. Simulasi keyboard naik melewati 48dp nav bar (effectiveBottomSafe: 48 -> 24 -> 0)
        await tester.pumpWidget(buildSheet(24.0));
        expect(focusNode.hasFocus, isTrue);

        await tester.pumpWidget(buildSheet(48.0));
        expect(focusNode.hasFocus, isTrue);

        await tester.pumpWidget(buildSheet(300.0));
        expect(focusNode.hasFocus, isTrue);

        // 3. Pastikan input teks tetap berjalan mulus tanpa fokus hilang
        await tester.enterText(
            find.byKey(const Key('unit_search_field')), 'E031KRD');
        await tester.pump();
        expect(controller.text, 'E031KRD');
        expect(focusNode.hasFocus, isTrue);
      },
    );
  });

  group('SafeBottomActionContainer', () {
    testWidgets(
      'keeps bottom submit button at least 24dp above Android 3-button nav bar while background reaches bottom',
      (tester) async {
        const Size screenSize = Size(390, 844);
        const double navBarHeight = 48.0;
        setTestScreenSize(tester, screenSize);

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                size: screenSize,
                padding: EdgeInsets.only(top: 32, bottom: navBarHeight),
                viewPadding: EdgeInsets.only(top: 32, bottom: navBarHeight),
                viewInsets: EdgeInsets.zero,
              ),
              child: Scaffold(
                body: const Center(child: Text('Form')),
                bottomNavigationBar: SafeBottomActionContainer(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: SizedBox(
                    key: const Key('submit_btn'),
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {},
                      child: const Text('Submit'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        final Rect barRect =
            tester.getRect(find.byType(SafeBottomActionContainer));
        final Rect buttonRect =
            tester.getRect(find.byKey(const Key('submit_btn')));

        expect(barRect.bottom, closeTo(screenSize.height, 0.01));
        // Walau padding.bottom diset 16, minBottomGap=24 menjamin minimal 24dp di atas 48dp nav bar
        expect(
          buttonRect.bottom,
          closeTo(screenSize.height - navBarHeight - 24.0, 0.01),
        );
      },
    );

    testWidgets(
      'collapses nav bar inset when keyboard opens so submit bar has no dead double gap',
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
                padding: EdgeInsets.only(top: 32, bottom: 0),
                viewPadding: EdgeInsets.only(top: 32, bottom: navBarHeight),
                viewInsets: EdgeInsets.only(bottom: keyboardHeight),
              ),
              child: Scaffold(
                body: const Center(child: Text('Form')),
                bottomNavigationBar: SafeBottomActionContainer(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  child: SizedBox(
                    key: const Key('submit_btn'),
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {},
                      child: const Text('Submit'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        final Rect barRect =
            tester.getRect(find.byType(SafeBottomActionContainer));
        final Rect buttonRect =
            tester.getRect(find.byKey(const Key('submit_btn')));

        expect(barRect.bottom, closeTo(screenSize.height, 0.01));
        // Keyboard menutupi nav bar, jadi hanya ada 24dp bottomGap (bukan 24 + 48)
        expect(buttonRect.bottom, closeTo(barRect.bottom - 24.0, 0.01));
      },
    );
  });
}
