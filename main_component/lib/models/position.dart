/// Represents a position on the game board with row and column coordinates.
class Position {
  final int row;
  final int column;

  const Position(this.row, this.column);

  /// Create a copy of this position
  Position clone() => Position(row, column);

  /// Check if position is within board bounds (0-3 for row and column)
  bool isValid() => row >= 0 && row < 4 && column >= 0 && column < 4;

  /// Convert position to a linear offset (0-15)
  int toOffset() => row * 4 + column;

  /// Create a position from a linear offset (0-15)
  static Position fromOffset(int offset) {
    return Position(offset ~/ 4, offset % 4);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Position && other.row == row && other.column == column;
  }

  @override
  int get hashCode => row.hashCode ^ column.hashCode;

  @override
  String toString() => 'Position($row, $column)';
}