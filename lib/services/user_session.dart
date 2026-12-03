import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'api_client.dart';

class UserSession extends ChangeNotifier {
  UserSession._();
  static final UserSession instance = UserSession._();

  UserModel? user;

  void setUser(Map<String, dynamic> json) {
    user = UserModel.fromJson(json);
    notifyListeners();
  }

  Future<void> update(Map<String, dynamic> data) async {
    final res = await ApiClient.create().put('/profile', data: data);
    setUser(res.data);
  }
}