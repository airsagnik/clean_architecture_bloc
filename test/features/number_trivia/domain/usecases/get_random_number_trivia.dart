
import 'package:clean_architecture/features/number_trivia/domain/entities/number_trivia.dart';

import 'package:clean_architecture/features/number_trivia/domain/usecases/get_random_number_trivia.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mockito/mockito.dart';

import 'get_concrete_number_trivia_test.mocks.dart';


void main() {

  final tNumberTrivia = NumberTrivia(number: 1, text: 'test');
  late final GetRandomNumberTrivia useCase;
  late final MockNumberTriviaRepository mockNumberTriviaRepository;
  setUp(() {
    mockNumberTriviaRepository = MockNumberTriviaRepository();
    useCase = GetRandomNumberTrivia(repository: mockNumberTriviaRepository);
  });

  test('should get the trivia from repository', () async {
    when(
      mockNumberTriviaRepository.getRandomNumberTrivia(),
    ).thenAnswer((_) async => Right(tNumberTrivia));
    // act
    final result = await useCase.execute();
    //assert
    expect(result, Right(tNumberTrivia));
    verify(mockNumberTriviaRepository.getRandomNumberTrivia());
    verifyNoMoreInteractions(mockNumberTriviaRepository);
  });
}
