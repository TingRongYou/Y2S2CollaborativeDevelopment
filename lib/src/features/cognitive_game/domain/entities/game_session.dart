import 'package:cloud_firestore/cloud_firestore.dart';

class GameSession {
  final String id;
  final String userId;
  final String gameType; // "memory" or "quiz"
  final int score;
  final DateTime playedAt;

  GameSession({
    required this.id,
    required this.userId,
    required this.gameType,
    required this.score,
    required this.playedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'gameType': gameType,
      'score': score,
      'playedAt': Timestamp.fromDate(playedAt),
    };
  }

  factory GameSession.fromMap(Map<String, dynamic> map, String docId) {
    return GameSession(
      id: docId,
      userId: map['userId'] ?? '',
      gameType: map['gameType'] ?? 'unknown',
      score: map['score'] ?? 0,
      playedAt: (map['playedAt'] as Timestamp).toDate(),
    );
  }
}
