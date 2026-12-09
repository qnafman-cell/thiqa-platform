import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thiqa/features/authentication/presentation/screens/splash_screen.dart';

void main() {
  testWidgets('shows the existing splash image without cropping',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.fit, BoxFit.contain);
    expect(
      (image.image as AssetImage).assetName,
      'assets/splash/thiqa_splash.png',
    );
  });
}
