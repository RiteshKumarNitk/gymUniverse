// models/user_model.dart
class UserModel {
  String username;
  int wins;
  int losses;

  UserModel({required this.username, this.wins = 0, this.losses = 0});
}
