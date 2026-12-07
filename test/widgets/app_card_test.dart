import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:transparent_image/transparent_image.dart';

import '../mocks.dart';
import '../mocks.mocks.dart';

void main() {
  testWidgets("decodes the banner close to the card width and keeps the provider across rebuilds", (tester) async {
    final app = fakeApp(banner: kTransparentImage, icon: kTransparentImage);

    await _pumpCard(tester, app);
    final provider = _imageProvider(tester) as ResizeImage;
    // 200 logical pixels wide, plus the focus zoom
    expect(provider.width, 210);

    await _pumpCard(tester, app);
    expect(_imageProvider(tester), same(provider));
  });

  testWidgets("decodes the icon of an app without banner at its size", (tester) async {
    await _pumpCard(tester, fakeApp(icon: kTransparentImage));

    final provider = _imageProvider(tester) as ResizeImage;
    expect(provider.width, lessThan(210));
  });

  testWidgets("shows a fallback when the app has neither banner nor icon", (tester) async {
    await _pumpCard(tester, fakeApp());

    expect(find.byIcon(Icons.apps), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

ImageProvider _imageProvider(WidgetTester tester) =>
    (tester.widget<Ink>(find.byType(Ink)).decoration as BoxDecoration).image!.image;

Future<void> _pumpCard(WidgetTester tester, app) async {
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ChangeNotifierProvider<AppsService>.value(
      value: MockAppsService(),
      child: MaterialApp(
        home: Center(
          child: SizedBox(
            width: 200,
            child: AppCard(category: fakeCategory(), application: app, onMove: (_) {}, onMoveEnd: () {}),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
