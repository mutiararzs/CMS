import 'package:flutter/material.dart';
import '../services/user_session.dart';

class ProfileViewModel extends ChangeNotifier {
  // TODO: ganti data dummy ini dengan data dari REST API saat backend siap.
  ProfileViewModel() {
    UserSession.instance.addListener(notifyListeners);
  }

  String get name => UserSession.instance.user?.fullName ?? '';
  String get studentInfo => UserSession.instance.user?.studentInfo ?? '';
  String get school => UserSession.instance.user?.school ?? 'Sekolah belum diisi';

  // TODO: ganti dengan data dari REST API setelah fitur skoring selesai.
  final int completedCount = 3;

  final String lastTestTitle = 'Tes RIASEC Minat\nKarir';
  final String lastTestDate = '18 Mei 2024';
  final String lastTestLevel = 'Tinggi';
  final String lastTestType = 'Investigatif';

  final String appVersion = 'Bakat Mercu Mobile v1.0.0';

  @override
  void dispose() {
    UserSession.instance.removeListener(notifyListeners);
    super.dispose();
  }
}