import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:bpaco_coop_one/features/auth/presentation/screens/login_screen.dart';
import 'package:bpaco_coop_one/data/repositories/auth_repository.dart';
import 'package:bpaco_coop_one/providers/data_providers.dart';
import 'package:bpaco_coop_one/features/auth/presentation/widgets/auth_button.dart';
import 'package:bpaco_coop_one/features/auth/presentation/widgets/auth_text_field.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
  });

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(mockAuthRepository)],
      child: const MaterialApp(home: LoginScreen()),
    );
  }

  group('LoginScreen', () {
    testWidgets('renders correctly', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createWidgetUnderTest());
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(
        find.byType(AuthTextField),
        findsNWidgets(2),
      ); // Email and Password
      expect(find.byType(AuthButton), findsOneWidget);
    });

    testWidgets('shows validation errors for empty fields', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createWidgetUnderTest());

      // Tap sign in without entering data
      await tester.tap(find.text('Sign In'));
      await tester.pump();

      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('calls signIn on successful validation', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      when(
        () => mockAuthRepository.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(
        find.ancestor(
          of: find.text('Email'),
          matching: find.byType(TextFormField),
        ),
        'test@example.com',
      );
      await tester.enterText(
        find.ancestor(
          of: find.text('Password'),
          matching: find.byType(TextFormField),
        ),
        'password123',
      );

      await tester.tap(find.text('Sign In'));
      await tester.pump(); // Start animation/async

      verify(
        () => mockAuthRepository.signIn(
          email: 'test@example.com',
          password: 'password123',
        ),
      ).called(1);
    });

    testWidgets('shows error snackbar on AuthException', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      when(
        () => mockAuthRepository.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const AuthException('Login failed'));

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(
        find.ancestor(
          of: find.text('Email'),
          matching: find.byType(TextFormField),
        ),
        'test@example.com',
      );
      await tester.enterText(
        find.ancestor(
          of: find.text('Password'),
          matching: find.byType(TextFormField),
        ),
        'wrongpass',
      );

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Login failed'), findsOneWidget);
    });

    testWidgets('shows generic error snackbar on other Exception', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      when(
        () => mockAuthRepository.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(Exception('Unknown error'));

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(
        find.ancestor(
          of: find.text('Email'),
          matching: find.byType(TextFormField),
        ),
        'test@example.com',
      );
      await tester.enterText(
        find.ancestor(
          of: find.text('Password'),
          matching: find.byType(TextFormField),
        ),
        'password',
      );

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('An unexpected error occurred'),
        findsOneWidget,
      );
    });
  });
}
