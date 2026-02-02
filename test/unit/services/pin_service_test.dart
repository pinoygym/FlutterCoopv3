import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bpaco_coop_one/features/auth/services/pin_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PinService pinService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    pinService = PinService();
  });

  group('PinService Tests', () {
    test('isPinSet should return false initially', () async {
      final isSet = await pinService.isPinSet();
      expect(isSet, isFalse);
    });

    test('savePin and isPinSet should work correctly', () async {
      await pinService.savePin('123456');
      final isSet = await pinService.isPinSet();
      expect(isSet, isTrue);
    });

    test('verifyPin should return true for correct PIN', () async {
      await pinService.savePin('123456');
      final isValid = await pinService.verifyPin('123456');
      expect(isValid, isTrue);
    });

    test('verifyPin should return false for incorrect PIN', () async {
      await pinService.savePin('123456');
      final isValid = await pinService.verifyPin('654321');
      expect(isValid, isFalse);
    });
  });
}
