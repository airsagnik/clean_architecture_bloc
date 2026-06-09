import 'package:clean_architecture/core/util/input_converter.dart';
import 'package:clean_architecture/features/number_trivia/domain/entities/number_trivia.dart';
import 'package:clean_architecture/features/number_trivia/domain/usecases/get_concrete_number_trivia.dart';
import 'package:clean_architecture/features/number_trivia/domain/usecases/get_random_number_trivia.dart';
import 'package:clean_architecture/features/number_trivia/presentation/bloc/number_trivia_bloc.dart';
import 'package:clean_architecture/features/number_trivia/presentation/bloc/number_trivia_event.dart';
import 'package:clean_architecture/features/number_trivia/presentation/bloc/number_trivia_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'number_trivia_bloc_test.mocks.dart';

@GenerateMocks([GetConcreteNumberTrivia])
@GenerateMocks([GetRandomNumberTrivia])
@GenerateMocks([InputConverter])
@GenerateMocks([NumberTriviaBloc])
void main() {
  late NumberTriviaBloc numberTriviaBloc;
  late MockGetConcreteNumberTrivia mockGetConcreteNumberTrivia;
  late MockGetRandomNumberTrivia mockGetRandomNumberTrivia;
  late MockInputConverter mockInputConverter;

  setUp(() {
    mockGetRandomNumberTrivia = MockGetRandomNumberTrivia();
    mockGetConcreteNumberTrivia = MockGetConcreteNumberTrivia();
    mockInputConverter = MockInputConverter();
    numberTriviaBloc = NumberTriviaBloc(
      Empty(),
      getRandomNumberTrivia: mockGetRandomNumberTrivia,
      getConcreteNumberTrivia: mockGetConcreteNumberTrivia,
      inputConverter: mockInputConverter,
    );
  });

  test('initial state should be empty', () {
    expect(numberTriviaBloc.state, isA<Empty>());
  });

  group('getTriviaForConcreteNumber', () {
    final tNumber = "1";
    final tNumberParsed = 1;
    final tNumberTrivia = NumberTrivia(number: 1, text: 'test trivia');

    test(
      'should call the input converter to validate and convert the string to an unsigned integer',
      () async {
        when(
          mockInputConverter.stringToUnsignedInteger(tNumber),
        ).thenReturn(Right(tNumberParsed));

        numberTriviaBloc.add(GetTriviaForConcreteNumber(numberString: tNumber));
        await untilCalled(mockInputConverter.stringToUnsignedInteger(tNumber));
        verify(mockInputConverter.stringToUnsignedInteger(tNumber));
      },
    );

    test('should emit error when the input is invalid', () async {
      when(
        mockInputConverter.stringToUnsignedInteger(tNumber),
      ).thenReturn(Left(InvalidInputFailure()));

      when(
        mockGetConcreteNumberTrivia.execute(number: 1),
      ).thenAnswer((_) async => Future.value(Left(InvalidInputFailure())));

      numberTriviaBloc.add(GetTriviaForConcreteNumber(numberString: tNumber));
      expectLater(
        numberTriviaBloc.state,
        emitsInOrder([Empty(), ErrorState(message: "Invalid input")]),
      );
    });

    test('should get Data from concrete use case', () async {
      when(
        mockInputConverter.stringToUnsignedInteger(tNumber),
      ).thenReturn(Right(tNumberParsed));

      when(
        mockGetConcreteNumberTrivia.execute(number: 1),
      ).thenAnswer((_) async => Future.value(Right(tNumberTrivia)));

      numberTriviaBloc.add(GetTriviaForConcreteNumber(numberString: tNumber));
      await untilCalled(mockGetConcreteNumberTrivia.execute(number: 1));

      verify(mockGetConcreteNumberTrivia.execute(number: 1)).called(1);
    });
  });
}
