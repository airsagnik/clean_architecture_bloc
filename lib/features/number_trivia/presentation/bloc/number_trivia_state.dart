import 'package:clean_architecture/features/number_trivia/domain/entities/number_trivia.dart';

abstract class NumberTriviaState {}

class Empty extends NumberTriviaState {}

class Loading extends NumberTriviaState {}

class Loaded extends NumberTriviaState {
  final NumberTrivia numberTrivia;

  Loaded({required this.numberTrivia});
}

class ErrorState extends NumberTriviaState
{
  final String message;
  ErrorState({required this.message});
}