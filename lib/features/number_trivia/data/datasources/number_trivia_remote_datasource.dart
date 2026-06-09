import 'dart:convert';

import 'package:clean_architecture/core/error/exceptions.dart';
import 'package:clean_architecture/features/number_trivia/data/models/number_trivia_model.dart';
import 'package:http/http.dart' as http;

abstract class NumberTriviaRemoteDataSource {
  Future<NumberTriviaModel> getConcreteNumberTrivia(int number);
  Future<NumberTriviaModel> getRandomNumberTrivia();
}

class NumberTriviaRemoteDatasourceImpl implements NumberTriviaRemoteDataSource {
  final http.Client client;
  final Uri uri = Uri.parse('http://numbersapi/1');
  final Uri uriRandom = Uri.parse('http://numbersapi/random');
  final Map<String, String> headers = {'Content-Type': "application/json"};
  NumberTriviaRemoteDatasourceImpl({required this.client});

  @override
  Future<NumberTriviaModel> getConcreteNumberTrivia(int number) async {
    final  k =  createStream();
    k.listen((d){
      print(d);

    });
    final response = await client.get(uri, headers: headers);

    if (response.statusCode == 200) {
      return NumberTriviaModel.fromJson(json.decode(response.body));
    } else {
      throw ServerException();
    }
  }

  Stream<int> createStream() async*
  {
    for(int i=1;i<=10;i++)
      {
        yield i;
      }

  }

  @override
  Future<NumberTriviaModel> getRandomNumberTrivia() async {
    final response = await client.get(uriRandom, headers: headers);

    if (response.statusCode == 200) {
      return NumberTriviaModel.fromJson(json.decode(response.body));
    } else {
      throw ServerException();
    }
  }
}
