part of 'game.dart';

const Set<Command> _keyCommands = {
  Command.keyUp,
  Command.keyDown,
  Command.keyLeft,
  Command.keyRight
};

class Player extends Entity {
  Command _lastKeyUsed = Command.none;

  Player({required super.game});

  @override
  int get priority => 100;

  @override
  void tick(Command command) {
    if (!spawned) return;
    Position newPos = position!;
    switch (command) {
      case Command.keyUp:
        if (_lastKeyUsed == Command.keyDown) return tick(_lastKeyUsed);
        newPos = Position(x: newPos.x, y: newPos.y - 1);
        break;
      case Command.keyDown:
        if (_lastKeyUsed == Command.keyUp) return tick(_lastKeyUsed);
        newPos = Position(x: newPos.x, y: newPos.y + 1);
        break;
      case Command.keyLeft:
        if (_lastKeyUsed == Command.keyRight) return tick(_lastKeyUsed);
        newPos = Position(x: newPos.x - 1, y: newPos.y);
        break;
      case Command.keyRight:
        if (_lastKeyUsed == Command.keyLeft) return tick(_lastKeyUsed);
        newPos = Position(x: newPos.x + 1, y: newPos.y);
        break;
      default:
        if (_keyCommands.contains(_lastKeyUsed)) return tick(_lastKeyUsed);
        break;
    }

    if (_keyCommands.contains(command)) _lastKeyUsed = command;

    if (newPos.x < 0 ||
        newPos.y < 0 ||
        newPos.x >= game.width ||
        newPos.y >= game.height) {
      game._lostGame = true;
      return;
    }

    final oldPos = position!;
    if (newPos.equalsTo(oldPos)) return;

    bool willSpawnPoint = false;

    switch (game.atPosition(newPos).runtimeType) {
      case const (Point):
        game.deleteAt(newPos);
        game.points++;
        willSpawnPoint = true;
        break;
      case const (PlayerTail):
        game._lostGame = true;
        return;
    }

    game.deleteAt(oldPos);
    game.spawnAt(this, newPos);
    if (game.points > 0) game.spawnAt(PlayerTail(game: game), oldPos);
    if (willSpawnPoint) game.spawnPoint();
    print("${newPos} ${oldPos - newPos} ${newPos - oldPos}");
  }
}
