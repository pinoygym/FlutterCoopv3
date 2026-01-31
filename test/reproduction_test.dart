import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Minimal classes
abstract class MyBuilder {
  MyFilter insert(dynamic data);
}

abstract class MyFilter implements Future<List<Map<String, dynamic>>> {
  // Pure interface
}

// Mocks
class MockBuilder extends Mock implements MyBuilder {}

class MockFilter extends Mock implements MyFilter {
  @override
  Future<R> then<R>(
    FutureOr<R> Function(List<Map<String, dynamic>> value) onValue, {
    Function? onError,
  }) {
    // Manual implementation
    final result = onValue([
      {'id': 1},
    ]);
    return Future.value(result);
  }
}

void main() {
  late MockBuilder builder;
  late MockFilter filter;

  setUp(() {
    builder = MockBuilder();
    filter = MockFilter();

    // Setup insert to return filter
    when(() => builder.insert(any())).thenReturn(filter);

    // Setup filter future behavior - NOT NEEDED AS MANUAL IMPLEMENTATION USED
    /*
    when(() => filter.then(any())).thenAnswer((invocation) {
      final callback = invocation.positionalArguments[0];
      return Future.value(callback([{'id': 1}]));
    });
    */
  });

  test('minimal repro', () async {
    print('DEBUG: Test starting');

    final data = {'a': 1};

    // Simulate what code does
    print('DEBUG: Calling insert');
    await builder.insert(data);
    print('DEBUG: Await done');

    verify(() => builder.insert(any())).called(1);
    print('DEBUG: Verify done');
  });
}
