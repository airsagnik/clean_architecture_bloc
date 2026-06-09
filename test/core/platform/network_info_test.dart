import 'package:clean_architecture/core/platform/network_info.dart';
import 'package:data_connection_checker_tv/data_connection_checker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'network_info_test.mocks.dart';

@GenerateMocks([DataConnectionChecker])

void main()
{
  late NetworkInfoImpl networkInfoImpl;
  late MockDataConnectionChecker mockDataConnectionChecker;

  setUp(() {
    mockDataConnectionChecker = MockDataConnectionChecker();
    networkInfoImpl = NetworkInfoImpl(dataConnectionChecker: mockDataConnectionChecker);
  });

  test('check if connection check is forwarded to package', () async {
    final  connectionFuture = Future.value(true);

    when(mockDataConnectionChecker.hasConnection).thenAnswer((_)=>connectionFuture);

    final result = networkInfoImpl.isConnected();

    verify(mockDataConnectionChecker.hasConnection);
    expect(result, connectionFuture);

  });

}