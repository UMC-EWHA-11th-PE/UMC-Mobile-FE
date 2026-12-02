import 'package:flutter/foundation.dart';

class LearningMemberSession extends ChangeNotifier {
  int? _memberId;
  String? _email;

  int? memberIdFor(String? email) =>
      email != null && email.toLowerCase() == _email ? _memberId : null;

  void setMemberId(int id, String email) {
    _memberId = id;
    _email = email.trim().toLowerCase();
    notifyListeners();
  }
}