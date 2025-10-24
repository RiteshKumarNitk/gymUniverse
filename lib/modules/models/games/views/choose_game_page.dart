import 'package:flutter/material.dart';
import 'tic_tac_toe_page.dart';

class ChooseGamePage extends StatelessWidget {
  const ChooseGamePage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<_GameCard> games = [
      _GameCard(
        title: 'Tic Tac Toe',
        image: '🎯',
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text("Choose Mode"),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // close dialog
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TicTacToePage(isSinglePlayer: true)),
                    );
                  },
                  child: const Text("Single Player"),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // close dialog
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TicTacToePage(isSinglePlayer: false)),
                    );
                  },
                  child: const Text("Two Player"),
                ),
              ],
            ),
          );
        },
      ),

      // You can add more games here later
      _GameCard(
        title: 'Coming Soon',
        image: '🚧',
        onTap: () {},
        isDisabled: true,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Game'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          itemCount: games.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            final game = games[index];
            return _AnimatedGameTile(game: game);
          },
        ),
      ),
    );
  }
}

class _GameCard {
  final String title;
  final String image;
  final VoidCallback onTap;
  final bool isDisabled;

  _GameCard({
    required this.title,
    required this.image,
    required this.onTap,
    this.isDisabled = false,
  });
}

class _AnimatedGameTile extends StatefulWidget {
  final _GameCard game;

  const _AnimatedGameTile({required this.game});

  @override
  State<_AnimatedGameTile> createState() => _AnimatedGameTileState();
}

class _AnimatedGameTileState extends State<_AnimatedGameTile> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 500),
    vsync: this,
  )..forward();

  late final Animation<double> _scaleAnimation = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutBack,
  );

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTap: widget.game.isDisabled ? null : widget.game.onTap,
        child: Container(
          decoration: BoxDecoration(
            color: widget.game.isDisabled ? Colors.grey[300] : Colors.teal[100],
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: const Offset(3, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.game.image, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: 10),
              Text(
                widget.game.title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
