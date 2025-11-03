import 'package:flutter/material.dart';
import '../Presenters/settings_page_presenter.dart';

class SettingsPageView extends StatefulWidget {
  final String title;
  final void Function(bool)? onThemeChanged;
  final bool isDarkMode;

  const SettingsPageView({
    super.key,
    required this.title,
    this.onThemeChanged,
    this.isDarkMode = false,
  });

  @override
  State<SettingsPageView> createState() => _SettingsPageViewState();
}

class _SettingsPageViewState extends State<SettingsPageView> {
  late final SettingsPagePresenter _presenter;

  @override
  void initState() {
    super.initState();
    _presenter = SettingsPagePresenter();

    //Initialize dark mode state from MyApp
    final darkModeIndex = _presenter.settings.indexWhere((s) => s.name == "Dark Mode");
    if (darkModeIndex != -1) {
      _presenter.settings[darkModeIndex].value = widget.isDarkMode;
    }

    _presenter.addListener(_onPresenterUpdate);
  }

  @override
  void dispose() {
    _presenter.removeListener(_onPresenterUpdate);
    super.dispose();
  }

  void _onPresenterUpdate() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final settings = _presenter.settings;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        itemCount: settings.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final setting = settings[index];
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 3,
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              title: Text(setting.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              secondary: Icon(setting.icon, size: 28),
              value: setting.value,
              onChanged: (_) {
                _presenter.toggleSetting(index);
                if (setting.name == "Dark Mode") {
                  widget.onThemeChanged?.call(setting.value);
                }
              },
            ),
          );
        },
      ),
    );
  }
}
