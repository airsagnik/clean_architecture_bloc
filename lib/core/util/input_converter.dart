import 'package:clean_architecture/core/failure.dart';
import 'package:dartz/dartz.dart';

class InputConverter {
  Either<Failure, int> stringToUnsignedInteger(String str) {
    try {
      int k = int.parse(str);
      if (k < 0) {
        throw FormatException();
      }
      return Right(k);
    } on FormatException catch (error) {
      throw Left(InvalidInputFailure());
    }
  }
}

class InvalidInputFailure extends Failure {
  @override
  List<Object?> get props => [];
}
