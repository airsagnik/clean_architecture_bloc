import 'dart:convert';

import 'package:clean_architecture/core/error/exceptions.dart';
import 'package:clean_architecture/features/number_trivia/data/datasources/number_trivia_remote_datasource.dart';
import 'package:clean_architecture/features/number_trivia/data/models/number_trivia_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';

import '../../../../fixtures/fixture_reader.dart';
import 'number_trivia_remote_data_source_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  late NumberTriviaRemoteDatasourceImpl numberTriviaRemoteDataSourceImpl;
  late MockClient mockHttpClient;
  Uri uri = Uri.parse('http://numbersapi/1');
  Uri uriRandom = Uri.parse('http://numbersapi/random');
  Map<String, String> headers = {'Content-Type': "application/json"};

  setUp(() {
    mockHttpClient = MockClient();
    numberTriviaRemoteDataSourceImpl = NumberTriviaRemoteDatasourceImpl(
      client: mockHttpClient,
    );
  });

  group('getConcreteNumberTrivia', () {
    final tNumberTriviaModel = NumberTriviaModel.fromJson(
      json.decode(fixture("trivia.json")),
    );
    test(
      'should perform a GET REQUEST on url with number being the endpoint',
      () async {
        when(
          mockHttpClient.get(uri, headers: anyNamed('headers')),
        ).thenAnswer((_) async => http.Response(fixture("trivia.json"), 200));

        numberTriviaRemoteDataSourceImpl.getConcreteNumberTrivia(1);

        verify(mockHttpClient.get(uri, headers: headers));
      },
    );

    test('should return Number trivia when response code is 200', () async {
      when(
        mockHttpClient.get(uri, headers: anyNamed('headers')),
      ).thenAnswer((_) async => http.Response(fixture("trivia.json"), 200));

      final result = await numberTriviaRemoteDataSourceImpl
          .getConcreteNumberTrivia(1);

      verify(mockHttpClient.get(uri, headers: headers));

      expect(result, equals(tNumberTriviaModel));
    });

    test('should return Server exception when response code is 404', () async {
      when(
        mockHttpClient.get(uri, headers: headers),
      ).thenAnswer((_) async => http.Response("Something went wrong", 400));

      final call = numberTriviaRemoteDataSourceImpl.getConcreteNumberTrivia;

      //verify(mockHttpClient.get(uri, headers: headers));

      expect(() => call(1), throwsA(TypeMatcher<ServerException>()));
    });
  });

  group('getRandomNumberTrivia', () {
    final tNumberTriviaModel = NumberTriviaModel.fromJson(
      json.decode(fixture("trivia.json")),
    );
    test(
      'should perform a GET REQUEST on url with number being the endpoint',
      () async {
        when(
          mockHttpClient.get(uriRandom, headers: anyNamed('headers')),
        ).thenAnswer((_) async => http.Response(fixture("trivia.json"), 200));

        numberTriviaRemoteDataSourceImpl.getRandomNumberTrivia();

        verify(mockHttpClient.get(uriRandom, headers: headers));
      },
    );

    test('should return Number trivia when response code is 200', () async {
      when(
        mockHttpClient.get(uriRandom, headers: anyNamed('headers')),
      ).thenAnswer((_) async => http.Response(fixture("trivia.json"), 200));

      final result = await numberTriviaRemoteDataSourceImpl
          .getRandomNumberTrivia();

      verify(mockHttpClient.get(uriRandom, headers: headers));

      expect(result, equals(tNumberTriviaModel));
    });

    test('should return Server exception when response code is 404', () async {
      when(
        mockHttpClient.get(uriRandom, headers: headers),
      ).thenAnswer((_) async => http.Response("Something went wrong", 400));

      final call = numberTriviaRemoteDataSourceImpl.getRandomNumberTrivia;

      //verify(mockHttpClient.get(uri, headers: headers));

      expect(() => call(), throwsA(TypeMatcher<ServerException>()));
    });
  });
}
