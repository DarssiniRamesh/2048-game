import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider class that manages the score state for the 2048 game.
/// 
/// This provider is responsible for tracking the current score,
/// best score, and score history. It also handles persistence of
/// score data using SharedPreferences.
class ScoreProvider extends ChangeNotifier {
  int _currentScore = 0;
  int _bestScore = 0;
  List<ScoreEntry> _scoreHistory = [];
  
  // Constants
  static const String _bestScoreKey = 'best_score';
  static const String _scoreHistoryKey = 'score_history';
  static const int _maxHistoryEntries = 10; // Maximum number of score history entries to keep

  /// Constructor loads scores from persistent storage
  ScoreProvider() {
    _loadScores();
  }

  /// Get the current score
  int get currentScore => _currentScore;
  
  /// Get the best score
  int get bestScore => _bestScore;
  
  /// Get the score history
  List<ScoreEntry> get scoreHistory => List.unmodifiable(_scoreHistory);

  /// Update the current score
  /// 
  /// If the new score is higher than the best score, the best score is updated as well.
  /// Returns true if a new best score was achieved.
  bool updateScore(int score) {
    _currentScore = score;
    bool isNewBest = false;
    
    if (score > _bestScore) {
      _bestScore = score;
      isNewBest = true;
      _saveScores();
    }
    
    notifyListeners();
    return isNewBest;
  }

  /// Reset the current score to zero
  void resetCurrentScore() {
    _currentScore = 0;
    notifyListeners();
  }

  /// Add a new score entry to the history
  Future<void> addScoreToHistory(int score, int highestTile) async {
    final entry = ScoreEntry(
      score: score,
      highestTile: highestTile,
      date: DateTime.now(),
    );
    
    _scoreHistory.insert(0, entry); // Add to the beginning of the list
    
    // Keep only the most recent entries
    if (_scoreHistory.length > _maxHistoryEntries) {
      _scoreHistory = _scoreHistory.sublist(0, _maxHistoryEntries);
    }
    
    await _saveScores();
    notifyListeners();
  }

  /// Clear the score history
  Future<void> clearScoreHistory() async {
    _scoreHistory.clear();
    await _saveScores();
    notifyListeners();
  }

  /// Reset the best score to zero
  Future<void> resetBestScore() async {
    _bestScore = 0;
    await _saveScores();
    notifyListeners();
  }

  /// Load scores from SharedPreferences
  Future<void> _loadScores() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load best score
      _bestScore = prefs.getInt(_bestScoreKey) ?? 0;
      
      // Load score history
      final historyJson = prefs.getStringList(_scoreHistoryKey);
      if (historyJson != null) {
        _scoreHistory = historyJson
            .map((json) => ScoreEntry.fromJson(jsonDecode(json)))
            .toList();
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading scores: $e');
    }
  }

  /// Save scores to SharedPreferences
  Future<void> _saveScores() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save best score
      await prefs.setInt(_bestScoreKey, _bestScore);
      
      // Save score history
      final historyJson = _scoreHistory
          .map((entry) => jsonEncode(entry.toJson()))
          .toList();
      await prefs.setStringList(_scoreHistoryKey, historyJson);
    } catch (e) {
      debugPrint('Error saving scores: $e');
    }
  }
}

/// Class representing a single score entry in the history
class ScoreEntry {
  final int score;
  final int highestTile;
  final DateTime date;

  ScoreEntry({
    required this.score,
    required this.highestTile,
    required this.date,
  });

  /// Create a ScoreEntry from a JSON map
  factory ScoreEntry.fromJson(Map<String, dynamic> json) {
    return ScoreEntry(
      score: json['score'] as int,
      highestTile: json['highestTile'] as int,
      date: DateTime.parse(json['date'] as String),
    );
  }

  /// Convert this ScoreEntry to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'highestTile': highestTile,
      'date': date.toIso8601String(),
    };
  }
}
