import 'dart:convert';

import 'package:clean_architecture/core/error/exceptions.dart';
import 'package:clean_architecture/features/number_trivia/data/datasources/number_trivia_local_data_source.dart';
import 'package:clean_architecture/features/number_trivia/data/models/number_trivia_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../fixtures/fixture_reader.dart';
import 'number_trivia_local_data_source_test.mocks.dart';

@GenerateMocks([SharedPreferences])
Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  late NumberTriviaLocalDataSourceImpl dataSourceImpl;
  late NumberTriviaModel tNumberTriviaModel;
  SharedPreferences instance = MockSharedPreferences();
  String data = fixture('trivia_cached.json');
  tNumberTriviaModel = NumberTriviaModel.fromJson(jsonDecode(data));
  dataSourceImpl = NumberTriviaLocalDataSourceImpl(
    sharedPreferences: instance,
  );


  group('get last number trivia', () {
    test(
      'should return Numver Trivia when there is one in the cache',
      () async {
        when(instance.getString('localTrivia')).thenAnswer((_) => data);
        final result = await dataSourceImpl.getLastNumberTrivia();

        verify(instance.getString('localTrivia'));
        expect(result, tNumberTriviaModel);
      },
    );

    test(
      'should return Cache Exception when th  ere is nothing in cache',
      () async {
        when(instance.getString('localTrivia')).thenAnswer((_) => null);
        //final result = await dataSourceImpl.getLastNumberTrivia();

        expect(
          () => dataSourceImpl.getLastNumberTrivia(),
          throwsA(TypeMatcher<CacheException>()),
        );
        verify(instance.getString('localTrivia'));
      },
    );
  });

  group('cache Number trivia', () {
    test('set data when model is sent', () async {

      when(instance.setString('localTrivia', json.encode(tNumberTriviaModel.toJson()))).thenAnswer((_)=>Future.value(true));

      await dataSourceImpl.cacheNumberTrivia(tNumberTriviaModel);

      verify(
        instance.setString(
          "localTrivia",
          json.encode(tNumberTriviaModel.toJson()),
        ),
      );

    });

  });
}
