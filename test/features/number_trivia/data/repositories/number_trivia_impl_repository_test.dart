import 'dart:math';

import 'package:clean_architecture/core/error/exceptions.dart';
import 'package:clean_architecture/core/failure.dart';
import 'package:clean_architecture/core/platform/network_info.dart';
import 'package:clean_architecture/features/number_trivia/data/datasources/number_trivia_local_data_source.dart';
import 'package:clean_architecture/features/number_trivia/data/datasources/number_trivia_remote_datasource.dart';
import 'package:clean_architecture/features/number_trivia/data/models/number_trivia_model.dart';
import 'package:clean_architecture/features/number_trivia/data/repositories/number_trivia_repository_impl.dart';
import 'package:clean_architecture/features/number_trivia/domain/entities/number_trivia.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'number_trivia_impl_repository_test.mocks.dart';

@GenerateMocks([NumberTriviaRemoteDataSource])
@GenerateMocks([NumberTriviaLocalDataSource])
@GenerateMocks([NetworkInfo])
void main() {
  late  NumberTriviaRepositoryImpl repositiry;
  late  MockNumberTriviaRemoteDataSource mockNumberTriviaRemoteDataSource;
  late MockNumberTriviaLocalDataSource mockNumberTriviaLocalDataSource;
  late  MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockNumberTriviaRemoteDataSource = MockNumberTriviaRemoteDataSource();
    mockNumberTriviaLocalDataSource = MockNumberTriviaLocalDataSource();
    mockNetworkInfo = MockNetworkInfo();
    repositiry = NumberTriviaRepositoryImpl(
      remoteDataSource: mockNumberTriviaRemoteDataSource,
      localDataSource: mockNumberTriviaLocalDataSource,
      networkInfo: mockNetworkInfo,
    );
  });

  group('getConcreteNumberTrivia', () {
    final tNumber = 1;
    final tNumberTriviaModel = NumberTriviaModel(number: tNumber, text: "test");
    final NumberTrivia numberTrivia = tNumberTriviaModel;

    test('should check if device is online', () async {
      when(mockNetworkInfo.isConnected()).thenAnswer((_) => Future.value(true));
      when(mockNumberTriviaRemoteDataSource.getConcreteNumberTrivia(1)).thenAnswer((_)=> Future.value(tNumberTriviaModel));


      await repositiry.getConcreteNumberTrivia(1);

      verify(mockNetworkInfo.isConnected()).called(1);
    });

    group('device is online', () {
      setUp(() {
        when(
          mockNetworkInfo.isConnected(),
        ).thenAnswer((_) => Future.value(true));
      });

      test('should return remote data when call to remote data source is success', ()async{
        when(mockNumberTriviaRemoteDataSource.getConcreteNumberTrivia(1)).thenAnswer((_)=> Future.value(tNumberTriviaModel));

        final result = await repositiry.getConcreteNumberTrivia(1);
        verify(mockNumberTriviaRemoteDataSource.getConcreteNumberTrivia(1));
        expect(result, equals(Right(numberTrivia)));
      });

      test('should cahce locally when call to remote data source is success', ()async{
        when(mockNumberTriviaRemoteDataSource.getConcreteNumberTrivia(1)).thenAnswer((_)=> Future.value(tNumberTriviaModel));

        await repositiry.getConcreteNumberTrivia(1);
        verify(mockNumberTriviaRemoteDataSource.getConcreteNumberTrivia(1));
        verify(mockNumberTriviaLocalDataSource.cacheNumberTrivia(tNumberTriviaModel));
      });

      test('should return failure when call to remote data source failed', ()async{
        when(mockNumberTriviaRemoteDataSource.getConcreteNumberTrivia(1)).thenThrow(ServerException());

        final result = await repositiry.getConcreteNumberTrivia(1);
        verify(mockNumberTriviaRemoteDataSource.getConcreteNumberTrivia(1));
        verifyZeroInteractions(mockNumberTriviaLocalDataSource);
        expect(result, equals(Left(ServerFailure())));

      });
    });

    group('device is offline', () {
      setUp(() {
        when(
          mockNetworkInfo.isConnected(),
        ).thenAnswer((_) => Future.value(false));
      });

      test('should return locally cahced data when the cahced data is present', () async {

        when(mockNumberTriviaLocalDataSource.getLastNumberTrivia()).thenAnswer((_) async => tNumberTriviaModel);

        final result = await repositiry.getConcreteNumberTrivia(tNumber);

        verifyZeroInteractions(mockNumberTriviaRemoteDataSource);
        verify(mockNumberTriviaLocalDataSource.getLastNumberTrivia());
        expect(result, Right(numberTrivia));

      });

      test('should return cache failure if there is no data in cache',() async {

        when(mockNumberTriviaLocalDataSource.getLastNumberTrivia()).thenThrow(CacheException());

        final result = await repositiry.getConcreteNumberTrivia(tNumber);

        verifyZeroInteractions(mockNumberTriviaRemoteDataSource);
        expect(result, Left(CacheFailure()));

      });

    });
  });

  group('getRandomNumberTrivia', () {

    final tNumberTriviaModel = NumberTriviaModel(number: 1, text: "test");
    final NumberTrivia numberTrivia = tNumberTriviaModel;

    test('should check if device is online', () async {
      when(mockNetworkInfo.isConnected()).thenAnswer((_) => Future.value(true));
      when(mockNumberTriviaRemoteDataSource.getRandomNumberTrivia()).thenAnswer((_)=> Future.value(tNumberTriviaModel));

      await repositiry.getRandomNumberTrivia();

      verify(mockNetworkInfo.isConnected()).called(1);
    });

    group('device is online', () {
      setUp(() {
        when(
          mockNetworkInfo.isConnected(),
        ).thenAnswer((_) => Future.value(true));
      });

      test('should return remote data when call to remote data source is success', ()async{
        when(mockNumberTriviaRemoteDataSource.getRandomNumberTrivia()).thenAnswer((_)=> Future.value(tNumberTriviaModel));

        final result = await repositiry.getRandomNumberTrivia();
        verify(mockNumberTriviaRemoteDataSource.getRandomNumberTrivia());
        expect(result, equals(Right(numberTrivia)));
      });

      test('should cahce locally when call to remote data source is success', ()async{
        when(mockNumberTriviaRemoteDataSource.getRandomNumberTrivia()).thenAnswer((_)=> Future.value(tNumberTriviaModel));

        await repositiry.getRandomNumberTrivia();
        verify(mockNumberTriviaRemoteDataSource.getRandomNumberTrivia());
        verify(mockNumberTriviaLocalDataSource.cacheNumberTrivia(tNumberTriviaModel));
      });

      test('should return failure when call to remote data source failed', ()async{
        when(mockNumberTriviaRemoteDataSource.getRandomNumberTrivia()).thenThrow(ServerException());

        final result = await repositiry.getRandomNumberTrivia();
        verify(mockNumberTriviaRemoteDataSource.getRandomNumberTrivia());
        verifyZeroInteractions(mockNumberTriviaLocalDataSource);
        expect(result, equals(Left(ServerFailure())));

      });
    });

    group('device is offline', () {
      setUp(() {
        when(
          mockNetworkInfo.isConnected(),
        ).thenAnswer((_) => Future.value(false));
      });

      test('should return locally cahced data when the cahced data is present', () async {

        when(mockNumberTriviaLocalDataSource.getLastNumberTrivia()).thenAnswer((_) async => tNumberTriviaModel);

        final result = await repositiry.getRandomNumberTrivia();

        verifyZeroInteractions(mockNumberTriviaRemoteDataSource);
        verify(mockNumberTriviaLocalDataSource.getLastNumberTrivia());
        expect(result, Right(numberTrivia));

      });

      test('should return cache failure if there is no data in cache',() async {

        when(mockNumberTriviaLocalDataSource.getLastNumberTrivia()).thenThrow(CacheException());

        final result = await repositiry.getRandomNumberTrivia();

        verifyZeroInteractions(mockNumberTriviaRemoteDataSource);
        expect(result, Left(CacheFailure()));

      });

    });
  });
}
