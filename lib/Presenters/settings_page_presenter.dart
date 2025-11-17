import 'package:flutter/material.dart';
import '../settings_repository.dart';

class SettingItem {
  final String name;
  final IconData icon;
  bool value;

  SettingItem({
    required this.name,
    required this.icon,
    this.value = false,
  });
}

class SettingsPagePresenter extends ChangeNotifier {
  final UserSettingsRepository _repository;
  final List<SettingItem> _settings = [
    SettingItem(name: "Notifications (TODO)", icon: Icons.notifications_active),
    SettingItem(name: "Dark Mode", icon: Icons.dark_mode),
    SettingItem(name: "Location Access (TODO)", icon: Icons.location_on),
    SettingItem(name: "Auto Updates (TODO)", icon: Icons.system_update),
    SettingItem(name: "Sound Effects (TODO)", icon: Icons.volume_up),
  ];

  SettingsPagePresenter({UserSettingsRepository? repository})
      : _repository = repository ?? UserSettingsRepository();

  List<SettingItem> get settings => List.unmodifiable(_settings);

  //Load settings from Firestore and update local state
  Future<void> loadSettings() async {
    final cloudSettings = await _repository.fetchUserSettings();
    for (final setting in _settings) {
      if (cloudSettings.containsKey(setting.name)) {
        setting.value = cloudSettings[setting.name]!;
      }
    }
    notifyListeners();
  }

  //Toggle a setting and sync with Firestore
  Future<void> toggleSetting(int index) async {
    final setting = _settings[index];
    setting.value = !setting.value;
    notifyListeners();
    await _repository.setUserSetting(setting.name, setting.value);
  }

  bool getDarkModeState() =>
      _settings.firstWhere((s) => s.name == "Dark Mode").value;
}
