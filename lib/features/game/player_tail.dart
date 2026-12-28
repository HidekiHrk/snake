part of 'game.dart';

class PlayerTail extends Entity {
  static final Queue<int> _playerTrails = Queue();
  static void clear() {
    _playerTrails.clear();
  }

  PlayerTail({required super.game}) {
    _playerTrails.add(id);
  }
  @override
  int get priority => 99;

  @override
  void tick(Command command) {
    if (id == _playerTrails.first && _playerTrails.length > (game.points + 2)) {
      _playerTrails.removeFirst();
      game.deleteAt(position!);
    }
  }
}
