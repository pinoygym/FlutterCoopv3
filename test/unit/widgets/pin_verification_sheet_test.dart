import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bpaco_coop_one/features/auth/presentation/widgets/pin_verification_sheet.dart';
import 'package:bpaco_coop_one/features/auth/services/biometric_service.dart';
import 'package:bpaco_coop_one/features/auth/services/pin_service.dart';
import 'package:bpaco_coop_one/providers/data_providers.dart';

class MockBiometricService extends Mock implements BiometricService {}

class MockPinService extends Mock implements PinService {}

void main() {
  late MockBiometricService mockBiometricService;
  late MockPinService mockPinService;

  setUp(() {
    mockBiometricService = MockBiometricService();
    mockPinService = MockPinService();

    // Default mocks
    when(
      () => mockBiometricService.isDeviceSupported(),
    ).thenAnswer((_) async => false);
  });

  Widget createWidgetUnderTest({VoidCallback? onSuccess}) {
    return ProviderScope(
      overrides: [
        biometricServiceProvider.overrideWithValue(mockBiometricService),
        pinServiceProvider.overrideWithValue(mockPinService),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: PinVerificationSheet(onSuccess: onSuccess ?? () {}),
        ),
      ),
    );
  }

  group('PinVerificationSheet', () {
    setUpWidgets(WidgetTester tester) {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('renders all keys', (tester) async {
      setUpWidgets(tester);
      await tester.pumpWidget(createWidgetUnderTest());

      for (int i = 0; i <= 9; i++) {
        expect(find.text(i.toString()), findsOneWidget);
      }
      expect(find.byIcon(Icons.backspace_outlined), findsOneWidget);
    });

    testWidgets('entering 6 digits calls verifyPin', (tester) async {
      setUpWidgets(tester);
      when(() => mockPinService.verifyPin(any())).thenAnswer((_) async => true);

      bool successCalled = false;
      await tester.pumpWidget(
        createWidgetUnderTest(onSuccess: () => successCalled = true),
      );

      // Enter 123456
      for (var digit in ['1', '2', '3', '4', '5', '6']) {
        await tester.tap(find.byKey(Key('key_$digit')));
        await tester.pump();
      }

      await tester.pump(
        const Duration(milliseconds: 500),
      ); // Wait for simulate delay
      verify(() => mockPinService.verifyPin('123456')).called(1);
      expect(successCalled, isTrue);
    });

    testWidgets('entering incorrect PIN shows error', (tester) async {
      setUpWidgets(tester);
      when(
        () => mockPinService.verifyPin(any()),
      ).thenAnswer((_) async => false);

      await tester.pumpWidget(createWidgetUnderTest());

      // Enter 111111
      for (int i = 0; i < 6; i++) {
        await tester.tap(find.byKey(const Key('key_1')));
        await tester.pump();
      }

      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Incorrect PIN'), findsOneWidget);
    });

    testWidgets('backspace removes digits', (tester) async {
      setUpWidgets(tester);
      await tester.pumpWidget(createWidgetUnderTest());

      await tester.tap(find.byKey(const Key('key_1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('key_2')));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.backspace_outlined));
      await tester.pump();

      when(() => mockPinService.verifyPin(any())).thenAnswer((_) async => true);

      for (var digit in ['3', '4', '5', '6', '7']) {
        await tester.tap(find.byKey(Key('key_$digit')));
        await tester.pump();
      }

      await tester.pump(const Duration(milliseconds: 500));
      verify(() => mockPinService.verifyPin('134567')).called(1);
    });

    testWidgets('shows biometric button if supported', (tester) async {
      setUpWidgets(tester);
      when(
        () => mockBiometricService.isDeviceSupported(),
      ).thenAnswer((_) async => true);
      // We also need to avoid immediate trigger or handle it
      when(
        () => mockBiometricService.authenticate(
          localizedReason: any(named: 'localizedReason'),
        ),
      ).thenAnswer((_) async => false);

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('Use Biometrics'), findsOneWidget);
    });
  });
}
