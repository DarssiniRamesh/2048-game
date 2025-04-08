import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/game_board.dart';
import '../models/tile.dart';
import '../models/position.dart';
import '../providers/settings_provider.dart';

/// Interface for storage operations
abstract class IStorageService {
  // Game state operations
  Future<void> saveGameState(GameBoard gameBoard);
  Future<GameBoard?> loadGameState();
  Future<void> clearGameState();
  
  // High score operations
  Future<void> saveHighScore(HighScore highScore);
  Future<List<HighScore>> getHighScores({int limit = 10});
  Future<void> clearHighScores();
  
  // Game history operations
  Future<void> saveGameHistory(GameHistory gameHistory);
  Future<List<GameHistory>> getGameHistory({int limit = 20});
  Future<void> clearGameHistory();
  
  // Settings operations
  Future<void> saveSettings(String key, dynamic value);
  Future<T?> loadSettings<T>(String key, T? defaultValue);
  Future<void> clearSettings();
  
  // General operations
  Future<void> clearAll();
}

/// Implementation of IStorageService using SharedPreferences for simple key-value storage
class SharedPreferencesService {
  static const String _gameStateKey = 'game_state';
  static const String _bestScoreKey = 'best_score';
  static const String _gamesPlayedKey = 'games_played';
  static const String _gamesWonKey = 'games_won';
  
  /// Save game state to SharedPreferences
  Future<void> saveGameState(GameBoard gameBoard) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final gameStateJson = _gameboardToJson(gameBoard);
      await prefs.setString(_gameStateKey, jsonEncode(gameStateJson));
    } catch (e) {
      debugPrint('Error saving game state: $e');
      rethrow;
    }
  }
  
  /// Load game state from SharedPreferences
  Future<GameBoard?> loadGameState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final gameStateJson = prefs.getString(_gameStateKey);
      
      if (gameStateJson == null) {
        return null;
      }
      
      return _gameboardFromJson(jsonDecode(gameStateJson));
    } catch (e) {
      debugPrint('Error loading game state: $e');
      return null;
    }
  }
  
  /// Clear game state from SharedPreferences
  Future<void> clearGameState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_gameStateKey);
    } catch (e) {
      debugPrint('Error clearing game state: $e');
      rethrow;
    }
  }
  
  /// Save a setting to SharedPreferences
  Future<void> saveSettings(String key, dynamic value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (value is String) {
        await prefs.setString(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is List<String>) {
        await prefs.setStringList(key, value);
      } else {
        await prefs.setString(key, jsonEncode(value));
      }
    } catch (e) {
      debugPrint('Error saving setting $key: $e');
      rethrow;
    }
  }
  
  /// Load a setting from SharedPreferences
  Future<T?> loadSettings<T>(String key, T? defaultValue) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (!prefs.containsKey(key)) {
        return defaultValue;
      }
      
      if (T == String) {
        return prefs.getString(key) as T?;
      } else if (T == int) {
        return prefs.getInt(key) as T?;
      } else if (T == double) {
        return prefs.getDouble(key) as T?;
      } else if (T == bool) {
        return prefs.getBool(key) as T?;
      } else if (T == List<String>) {
        return prefs.getStringList(key) as T?;
      } else {
        final value = prefs.getString(key);
        if (value == null) return defaultValue;
        return jsonDecode(value) as T?;
      }
    } catch (e) {
      debugPrint('Error loading setting $key: $e');
      return defaultValue;
    }
  }
  
  /// Clear all settings from SharedPreferences
  Future<void> clearSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      
      for (final key in keys) {
        if (key != _gameStateKey && 
            key != _bestScoreKey && 
            key != _gamesPlayedKey && 
            key != _gamesWonKey) {
          await prefs.remove(key);
        }
      }
    } catch (e) {
      debugPrint('Error clearing settings: $e');
      rethrow;
    }
  }
  
  /// Clear all data from SharedPreferences
  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      debugPrint('Error clearing all SharedPreferences data: $e');
      rethrow;
    }
  }
  
  /// Convert GameBoard to JSON
  Map<String, dynamic> _gameboardToJson(GameBoard gameBoard) {
    return {
      'tiles': gameBoard.tiles.map((tile) => _tileToJson(tile)).toList(),
      'gameOver': gameBoard.gameOver,
      'won': gameBoard.won,
      'score': gameBoard.score,
      'moves': gameBoard.moves,
    };
  }
  
  /// Convert JSON to GameBoard
  GameBoard _gameboardFromJson(Map<String, dynamic> json) {
    final tilesList = (json['tiles'] as List)
        .map((tileJson) => _tileFromJson(tileJson))
        .toList();
    
    return GameBoard(
      tiles: tilesList,
      gameOver: json['gameOver'] as bool,
      won: json['won'] as bool,
      score: json['score'] as int,
      moves: json['moves'] as int,
    );
  }
  
  /// Convert Tile to JSON
  Map<String, dynamic> _tileToJson(Tile tile) {
    return {
      'value': tile.value,
      'position': _positionToJson(tile.position),
      'previousPosition': tile.previousPosition != null 
          ? _positionToJson(tile.previousPosition!) 
          : null,
      'isNew': tile.isNew,
      'isMerged': tile.isMerged,
    };
  }
  
  /// Convert JSON to Tile
  Tile _tileFromJson(Map<String, dynamic> json) {
    return Tile(
      value: json['value'] as int,
      position: _positionFromJson(json['position']),
      previousPosition: json['previousPosition'] != null 
          ? _positionFromJson(json['previousPosition']) 
          : null,
      isNew: json['isNew'] as bool,
      isMerged: json['isMerged'] as bool,
    );
  }
  
  /// Convert Position to JSON
  Map<String, dynamic> _positionToJson(Position position) {
    return {
      'row': position.row,
      'column': position.column,
    };
  }
  
  /// Convert JSON to Position
  Position _positionFromJson(Map<String, dynamic> json) {
    return Position(
      json['row'] as int,
      json['column'] as int,
    );
  }
}

