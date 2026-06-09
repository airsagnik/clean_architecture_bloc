import 'dart:convert';

import 'package:clean_architecture/features/number_trivia/data/models/number_trivia_model.dart';
import 'package:clean_architecture/features/number_trivia/domain/entities/number_trivia.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fixtures/fixture_reader.dart';

void main()
{
  final tNumberTriviaModel = NumberTriviaModel(number: 1, text: 'test');
  test("should be a subclass of Number trivia", ()async{
    expect(tNumberTriviaModel, isA<NumberTrivia>());
  });
  group("from json", () {
    test("should return a valid model when json number is integer", () async {
     final Map<String,dynamic> jsonMap = jsonDecode(fixture('trivia.json'));

     final result = NumberTriviaModel.fromJson(jsonMap);
     expect(result, tNumberTriviaModel);
    });

    test("should return a valid model when json number is a double", () async {
      final Map<String,dynamic> jsonMap = jsonDecode(fixture('trivia_double.json'));

      final result = NumberTriviaModel.fromJson(jsonMap);
      expect(result, tNumberTriviaModel);
    });
  });

  group("toJson", () {
    test('should return a JSON map containing the proper data', () async{

      final result = tNumberTriviaModel.toJson();

      final expectedJson = {
        "text" : "test",
        "number" : 1,
      };

      expect(result,expectedJson);

    });
  });
}