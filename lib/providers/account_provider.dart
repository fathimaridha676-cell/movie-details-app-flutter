import 'package:flutter/material.dart';
import 'package:noname/database/database.dart';

class AccountProvider extends ChangeNotifier {
  String _email = '';
  String _name = '';
  String _phone = '';

  String get email => _email;
  String get name => _name;
  String get phone => _phone;

  Future<Map> createAccount({
    required String email,
    required String name,
    required String phone,
    required String password,
  }) async {
    if (await database.getUserByEmail(email) != null) {
      return {'sts': false, 'msg': 'Email already exist'};
    }
    int id = await database.insertUser(
      name: name,
      email: email,
      password: password,
      phone: phone,
    );
    await secureStore.write(key: 'id', value: id.toString());
    _name = name;
    _email = email;
    _phone = phone;
    return {'sts': true, 'id': id};
  }

  Future<Map> login({required String email, required String password}) async {
    Map? user = await database.getUserByEmail(email);
    if (user == null) return {'sts': false, 'msg': 'User not found'};
    if (user['password'] == password) {
      secureStore.write(key: 'id', value: user['id'].toString());
      _email = email;
      _name = user['name'];
      _phone = user['phone'];
      return {'sts': true, 'id': user['id']};
    }
    return {'sts': false, 'msg': 'Wrong password'};
  }

  Future logout() async {
    await secureStore.delete(key: 'id');
  }

  Future<bool> loadUser(int id) async {
    Map? user = await database.getUserById(id);
    if (user == null) {
      await secureStore.delete(key: 'id');
      return false;
    }
    _email = user['email'];
    _name = user['name'];
    _phone = user['phone'];
    return true;
  }
}
