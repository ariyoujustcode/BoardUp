import 'package:flutter/material.dart';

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
  final List<SettingItem> _settings = [
    SettingItem(name: "Dark Mode", icon: Icons.dark_mode),
    SettingItem(name: "Notifications (TODO)", icon: Icons.notifications_active),
    SettingItem(name: "Location Access (TODO)", icon: Icons.location_on),
    SettingItem(name: "Auto Updates (TODO)", icon: Icons.system_update),
    SettingItem(name: "Sound Effects (TODO)", icon: Icons.volume_up),
  ];

  List<SettingItem> get settings => List.unmodifiable(_settings);

  void toggleSetting(int index) {
    _settings[index].value = !_settings[index].value;
    notifyListeners();
  }

  bool getDarkModeState() => _settings.firstWhere((s) => s.name == "Dark Mode").value;
}
