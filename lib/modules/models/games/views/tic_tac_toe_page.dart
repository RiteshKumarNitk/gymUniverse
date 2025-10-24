// models/games/views/tic_tac_toe_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/tic_tac_toe_controller.dart';

class TicTacToePage extends StatelessWidget {
  final bool isSinglePlayer;
  const TicTacToePage({super.key, required this.isSinglePlayer});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TicTacToeController(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Tic Tac Toe')),
        body: Consumer<TicTacToeController>(
          builder: (context, controller, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  itemCount: 9,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3),
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () => controller.makeMove(index),
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.brown[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            controller.board[index],
                            style: const TextStyle(
                                fontSize: 36, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text(controller.isGameOver
                    ? 'Winner: ${controller.winner}'
                    : 'Turn: ${controller.currentPlayer == Player.X ? 'X' : 'O'}'),
                const SizedBox(height: 20),
                ElevatedButton(
                    onPressed: controller.resetGame,
                    child: const Text('Reset Game')),
              ],
            );
          },
        ),
      ),
    );
  }
}
