import 'position.dart';

/// Represents a single tile in the 2048 game with its value and position.
class Tile {
  final int value;
  final Position position;
  final Position? previousPosition;
  final bool isNew;
  final bool isMerged;

  const Tile({
    required this.value,
    required this.position,
    this.previousPosition,
    this.isNew = false,
    this.isMerged = false,
  });

  /// Create a copy of this tile with optional new properties
  Tile copyWith({
    int? value,
    Position? position,
    Position? previousPosition,
    bool? isNew,
    bool? isMerged,
  }) {
    return Tile(
      value: value ?? this.value,
      position: position ?? this.position,
      previousPosition: previousPosition ?? this.previousPosition,
      isNew: isNew ?? this.isNew,
      isMerged: isMerged ?? this.isMerged,
    );
  }

  /// Create a new tile moved to a new position
  Tile moveTo(Position newPosition) {
    return Tile(
      value: value,
      position: newPosition,
      previousPosition: position,
      isNew: false,
      isMerged: false,
    );
  }

  /// Create a new tile representing the merge of this tile and another
  Tile merge(Tile other) {
    assert(value == other.value);
    return Tile(
      value: value * 2,
      position: position,
      previousPosition: other.position,
      isNew: false,
      isMerged: true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Tile &&
        other.value == value &&
        other.position == position;
  }

  @override
  int get hashCode => value.hashCode ^ position.hashCode;

  @override
  String toString() => 'Tile($value, $position)';
}