import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moodmates/main.dart';

void main() {
  testWidgets('keeps app content portrait inside a landscape window',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 400);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Size? childMediaSize;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(800, 400)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: PortraitAppFrame(
            child: Builder(
              builder: (context) {
                childMediaSize = MediaQuery.sizeOf(context);
                return const SizedBox.expand(
                  key: Key('portrait-child'),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(childMediaSize, const Size(360, 640));
    expect(
      tester.getSize(find.byKey(const Key('portrait-app-frame-viewport'))),
      const Size(225, 400),
    );
    expect(tester.getSize(find.byKey(const Key('portrait-child'))),
        const Size(360, 640));
  });

  testWidgets('scales the portrait app down on a small landscape phone',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(480, 320);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Size? childMediaSize;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(480, 320)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: PortraitAppFrame(
            child: Builder(
              builder: (context) {
                childMediaSize = MediaQuery.sizeOf(context);
                return const SizedBox.expand(
                  key: Key('portrait-child'),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(childMediaSize, const Size(360, 640));
    expect(
      tester.getSize(find.byKey(const Key('portrait-app-frame-viewport'))),
      const Size(180, 320),
    );
    expect(tester.getSize(find.byKey(const Key('portrait-child'))),
        const Size(360, 640));
  });

  testWidgets('leaves app content unchanged inside a portrait window',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Size? childMediaSize;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(400, 800)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: PortraitAppFrame(
            child: Builder(
              builder: (context) {
                childMediaSize = MediaQuery.sizeOf(context);
                return const SizedBox.expand(
                  key: Key('portrait-child'),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(childMediaSize, const Size(400, 800));
    expect(tester.getSize(find.byKey(const Key('portrait-child'))),
        const Size(400, 800));
  });
}
