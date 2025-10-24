// models/games/controllers/tic_tac_toe_controller.dart
import 'package:flutter/foundation.dart';

enum Player { X, O }

class TicTacToeController extends ChangeNotifier {
  List<String> board = List.generate(9, (_) => '');
  Player currentPlayer = Player.X;
  String winner = '';
  bool isGameOver = false;

  void resetGame() {
    board = List.generate(9, (_) => '');
    currentPlayer = Player.X;
    winner = '';
    isGameOver = false;
    notifyListeners();
  }

  void makeMove(int index) {
    if (board[index] != '' || isGameOver) return;
    board[index] = currentPlayer == Player.X ? 'X' : 'O';

    if (_checkWinner(currentPlayer == Player.X ? 'X' : 'O')) {
      winner = currentPlayer == Player.X ? 'Player X' : 'Player O';
      isGameOver = true;
    } else if (!board.contains('')) {
      winner = 'Draw';
      isGameOver = true;
    } else {
      currentPlayer = currentPlayer == Player.X ? Player.O : Player.X;
    }

    notifyListeners();
  }

  bool _checkWinner(String symbol) {
    List<List<int>> winConditions = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8],
      [0, 3, 6], [1, 4, 7], [2, 5, 8],
      [0, 4, 8], [2, 4, 6],
    ];
    return winConditions.any((line) =>
        line.every((index) => board[index] == symbol));
  }
}