/// Implementation of IStorageService using SQLite for high scores and game history
class SecureStorageService {
  static const String _databaseName = 'game_2048.db';
  static const int _databaseVersion = 1;
  
  // Table names
  static const String _highScoresTable = 'high_scores';
  static const String _gameHistoryTable = 'game_history';
  
  // Singleton instance
  static Database? _database;
  
  /// Get the database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  /// Initialize the database
  Future<Database> _initDatabase() async {
    try {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final dbPath = path.join(documentsDirectory.path, _databaseName);
      
      return await openDatabase(
        dbPath,
        version: _databaseVersion,
        onCreate: _onCreate,
      );
    } catch (e) {
      debugPrint('Error initializing database: $e');
      rethrow;
    }
  }
  
  /// Create database tables
  Future<void> _onCreate(Database db, int version) async {
    // Create high scores table
    await db.execute('''
      CREATE TABLE $_highScoresTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        score INTEGER NOT NULL,
        highest_tile INTEGER NOT NULL,
        date TEXT NOT NULL
      )
    ''');
    
    // Create game history table
    await db.execute('''
      CREATE TABLE $_gameHistoryTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        score INTEGER NOT NULL,
        highest_tile INTEGER NOT NULL,
        moves INTEGER NOT NULL,
        won INTEGER NOT NULL,
        date TEXT NOT NULL,
        duration INTEGER NOT NULL
      )
    ''');
  }
  
