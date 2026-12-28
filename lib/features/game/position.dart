part of 'game.dart';

class Position {
  final int x;
  final int y;

  const Position({required this.x, required this.y});

  @override
  String toString() {
    return "[x: $x y: $y]";
  }

  bool equalsTo(Object other) {
    if (other is Position) return x == other.x && y == other.y;
    return super == other;
  }

  Position operator -(Position other) {
    return Position(x: x - other.x, y: y - other.y);
  }

  Position operator +(Position other) {
    return Position(x: x + other.x, y: y + other.y);
  }
}
