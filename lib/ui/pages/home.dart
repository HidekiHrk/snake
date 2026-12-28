import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:snake/ui/components/board/board.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
        color: Colors.black,
        child: const Stack(
          children: [Center(child: Board())],
        ));
  }
}
