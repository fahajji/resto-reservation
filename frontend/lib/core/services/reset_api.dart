import 'package:prbd_2526_g01/core/services/api_client.dart';

class ResetApi {
  final ApiClient _apiClient;

  ResetApi(this._apiClient);

  Future<void> resetDatabase() async {
    await ApiClient.post('/rpc/reset_database');
  }
}