  /// Save a high score to the database
  Future<void> saveHighScore(HighScore highScore) async {
    try {
      final db = await database;
      await db.insert(
        _highScoresTable,
        highScore.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      debugPrint('Error saving high score: $e');
      rethrow;
    }
  }
  
  /// Get high scores from the database
  Future<List<HighScore>> getHighScores({int limit = 10}) async {
    try {
      final db = await database;
      final maps = await db.query(
        _highScoresTable,
        orderBy: 'score DESC',
        limit: limit,
      );
      
      return List.generate(maps.length, (i) {
        return HighScore.fromMap(maps[i]);
      });
    } catch (e) {
      debugPrint('Error getting high scores: $e');
      return [];
    }
  }
  
  /// Clear all high scores from the database
  Future<void> clearHighScores() async {
    try {
      final db = await database;
      await db.delete(_highScoresTable);
    } catch (e) {
      debugPrint('Error clearing high scores: $e');
      rethrow;
    }
  }
  
  /// Save game history to the database
  Future<void> saveGameHistory(GameHistory gameHistory) async {
    try {
      final db = await database;
      await db.insert(
        _gameHistoryTable,
        gameHistory.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      debugPrint('Error saving game history: $e');
      rethrow;
    }
  }
  
  /// Get game history from the database
  Future<List<GameHistory>> getGameHistory({int limit = 20}) async {
    try {
      final db = await database;
      final maps = await db.query(
        _gameHistoryTable,
        orderBy: 'date DESC',
        limit: limit,
      );
      
      return List.generate(maps.length, (i) {
        return GameHistory.fromMap(maps[i]);
      });
    } catch (e) {
      debugPrint('Error getting game history: $e');
      return [];
    }
  }
  
  /// Clear all game history from the database
  Future<void> clearGameHistory() async {
    try {
      final db = await database;
      await db.delete(_gameHistoryTable);
    } catch (e) {
      debugPrint('Error clearing game history: $e');
      rethrow;
    }
  }
  
  /// Clear all data from the database
  Future<void> clearAll() async {
    try {
      final db = await database;
      await db.delete(_highScoresTable);
      await db.delete(_gameHistoryTable);
    } catch (e) {
      debugPrint('Error clearing all database data: $e');
      rethrow;
    }
  }
}

/// Main storage service that combines SharedPreferences and SQLite
/// 
/// This class provides a unified API for all storage operations in the application.
/// It delegates to the appropriate service based on the type of data being stored.
class StorageService implements IStorageService {
  final SharedPreferencesService _prefsService = SharedPreferencesService();
  final SecureStorageService _secureService = SecureStorageService();
  
  // Singleton pattern
  static final StorageService _instance = StorageService._internal();
  
  factory StorageService() {
    return _instance;
  }
  
  StorageService._internal();
  
  /// PUBLIC_INTERFACE
  /// Save game state to SharedPreferences
  @override
  Future<void> saveGameState(GameBoard gameBoard) async {
    await _prefsService.saveGameState(gameBoard);
  }
  
  /// PUBLIC_INTERFACE
  /// Load game state from SharedPreferences
  @override
  Future<GameBoard?> loadGameState() async {
    return await _prefsService.loadGameState();
  }
  
  /// PUBLIC_INTERFACE
  /// Clear game state from SharedPreferences
  @override
  Future<void> clearGameState() async {
    await _prefsService.clearGameState();
  }
  
  /// PUBLIC_INTERFACE
  /// Save a high score to the database
  @override
  Future<void> saveHighScore(HighScore highScore) async {
    await _secureService.saveHighScore(highScore);
  }
  
  /// PUBLIC_INTERFACE
  /// Get high scores from the database
  @override
  Future<List<HighScore>> getHighScores({int limit = 10}) async {
    return await _secureService.getHighScores(limit: limit);
  }
  
  /// PUBLIC_INTERFACE
  /// Clear all high scores from the database
  @override
  Future<void> clearHighScores() async {
    await _secureService.clearHighScores();
  }
  
  /// PUBLIC_INTERFACE
  /// Save game history to the database
  @override
  Future<void> saveGameHistory(GameHistory gameHistory) async {
    await _secureService.saveGameHistory(gameHistory);
  }
  
  /// PUBLIC_INTERFACE
  /// Get game history from the database
  @override
  Future<List<GameHistory>> getGameHistory({int limit = 20}) async {
    return await _secureService.getGameHistory(limit: limit);
  }
  
  /// PUBLIC_INTERFACE
  /// Clear all game history from the database
  @override
  Future<void> clearGameHistory() async {
    await _secureService.clearGameHistory();
  }
  
  /// PUBLIC_INTERFACE
  /// Save a setting to SharedPreferences
  @override
  Future<void> saveSettings(String key, dynamic value) async {
    await _prefsService.saveSettings(key, value);
  }
  
  /// PUBLIC_INTERFACE
  /// Load a setting from SharedPreferences
  @override
  Future<T?> loadSettings<T>(String key, T? defaultValue) async {
    return await _prefsService.loadSettings<T>(key, defaultValue);
  }
  
  /// PUBLIC_INTERFACE
  /// Clear all settings from SharedPreferences
  @override
  Future<void> clearSettings() async {
    await _prefsService.clearSettings();
  }
  
  /// PUBLIC_INTERFACE
  /// Clear all data from both SharedPreferences and the database
  @override
  Future<void> clearAll() async {
    await _prefsService.clearAll();
    await _secureService.clearAll();
  }
  
  /// PUBLIC_INTERFACE
  /// Save the current theme mode
  Future<void> saveThemeMode(ThemeMode mode) async {
    await saveSettings('theme_mode', mode.index);
  }
  
  /// PUBLIC_INTERFACE
  /// Load the current theme mode
  Future<ThemeMode> loadThemeMode() async {
    final index = await loadSettings<int>('theme_mode', ThemeMode.system.index);
    return ThemeMode.values[index ?? ThemeMode.system.index];
  }
  
  /// PUBLIC_INTERFACE
  /// Save the current game difficulty
  Future<void> saveDifficulty(GameDifficulty difficulty) async {
    await saveSettings('difficulty', difficulty.index);
  }
  
  /// PUBLIC_INTERFACE
  /// Load the current game difficulty
  Future<GameDifficulty> loadDifficulty() async {
    final index = await loadSettings<int>('difficulty', GameDifficulty.normal.index);
    return GameDifficulty.values[index ?? GameDifficulty.normal.index];
  }
  
  /// PUBLIC_INTERFACE
  /// Save the best score
  Future<void> saveBestScore(int score) async {
    await saveSettings('best_score', score);
  }
  
  /// PUBLIC_INTERFACE
  /// Load the best score
  Future<int> loadBestScore() async {
    return await loadSettings<int>('best_score', 0) ?? 0;
  }
  
  /// PUBLIC_INTERFACE
  /// Save games played count
  Future<void> saveGamesPlayed(int count) async {
    await saveSettings('games_played', count);
  }
  
  /// PUBLIC_INTERFACE
  /// Load games played count
  Future<int> loadGamesPlayed() async {
    return await loadSettings<int>('games_played', 0) ?? 0;
  }
  
  /// PUBLIC_INTERFACE
  /// Save games won count
  Future<void> saveGamesWon(int count) async {
    await saveSettings('games_won', count);
  }
  
  /// PUBLIC_INTERFACE
  /// Load games won count
  Future<int> loadGamesWon() async {
    return await loadSettings<int>('games_won', 0) ?? 0;
  }
}

/// Model class for high scores
class HighScore {
  final int? id;
  final int score;
  final int highestTile;
  final DateTime date;

  HighScore({
    this.id,
    required this.score,
    required this.highestTile,
    required this.date,
  });

  /// Create a HighScore from a map
  factory HighScore.fromMap(Map<String, dynamic> map) {
    return HighScore(
      id: map['id'] as int?,
      score: map['score'] as int,
      highestTile: map['highest_tile'] as int,
      date: DateTime.parse(map['date'] as String),
    );
  }

  /// Convert this HighScore to a map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'score': score,
      'highest_tile': highestTile,
      'date': date.toIso8601String(),
    };
  }
}

/// Model class for game history
class GameHistory {
  final int? id;
  final int score;
  final int highestTile;
  final int moves;
  final bool won;
  final DateTime date;
  final int durationInSeconds;

  GameHistory({
    this.id,
    required this.score,
    required this.highestTile,
    required this.moves,
    required this.won,
    required this.date,
    required this.durationInSeconds,
  });

  /// Create a GameHistory from a map
  factory GameHistory.fromMap(Map<String, dynamic> map) {
    return GameHistory(
      id: map['id'] as int?,
      score: map['score'] as int,
      highestTile: map['highest_tile'] as int,
      moves: map['moves'] as int,
      won: (map['won'] as int) == 1,
      date: DateTime.parse(map['date'] as String),
      durationInSeconds: map['duration'] as int,
    );
  }

  /// Convert this GameHistory to a map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'score': score,
      'highest_tile': highestTile,
      'moves': moves,
      'won': won ? 1 : 0,
      'date': date.toIso8601String(),
      'duration': durationInSeconds,
    };
  }
}