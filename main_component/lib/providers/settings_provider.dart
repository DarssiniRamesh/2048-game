import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider class that manages the settings for the 2048 game.
/// 
/// This provider is responsible for managing game settings such as
/// theme mode, sound effects, animations, and difficulty level.
/// It also handles persistence of settings using SharedPreferences.
class SettingsProvider extends ChangeNotifier {
  // Theme settings
  ThemeMode _themeMode = ThemeMode.system;
  
  // Sound settings
  bool _soundEnabled = true;
  double _soundVolume = 0.7;
  
  // Animation settings
  bool _animationsEnabled = true;
  double _animationSpeed = 1.0; // 1.0 is normal speed
  
  // Game settings
  GameDifficulty _difficulty = GameDifficulty.normal;
  bool _autoSave = true;
  
  // Haptic feedback
  bool _hapticFeedbackEnabled = true;
  
  // Constants for SharedPreferences keys
  static const String _themeModeKey = 'theme_mode';
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _soundVolumeKey = 'sound_volume';
  static const String _animationsEnabledKey = 'animations_enabled';
  static const String _animationSpeedKey = 'animation_speed';
  static const String _difficultyKey = 'difficulty';
  static const String _autoSaveKey = 'auto_save';
  static const String _hapticFeedbackEnabledKey = 'haptic_feedback_enabled';

  /// Constructor loads settings from persistent storage
  SettingsProvider() {
    _loadSettings();
  }

  /// Get the current theme mode
  ThemeMode get themeMode => _themeMode;
  
  /// Check if sound is enabled
  bool get soundEnabled => _soundEnabled;
  
  /// Get the sound volume (0.0 to 1.0)
  double get soundVolume => _soundVolume;
  
  /// Check if animations are enabled
  bool get animationsEnabled => _animationsEnabled;
  
  /// Get the animation speed multiplier
  double get animationSpeed => _animationSpeed;
  
  /// Get the current game difficulty
  GameDifficulty get difficulty => _difficulty;
  
  /// Check if auto-save is enabled
  bool get autoSave => _autoSave;
  
  /// Check if haptic feedback is enabled
  bool get hapticFeedbackEnabled => _hapticFeedbackEnabled;

  /// Set the theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _saveSettings();
    notifyListeners();
  }

  /// Toggle between light, dark, and system theme modes
  Future<void> toggleThemeMode() async {
    switch (_themeMode) {
      case ThemeMode.system:
        _themeMode = ThemeMode.light;
        break;
      case ThemeMode.light:
        _themeMode = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        _themeMode = ThemeMode.system;
        break;
    }
    await _saveSettings();
    notifyListeners();
  }

  /// Toggle sound on/off
  Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    await _saveSettings();
    notifyListeners();
  }

  /// Set the sound volume
  Future<void> setSoundVolume(double volume) async {
    _soundVolume = volume.clamp(0.0, 1.0);
    await _saveSettings();
    notifyListeners();
  }

  /// Toggle animations on/off
  Future<void> toggleAnimations() async {
    _animationsEnabled = !_animationsEnabled;
    await _saveSettings();
    notifyListeners();
  }

  /// Set the animation speed
  Future<void> setAnimationSpeed(double speed) async {
    _animationSpeed = speed.clamp(0.5, 2.0);
    await _saveSettings();
    notifyListeners();
  }

  /// Set the game difficulty
  Future<void> setDifficulty(GameDifficulty difficulty) async {
    _difficulty = difficulty;
    await _saveSettings();
    notifyListeners();
  }

  /// Toggle auto-save on/off
  Future<void> toggleAutoSave() async {
    _autoSave = !_autoSave;
    await _saveSettings();
    notifyListeners();
  }

  /// Toggle haptic feedback on/off
  Future<void> toggleHapticFeedback() async {
    _hapticFeedbackEnabled = !_hapticFeedbackEnabled;
    await _saveSettings();
    notifyListeners();
  }

  /// Reset all settings to default values
  Future<void> resetToDefaults() async {
    _themeMode = ThemeMode.system;
    _soundEnabled = true;
    _soundVolume = 0.7;
    _animationsEnabled = true;
    _animationSpeed = 1.0;
    _difficulty = GameDifficulty.normal;
    _autoSave = true;
    _hapticFeedbackEnabled = true;
    
    await _saveSettings();
    notifyListeners();
  }

  /// Load settings from SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load theme settings
      final themeModeIndex = prefs.getInt(_themeModeKey);
      if (themeModeIndex != null) {
        _themeMode = ThemeMode.values[themeModeIndex];
      }
      
      // Load sound settings
      _soundEnabled = prefs.getBool(_soundEnabledKey) ?? true;
      _soundVolume = prefs.getDouble(_soundVolumeKey) ?? 0.7;
      
      // Load animation settings
      _animationsEnabled = prefs.getBool(_animationsEnabledKey) ?? true;
      _animationSpeed = prefs.getDouble(_animationSpeedKey) ?? 1.0;
      
      // Load game settings
      final difficultyIndex = prefs.getInt(_difficultyKey);
      if (difficultyIndex != null) {
        _difficulty = GameDifficulty.values[difficultyIndex];
      }
      _autoSave = prefs.getBool(_autoSaveKey) ?? true;
      
      // Load haptic feedback settings
      _hapticFeedbackEnabled = prefs.getBool(_hapticFeedbackEnabledKey) ?? true;
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
  }

  /// Save settings to SharedPreferences
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save theme settings
      await prefs.setInt(_themeModeKey, _themeMode.index);
      
      // Save sound settings
      await prefs.setBool(_soundEnabledKey, _soundEnabled);
      await prefs.setDouble(_soundVolumeKey, _soundVolume);
      
      // Save animation settings
      await prefs.setBool(_animationsEnabledKey, _animationsEnabled);
      await prefs.setDouble(_animationSpeedKey, _animationSpeed);
      
      // Save game settings
      await prefs.setInt(_difficultyKey, _difficulty.index);
      await prefs.setBool(_autoSaveKey, _autoSave);
      
      // Save haptic feedback settings
      await prefs.setBool(_hapticFeedbackEnabledKey, _hapticFeedbackEnabled);
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }
}

/// Enum representing the different difficulty levels for the game
enum GameDifficulty {
  easy,    // More 2s, fewer 4s when generating new tiles
  normal,  // Standard 2048 rules
  hard     // More 4s, fewer 2s when generating new tiles
}
