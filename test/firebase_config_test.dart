import 'package:flutter_test/flutter_test.dart';
import 'package:sareemart_delivery/core/firebase_config.dart';

void main() {
  test('delivery Firebase configuration targets Almujama project', () {
    expect(FirebaseConfig.projectId, 'almujama-9183f');
    expect(FirebaseConfig.messagingSenderId, '438913630817');
    expect(
      FirebaseConfig.effectiveAppId,
      '1:438913630817:android:c76d7f7d88f8b722686020',
    );
  });
}
