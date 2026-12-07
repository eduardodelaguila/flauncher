import 'package:flauncher/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:transparent_image/transparent_image.dart';

void main() {
  testWidgets("shows the icon bytes when present", (tester) async {
    await tester.pumpWidget(MaterialApp(home: AppIcon(bytes: kTransparentImage, width: 50)));

    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.apps), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets("shows a fallback icon when there are no bytes", (tester) async {
    await tester.pumpWidget(MaterialApp(home: AppIcon(bytes: null, height: 48)));

    expect(find.byIcon(Icons.apps), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("decodes at the size on screen", (tester) async {
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: AppIcon(bytes: kTransparentImage, width: 50)));
    final byWidth = tester.widget<Image>(find.byType(Image)).image as ResizeImage;
    expect(byWidth.width, 100);
    expect(byWidth.height, isNull);

    await tester.pumpWidget(MaterialApp(home: AppIcon(bytes: kTransparentImage, height: 48)));
    final byHeight = tester.widget<Image>(find.byType(Image)).image as ResizeImage;
    expect(byHeight.width, isNull);
    expect(byHeight.height, 96);
  });
}
