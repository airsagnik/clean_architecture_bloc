import 'package:data_connection_checker_tv/data_connection_checker.dart';

abstract class NetworkInfo {
  Future<bool> isConnected();
}

class NetworkInfoImpl implements NetworkInfo {
  DataConnectionChecker dataConnectionChecker;
  NetworkInfoImpl({required this.dataConnectionChecker});
  @override
  Future<bool> isConnected() {
    return dataConnectionChecker.hasConnection;
  }
}
