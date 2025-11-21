import 'package:flutter/material.dart';
import '../Presenters/settings_page_presenter.dart';
import 'package:audioplayers/audioplayers.dart';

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
  bool _loading = true;

  final _player = AudioPlayer();
  final List<String> _soundFiles = [
    'assets/sounds/bernie1.wav',
    'assets/sounds/bernie2.wav',
    'assets/sounds/bernie3.wav',
    'assets/sounds/bernie4.wav',
  ];

  Future<void> _playRandomSounds() async {
    final soundEffectsEnabled = _presenter.settings
        .firstWhere((s) => s.name == "Sound Effects").value;

    if (!soundEffectsEnabled) return;

    for (final sound in _soundFiles..shuffle()) {
      await _player.play(AssetSource(sound.replaceFirst('assets/', '')),
      volume: 0.25,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _presenter = SettingsPagePresenter();
    _presenter.addListener(_onPresenterUpdate);

    _initSettings();
  }

  Future<void> _initSettings() async {
    await _presenter.loadSettings();

    //Sync the app theme with Firestore-stored dark mode state
    final darkMode = _presenter.getDarkModeState();
    if (darkMode != widget.isDarkMode) {
      widget.onThemeChanged?.call(darkMode);
    }

    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _presenter.removeListener(_onPresenterUpdate);
    super.dispose();
  }

  void _onPresenterUpdate() => setState(() {});

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final settings = _presenter.settings;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Stack(
        children: [
          ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            itemCount: settings.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final setting = settings[index];
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 3,
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  title: Text(
                    setting.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  secondary: Icon(setting.icon, size: 28),
                  value: setting.value,
                  onChanged: (_) async {
                    await _presenter.toggleSetting(index);
                    if (setting.name == "Dark Mode") {
                      widget.onThemeChanged?.call(_presenter.getDarkModeState());
                    }
                  },
                ),
              );
            },
          ),
          SafeArea(
            bottom: true,
            child: Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Opacity(
                  opacity: 0.05,
                  child: IconButton(
                    icon: const Icon(Icons.music_note, size: 32),
                    onPressed: _playRandomSounds,
                  )
                )
              )
            )
          ),
        ],
      )
    );
  }
}
