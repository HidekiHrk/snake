library;

import 'dart:collection';
import 'dart:math';

part 'entity.dart';
part 'position.dart';
part 'command.dart';
part 'player_tail.dart';
part 'point.dart';
part 'enemy.dart';
part 'player.dart';

class _EntityState {
  final Entity entity;
  final Position position;
  const _EntityState({required this.entity, required this.position});
}

class Game {
  static final _random =
      Random((DateTime.now().millisecondsSinceEpoch / 1000).toInt());
  bool _paused = true;
  bool _started = false;
  bool _lostGame = false;
  int _ticksToUnpause = 0;
  int points = 0;
  final List<List<Entity?>> board;
  Command _currentCommand = Command.none;
  final Map<int, _EntityState> _entities = {};
  Function onTick = () => {};
  final int tickRateInMs = 400;

  Game({required int sizeX, required int sizeY})
      : board = List.generate(
          sizeY,
          (index) => List.filled(sizeX, null),
        );

  int get secondsToUnpause => ((_ticksToUnpause * tickRateInMs) / 1000).floor();

  int get height {
    return board.length;
  }

  int get width {
    if (height > 0) return board[0].length;
    return 0;
  }

  bool get lost => _lostGame;
  bool get started => _started;
  bool get paused => _paused;

  void startGame([Function? onTick]) {
    if (_started) return;
    _lostGame = false;
    _paused = false;
    _started = true;
    spawnAt(Player(game: this),
        Position(x: (width / 2).floor(), y: (height / 2).floor()));
    if (onTick != null) this.onTick = onTick;
    spawnPoint();
    eventLoop();
  }

  void finishGame() {
    _started = false;
    _paused = true;
    for (var e in board) {
      e.fillRange(0, e.length, null);
    }
    _entities.clear();
    points = 0;
    PlayerTail.clear();
    _currentCommand = Command.none;
    _ticksToUnpause = 0;
    onTick = () => {};
  }

  void setCommand(Command command) {
    _currentCommand = command;
  }

  Entity? atPosition(Position position) {
    if (position.x < 0 ||
        position.y < 0 ||
        position.x >= width ||
        position.y >= height) {
      return null;
    }
    return board[position.y][position.x];
  }

  Position? getEntityPosition(int id) {
    return _entities[id]?.position;
  }

  void spawnAt(Entity entity, Position position) {
    if (atPosition(position) != null) return;
    board[position.y][position.x] = entity;
    _entities[entity.id] = _EntityState(entity: entity, position: position);
  }

  void deleteAt(Position position) {
    final entity = atPosition(position);
    if (entity == null) return;
    board[position.y][position.x] = null;
    _entities.remove(entity.id);
  }

  void eventLoop() async {
    while (_started && !_lostGame) {
      await Future.delayed(Duration(milliseconds: tickRateInMs));
      tick();
    }
  }

  void spawnPoint() {
    List<Position> positionsAvailable = [];
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final currentPosition = Position(x: x, y: y);
        if (atPosition(currentPosition) == null) {
          positionsAvailable.add(currentPosition);
        }
      }
    }
    final spawnpoint =
        positionsAvailable[_random.nextInt(positionsAvailable.length)];
    spawnAt(Point(game: this), spawnpoint);
  }

  void tick() {
    (() {
      if (_lostGame) return;
      if (_ticksToUnpause > 0) _ticksToUnpause--;
      if (_currentCommand == Command.keyEnter) {
        _currentCommand = Command.none;
        if (_ticksToUnpause > 0) return;
        _paused = !_paused;
        _ticksToUnpause = 6;
        return;
      }

      if (_paused) return;

      List<Entity> entities = _entities.values.map((el) => el.entity).toList();
      entities.sort(
        (a, b) => b.priority.compareTo(a.priority),
      );

      for (Entity entity in entities) {
        entity.tick(_currentCommand);
      }
    })();
    // print("Tick");

    onTick();
  }
}
