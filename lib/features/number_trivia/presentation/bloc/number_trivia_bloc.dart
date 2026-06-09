import 'dart:async';

import 'package:clean_architecture/core/util/input_converter.dart';
import 'package:clean_architecture/features/number_trivia/domain/usecases/get_concrete_number_trivia.dart';
import 'package:clean_architecture/features/number_trivia/domain/usecases/get_random_number_trivia.dart';
import 'package:clean_architecture/features/number_trivia/presentation/bloc/number_trivia_event.dart';
import 'package:clean_architecture/features/number_trivia/presentation/bloc/number_trivia_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NumberTriviaBloc extends Bloc<NumberTriviaEvent, NumberTriviaState> {
  final GetConcreteNumberTrivia getConcreteNumberTrivia;
  final GetRandomNumberTrivia getRandomNumberTrivia;
  final InputConverter inputConverter;
  NumberTriviaBloc(
    super.initialState, {
    required this.getRandomNumberTrivia,
    required this.getConcreteNumberTrivia,
    required this.inputConverter,
  }) {
    on<GetTriviaForConcreteNumber>(_getTriviaForConcreteNumber);
    on<GetTriviaRandomNumber>(_getRandomNumberTrivia);
  }

  Future<void> _getTriviaForConcreteNumber(
    GetTriviaForConcreteNumber event,
    Emitter<NumberTriviaState> emit,
  ) async {
    final data = inputConverter.stringToUnsignedInteger(event.numberString);

    final state = await data.fold<Future<NumberTriviaState>>(
      (failure) async {
        return ErrorState(message: "Invalid input");
      },
      (success) async {
        emit(Loading());
        final k = await getConcreteNumberTrivia.execute(number: success);
        final data = k.fold<NumberTriviaState>(
          (failure) {
            return ErrorState(message: "Server failure");
          },
          (su) {
            return Loaded(numberTrivia: su);
          },
        );

        return data;
      },
    );

    emit(state);
  }

  FutureOr<void> _getRandomNumberTrivia(
    GetTriviaRandomNumber event,
    Emitter<NumberTriviaState> emit,
  ) async {
    emit(Loading());

    final data = await getRandomNumberTrivia.execute();

    final state = data.fold<NumberTriviaState>(
      (failure) {
        return ErrorState(message: "Server failure");
      },
      (su) {
        return Loaded(numberTrivia: su);
      },
    );

    emit(state);
  }
}
