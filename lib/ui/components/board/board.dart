import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:snake/features/game/game.dart';

class Board extends StatefulWidget {
  const Board({super.key});

  @override
  State<Board> createState() => _BoardState();
}

class _BoardState extends State<Board> {
  final int maxGameWidth = 1000;
  final int maxGameHeight = 1000;
  int newWidth = 0;
  int newHeight = 0;
  int squareSize = 50;
  Game? currentGame;

  @override
  void initState() {
    HardwareKeyboard.instance.addHandler(handleKeys);
    super.initState();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(handleKeys);
    super.dispose();
  }

  void render() => setState(() => {});

  bool handleKeys(KeyEvent event) {
    switch (event.physicalKey) {
      case PhysicalKeyboardKey.arrowUp:
        currentGame?.setCommand(Command.keyUp);
        break;
      case PhysicalKeyboardKey.arrowDown:
        currentGame?.setCommand(Command.keyDown);
        break;
      case PhysicalKeyboardKey.arrowLeft:
        currentGame?.setCommand(Command.keyLeft);
        break;
      case PhysicalKeyboardKey.arrowRight:
        currentGame?.setCommand(Command.keyRight);
        break;
      case PhysicalKeyboardKey.enter:
        if (currentGame?.lost == true) {
          currentGame?.finishGame();
          Future.delayed(Duration(milliseconds: 400),
              () => currentGame?.startGame(render));
        } else {
          currentGame!.setCommand(Command.keyEnter);
        }
        break;
    }
    return false;
  }

  void createGame(int maxWidth, int maxHeight) {
    if (currentGame != null) return;

    newWidth = maxWidth > maxGameWidth ? maxGameWidth : maxWidth;
    newHeight = maxHeight > maxGameHeight ? maxGameHeight : maxHeight;
    int gameWidth = (newWidth / squareSize).floor();
    int gameHeight = (newHeight / squareSize).floor();
    newWidth = gameWidth * squareSize;
    newHeight = gameHeight * squareSize;
    currentGame = Game(sizeX: gameWidth, sizeY: gameHeight);
    currentGame!.startGame(render);
  }

  Color getEntityColor(Entity entity) {
    switch (entity.runtimeType) {
      case const (PlayerTail):
        return Colors.deepPurpleAccent;
      case const (Player):
        return Colors.purple;
      case const (Point):
        return Colors.pink;
      default:
        return Colors.black;
    }
  }

  Image? getEntityImage(Entity entity) {
    switch (entity.runtimeType) {
      case const (Player):
        return Image(
          image: AssetImage('assets/homura.png'),
          width: squareSize.toDouble(),
          height: squareSize.toDouble(),
        );
      case const (PlayerTail):
        return Image(
          image: AssetImage('assets/soulgem.png'),
          width: squareSize.toDouble(),
          height: squareSize.toDouble(),
        );
      case const (Point):
        return Image(
          image: AssetImage('assets/madoka.jpg'),
          width: squareSize.toDouble(),
          height: squareSize.toDouble(),
        );

      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: buildConstraints);

  Widget buildConstraints(BuildContext context, BoxConstraints constraints) {
    createGame(
        constraints.maxWidth.floor(), constraints.maxHeight.floor() - 60);

    final game = currentGame!;

    List<Widget> items = [];

    for (int y = 0; y < game.height; y++) {
      for (int x = 0; x < game.width; x++) {
        Entity? entity = game.atPosition(Position(x: x, y: y));
        if (entity != null) {
          items.add(Positioned(
              top: (y * squareSize).toDouble(),
              left: (x * squareSize).toDouble(),
              child: Container(
                width: squareSize.toDouble(),
                height: squareSize.toDouble(),
                color: getEntityColor(entity),
                child: getEntityImage(entity),
              )));
        }
      }
    }

    // print(items);

    return Flex(
      direction: Axis.vertical,
      children: [
        Container(
            height: 60,
            color: Colors.deepPurple,
            padding: EdgeInsets.only(bottom: 8),
            child: Flex(
              direction: Axis.horizontal,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "Madoka Points: ${game.points}",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.none),
                )
              ],
            )),
        Container(
            width: newWidth.toDouble(),
            height: newHeight.toDouble(),
            color: Colors.white,
            child: Stack(
              children: [
                ...items,
                if (game.lost)
                  buildDialog(
                      "You lost!\nScore: ${game.points}\n\nPress enter to start again"),
                if (game.paused)
                  buildDialog(game.secondsToUnpause > 0
                      ? "Paused\nYou can unpause in: ${game.secondsToUnpause}"
                      : "Paused\nYou can unpause now")
              ],
            )),
      ],
    );
  }

  Widget buildDialog(String text) {
    return Center(
        child: Container(
      width: 250,
      height: 250,
      padding: EdgeInsets.all(10),
      color: Colors.indigoAccent,
      child: Center(
          child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.none),
      )),
    ));
  }
}
