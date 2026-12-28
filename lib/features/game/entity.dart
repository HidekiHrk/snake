part of 'game.dart';

abstract class Entity {
  static int _lastId = -1;
  final int id;
  final Game game;

  Entity({required this.game}) : id = ++_lastId;

  int get priority => 0;

  bool get spawned => position != null;

  Position? get position {
    return game.getEntityPosition(id);
  }

  void tick(Command command) {}
}
