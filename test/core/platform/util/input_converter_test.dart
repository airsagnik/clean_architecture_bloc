import 'package:clean_architecture/core/util/input_converter.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InputConverter inputConverter;
  setUp(() {
    inputConverter = InputConverter();
  });

  group('stringToUnsignedInt', () {
    test(
      'should return an integer when string represents an unsigned integer',
      () {
        final str = "123";

        final result = inputConverter.stringToUnsignedInteger(str);
        expect(result, Right(123));
      },
    );

    test('should return an failure when string is not integer', () {
      final str = "abc";

      expect(
        () => inputConverter.stringToUnsignedInteger(str),
        throwsA(TypeMatcher<Left<InvalidInputFailure,dynamic>>()),
      );

    });

    test('should return an failure when string is negative', () {
      final str = "-123";

      expect(
            () => inputConverter.stringToUnsignedInteger(str),
        throwsA(TypeMatcher<Left<InvalidInputFailure,dynamic>>()),
      );

    });
  });
}
