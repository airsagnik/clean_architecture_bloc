abstract class NumberTriviaEvent {}

class GetTriviaForConcreteNumber extends NumberTriviaEvent {
  String numberString;

  GetTriviaForConcreteNumber({required this.numberString});
}

class GetTriviaRandomNumber extends NumberTriviaEvent {}
