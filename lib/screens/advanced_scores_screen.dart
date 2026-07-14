import 'dart:math';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/services/scoring_service.dart';
import 'package:flutter/material.dart';
import 'package:bird_flame/app/app_nav.dart';

class AdvancedScoresScreen extends StatefulWidget {
  static const String id = 'advancedScores';

  const AdvancedScoresScreen({super.key});

  @override
  State<AdvancedScoresScreen> createState() => _AdvancedScoresScreenState();
}

class _AdvancedScoresScreenState extends State<AdvancedScoresScreen>
    with TickerProviderStateMixin {
  late PlayerData playerData;
  late TabController _tabController;
  Map<String, dynamic>? detailedStats;
  List<Map<String, dynamic>> scoreHistory = [];

  @override
  void initState() {
    super.initState();
    playerData = PlayerData();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await playerData.loadData();
    scoreHistory = playerData.getScoreHistory();
    detailedStats = playerData.getDetailedScoreStats();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black87,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () =>
                        AppNav.close(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Text(
                    'Statistiques Avancées',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Game',
                    ),
                  ),
                  const SizedBox(width: 48), // Pour centrer le titre
                ],
              ),
            ),

            // Tab Bar
            Container(
              color: Colors.grey[900],
              child: TabBar(
                controller: _tabController,
                indicatorColor: Colors.amber,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey,
                tabs: const [
                  Tab(text: 'Vue d\'ensemble', icon: Icon(Icons.dashboard)),
                  Tab(text: 'Historique', icon: Icon(Icons.history)),
                  Tab(text: 'Achievements', icon: Icon(Icons.emoji_events)),
                  Tab(text: 'Analyse', icon: Icon(Icons.analytics)),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(),
                  _buildHistoryTab(),
                  _buildAchievementsTab(),
                  _buildAnalysisTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    if (detailedStats == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatsCard('Statistiques Générales', [
            _buildStatRow('Parties jouées', '${detailedStats!['totalGames']}'),
            _buildStatRow('Score moyen',
                '${detailedStats!['averageScore']?.toStringAsFixed(1) ?? '0'}'),
            _buildStatRow('Meilleur score', '${detailedStats!['bestScore']}'),
            _buildStatRow('Score total', '${detailedStats!['totalScore']}'),
          ]),
          const SizedBox(height: 16),
          _buildStatsCard('Activité Récente', [
            _buildStatRow(
                'Aujourd\'hui', '${detailedStats!['gamesToday']} parties'),
            _buildStatRow(
                'Cette semaine', '${detailedStats!['gamesThisWeek']} parties'),
            _buildStatRow(
                'Ce mois', '${detailedStats!['gamesThisMonth']} parties'),
          ]),
          const SizedBox(height: 16),
          _buildStatsCard('Performance', [
            _buildStatRow(
                'Score le plus bas', '${detailedStats!['worstScore']}'),
            _buildStatRow('Écart type',
                '${_calculateStandardDeviation().toStringAsFixed(1)}'),
            _buildStatRow('Tendance', _getTrend()),
          ]),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    if (scoreHistory.isEmpty) {
      return const Center(
        child: Text(
          'Aucun historique de scores',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: scoreHistory.length,
      itemBuilder: (context, index) {
        final entry = scoreHistory[index];
        return _buildHistoryCard(entry, index);
      },
    );
  }

  Widget _buildAchievementsTab() {
    final achievements = playerData.achievements;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Achievements Débloqués (${achievements.length})',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          if (achievements.isEmpty)
            const Center(
              child: Text(
                'Aucun achievement débloqué',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          else
            ...achievements
                .map((achievement) => _buildAchievementCard(achievement)),
        ],
      ),
    );
  }

  Widget _buildAnalysisTab() {
    final stats = ScoringService.getScoringStats(scoreHistory);
    final suggestions = ScoringService.getImprovementSuggestions(stats);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatsCard('Analyse Détaillée', [
            _buildStatRow('Jeux parfaits', '${stats['perfectGames']}'),
            _buildStatRow('Précision moyenne',
                '${(stats['averageAccuracy'] * 100).toStringAsFixed(1)}%'),
            _buildStatRow('Taux d\'achievement',
                '${stats['achievementRate'].toStringAsFixed(1)}%'),
          ]),
          const SizedBox(height: 16),
          _buildDistributionCard(stats['scoreDistribution']),
          const SizedBox(height: 16),
          _buildSuggestionsCard(suggestions),
        ],
      ),
    );
  }

  Widget _buildStatsCard(String title, List<Widget> children) {
    return Card(
      color: Colors.grey[800],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> entry, int index) {
    final score = entry['score'] as int;
    final date = entry['date'] as String;
    final time = entry['time'] as String;
    final isNewRecord = entry['isNewRecord'] as bool? ?? false;

    return Card(
      color: Colors.grey[800],
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isNewRecord ? Colors.amber : Colors.blue,
          child: Text(
            '${index + 1}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          '$score points',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        subtitle: Text(
          '$date à $time',
          style: const TextStyle(color: Colors.grey),
        ),
        trailing: isNewRecord
            ? const Icon(Icons.emoji_events, color: Colors.amber)
            : null,
      ),
    );
  }

  Widget _buildAchievementCard(String achievement) {
    return Card(
      color: Colors.grey[800],
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.emoji_events, color: Colors.amber),
        title: Text(
          _getAchievementName(achievement),
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          _getAchievementDescription(achievement),
          style: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildDistributionCard(Map<String, int> distribution) {
    return Card(
      color: Colors.grey[800],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Distribution des Scores',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            ...distribution.entries.map((entry) {
              final percentage = scoreHistory.isNotEmpty
                  ? (entry.value / scoreHistory.length * 100)
                  : 0.0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 60,
                      child: Text(
                        entry.key,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: Colors.grey[600],
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.amber),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionsCard(List<String> suggestions) {
    return Card(
      color: Colors.grey[800],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recommandations',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            if (suggestions.isEmpty)
              const Text(
                'Continuez comme ça ! Vous progressez bien.',
                style: TextStyle(color: Colors.green),
              )
            else
              ...suggestions.map((suggestion) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb,
                            color: Colors.amber, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            suggestion,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  double _calculateStandardDeviation() {
    if (scoreHistory.isEmpty) return 0.0;

    final scores = scoreHistory.map((e) => e['score'] as int).toList();
    final mean = scores.reduce((a, b) => a + b) / scores.length;
    final variance = scores
            .map((score) => (score - mean) * (score - mean))
            .reduce((a, b) => a + b) /
        scores.length;
    return sqrt(variance);
  }

  String _getTrend() {
    if (scoreHistory.length < 5) return 'Insuffisant de données';

    final recent = scoreHistory.take(5).map((e) => e['score'] as int).toList();
    final older =
        scoreHistory.skip(5).take(5).map((e) => e['score'] as int).toList();

    if (older.isEmpty) return 'Nouveau joueur';

    final recentAvg = recent.reduce((a, b) => a + b) / recent.length;
    final olderAvg = older.reduce((a, b) => a + b) / older.length;

    if (recentAvg > olderAvg * 1.1) return '📈 En progression';
    if (recentAvg < olderAvg * 0.9) return '📉 En baisse';
    return '📊 Stable';
  }

  String _getAchievementName(String achievement) {
    switch (achievement) {
      case 'first_score':
        return 'Premier Score';
      case 'score_10':
        return 'Débutant';
      case 'score_25':
        return 'Amateur';
      case 'score_50':
        return 'Confirmé';
      case 'score_100':
        return 'Expert';
      case 'score_200':
        return 'Maître';
      case 'score_500':
        return 'Légende';
      case 'streak_5':
        return 'Série de 5';
      case 'streak_10':
        return 'Série de 10';
      case 'streak_20':
        return 'Série de 20';
      case 'perfect_game':
        return 'Jeu Parfait';
      case 'daily_player':
        return 'Joueur Quotidien';
      default:
        return achievement;
    }
  }

  String _getAchievementDescription(String achievement) {
    switch (achievement) {
      case 'first_score':
        return 'Marquez votre premier point';
      case 'score_10':
        return 'Atteignez 10 points';
      case 'score_25':
        return 'Atteignez 25 points';
      case 'score_50':
        return 'Atteignez 50 points';
      case 'score_100':
        return 'Atteignez 100 points';
      case 'score_200':
        return 'Atteignez 200 points';
      case 'score_500':
        return 'Atteignez 500 points';
      case 'streak_5':
        return 'Jouez 5 parties consécutives';
      case 'streak_10':
        return 'Jouez 10 parties consécutives';
      case 'streak_20':
        return 'Jouez 20 parties consécutives';
      case 'perfect_game':
        return 'Terminez une partie sans erreur';
      case 'daily_player':
        return 'Jouez tous les jours';
      default:
        return 'Achievement débloqué';
    }
  }
}
