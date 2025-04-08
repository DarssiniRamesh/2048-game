import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';

/// Screen for adjusting game settings like theme, difficulty, etc.
class SettingsScreen extends StatelessWidget {
  /// Creates a new settings screen.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSectionHeader(context, 'Theme'),
            _buildThemeSettings(context, settingsProvider),
            const Divider(),
            
            _buildSectionHeader(context, 'Sound'),
            _buildSoundSettings(context, settingsProvider),
            const Divider(),
            
            _buildSectionHeader(context, 'Animations'),
            _buildAnimationSettings(context, settingsProvider),
            const Divider(),
            
            _buildSectionHeader(context, 'Game'),
            _buildGameSettings(context, settingsProvider),
            const Divider(),
            
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => settingsProvider.resetToDefaults(),
              icon: const Icon(Icons.restore),
              label: const Text('Reset to Defaults'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                foregroundColor: Theme.of(context).colorScheme.onSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a section header with the given title.
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// Builds the theme settings section.
  Widget _buildThemeSettings(BuildContext context, SettingsProvider settingsProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: const Text('Theme Mode'),
          subtitle: Text(_getThemeModeText(settingsProvider.themeMode)),
          leading: const Icon(Icons.brightness_6),
          onTap: () => _showThemeModeDialog(context, settingsProvider),
        ),
      ],
    );
  }

  /// Builds the sound settings section.
  Widget _buildSoundSettings(BuildContext context, SettingsProvider settingsProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          title: const Text('Sound Effects'),
          subtitle: const Text('Enable or disable sound effects'),
          value: settingsProvider.soundEnabled,
          onChanged: (value) => settingsProvider.toggleSound(),
          secondary: const Icon(Icons.volume_up),
        ),
        if (settingsProvider.soundEnabled)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const Icon(Icons.volume_down, size: 20),
                Expanded(
                  child: Slider(
                    value: settingsProvider.soundVolume,
                    onChanged: (value) => settingsProvider.setSoundVolume(value),
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    label: '${(settingsProvider.soundVolume * 100).round()}%',
                  ),
                ),
                const Icon(Icons.volume_up, size: 20),
              ],
            ),
          ),
        SwitchListTile(
          title: const Text('Haptic Feedback'),
          subtitle: const Text('Enable or disable vibration on moves'),
          value: settingsProvider.hapticFeedbackEnabled,
          onChanged: (value) => settingsProvider.toggleHapticFeedback(),
          secondary: const Icon(Icons.vibration),
        ),
      ],
    );
  }

  /// Builds the animation settings section.
  Widget _buildAnimationSettings(BuildContext context, SettingsProvider settingsProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          title: const Text('Animations'),
          subtitle: const Text('Enable or disable animations'),
          value: settingsProvider.animationsEnabled,
          onChanged: (value) => settingsProvider.toggleAnimations(),
          secondary: const Icon(Icons.animation),
        ),
        if (settingsProvider.animationsEnabled)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const Text('Slow'),
                Expanded(
                  child: Slider(
                    value: settingsProvider.animationSpeed,
                    onChanged: (value) => settingsProvider.setAnimationSpeed(value),
                    min: 0.5,
                    max: 2.0,
                    divisions: 6,
                    label: '${settingsProvider.animationSpeed}x',
                  ),
                ),
                const Text('Fast'),
              ],
            ),
          ),
      ],
    );
  }

  /// Builds the game settings section.
  Widget _buildGameSettings(BuildContext context, SettingsProvider settingsProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: const Text('Difficulty'),
          subtitle: Text(_getDifficultyText(settingsProvider.difficulty)),
          leading: const Icon(Icons.speed),
          onTap: () => _showDifficultyDialog(context, settingsProvider),
        ),
        SwitchListTile(
          title: const Text('Auto-Save'),
          subtitle: const Text('Automatically save game progress'),
          value: settingsProvider.autoSave,
          onChanged: (value) => settingsProvider.toggleAutoSave(),
          secondary: const Icon(Icons.save),
        ),
      ],
    );
  }

  /// Shows a dialog to select the theme mode.
  void _showThemeModeDialog(BuildContext context, SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Theme Mode'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text('System'),
              value: ThemeMode.system,
              groupValue: settingsProvider.themeMode,
              onChanged: (value) {
                settingsProvider.setThemeMode(value!);
                Navigator.of(context).pop();
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Light'),
              value: ThemeMode.light,
              groupValue: settingsProvider.themeMode,
              onChanged: (value) {
                settingsProvider.setThemeMode(value!);
                Navigator.of(context).pop();
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Dark'),
              value: ThemeMode.dark,
              groupValue: settingsProvider.themeMode,
              onChanged: (value) {
                settingsProvider.setThemeMode(value!);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /// Shows a dialog to select the game difficulty.
  void _showDifficultyDialog(BuildContext context, SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Difficulty'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<GameDifficulty>(
              title: const Text('Easy'),
              subtitle: const Text('More 2s, fewer 4s'),
              value: GameDifficulty.easy,
              groupValue: settingsProvider.difficulty,
              onChanged: (value) {
                settingsProvider.setDifficulty(value!);
                Navigator.of(context).pop();
              },
            ),
            RadioListTile<GameDifficulty>(
              title: const Text('Normal'),
              subtitle: const Text('Standard 2048 rules'),
              value: GameDifficulty.normal,
              groupValue: settingsProvider.difficulty,
              onChanged: (value) {
                settingsProvider.setDifficulty(value!);
                Navigator.of(context).pop();
              },
            ),
            RadioListTile<GameDifficulty>(
              title: const Text('Hard'),
              subtitle: const Text('More 4s, fewer 2s'),
              value: GameDifficulty.hard,
              groupValue: settingsProvider.difficulty,
              onChanged: (value) {
                settingsProvider.setDifficulty(value!);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /// Gets a user-friendly string for the theme mode.
  String _getThemeModeText(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.system:
        return 'System Default';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  /// Gets a user-friendly string for the difficulty level.
  String _getDifficultyText(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return 'Easy';
      case GameDifficulty.normal:
        return 'Normal';
      case GameDifficulty.hard:
        return 'Hard';
    }
  }
}