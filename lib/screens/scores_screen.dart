import 'package:flutter/material.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/screens/advanced_scores_screen.dart';
import 'package:bird_flame/app/app_nav.dart';

class ScoresScreen extends StatefulWidget {

  const ScoresScreen({super.key});

  static const String id = 'scoresScreen';

  @override
  State<ScoresScreen> createState() => _ScoresScreenState();
}

class _ScoresScreenState extends State<ScoresScreen> {
  List<int> highScores = [];
  int currentScore = 0;
  int bestScore = 0;
  int gamesPlayed = 0;
  Map<String, dynamic> scoreStats = {};

  @override
  void initState() {
    super.initState();
    _loadScores();
  }

  Future<void> _loadScores() async {
    // Charger les scores depuis le stockage local
    final playerData = PlayerData();
    await playerData.loadData();

    if (mounted) {
      setState(() {
        highScores = playerData.getHighScores();
        currentScore = playerData.getCurrentScore();
        bestScore = playerData.getBestScore();
        gamesPlayed = playerData.getGamesPlayed();
        scoreStats = playerData.getScoreStats();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 30),
                    onPressed: () =>
                        AppNav.close(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Scores',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Game',
                      ),
                    ),
                  ),
                  const SizedBox(width: 50), // Pour équilibrer le layout
                ],
              ),
            ),

            // Statistiques actuelles
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.blue, width: 2),
              ),
              child: Column(
                children: [
                  const Text(
                    'Statistiques',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Game',
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatCard('Score Actuel', currentScore.toString(),
                          Colors.green),
                      _buildStatCard('Meilleur Score', bestScore.toString(),
                          Colors.orange),
                      _buildStatCard('Parties Jouées', gamesPlayed.toString(),
                          Colors.purple),
                    ],
                  ),
                  if (scoreStats['count'] != null &&
                      scoreStats['count'] > 0) ...[
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCard(
                            'Moyenne',
                            (scoreStats['average'] ?? 0).toString(),
                            Colors.cyan),
                        _buildStatCard('Score Min',
                            (scoreStats['min'] ?? 0).toString(), Colors.red),
                        _buildStatCard('Score Max',
                            (scoreStats['max'] ?? 0).toString(), Colors.yellow),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Liste des meilleurs scores
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.3),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(15),
                          topRight: Radius.circular(15),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.emoji_events,
                              color: Colors.orange, size: 24),
                          const SizedBox(width: 10),
                          const Text(
                            'Meilleurs Scores',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Game',
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${highScores.length}/10',
                            style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Game',
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            icon: const Icon(Icons.analytics, color: Colors.amber),
                            tooltip: 'Statistiques avancées',
                            onPressed: () {
                              AppNav.push(context, const AdvancedScoresScreen());
                            },
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: highScores.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.emoji_events,
                                    color: Colors.white70,
                                    size: 64,
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Aucun score enregistré',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 18,
                                      fontFamily: 'Game',
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Jouez pour battre des records !',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.5),
                                      fontSize: 14,
                                      fontFamily: 'Game',
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(10),
                              itemCount: highScores.length,
                              itemBuilder: (context, index) {
                                final score = highScores[index];
                                final isTop3 = index < 3;
                                final isCurrentScore = score == currentScore;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: isCurrentScore
                                        ? Colors.blue.withOpacity(0.3)
                                        : isTop3
                                            ? Colors.amber.withOpacity(0.2)
                                            : Colors.white.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isCurrentScore
                                          ? Colors.blue
                                          : isTop3
                                              ? Colors.amber
                                              : Colors.white.withOpacity(0.2),
                                      width: isCurrentScore ? 2 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 35,
                                        height: 35,
                                        decoration: BoxDecoration(
                                          color: isCurrentScore
                                              ? Colors.blue
                                              : isTop3
                                                  ? Colors.amber
                                                  : Colors.grey,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${index + 1}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 15),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Score: $score',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: 'Game',
                                              ),
                                            ),
                                            if (isCurrentScore)
                                              const Text(
                                                'Score actuel',
                                                style: TextStyle(
                                                  color: Colors.blue,
                                                  fontSize: 12,
                                                  fontFamily: 'Game',
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (isTop3) ...[
                                        Icon(
                                          Icons.emoji_events,
                                          color: Colors.amber,
                                          size: 24,
                                        ),
                                      ] else if (isCurrentScore) ...[
                                        Icon(
                                          Icons.star,
                                          color: Colors.blue,
                                          size: 20,
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.3),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Game',
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontFamily: 'Game',
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
