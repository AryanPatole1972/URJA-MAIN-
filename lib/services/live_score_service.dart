import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/match_model.dart';

class LiveScoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // This is the only service that still uses Firestore for real-time updates
  
  // Get live scores for a match
  Stream<String?> getLiveScore(String matchId) {
    return _firestore
      .collection('liveScores')
      .doc(matchId)
      .snapshots()
      .map((snapshot) => snapshot.data()?['score'] as String?);
  }
  
  // Update live score
  Future<void> updateLiveScore(String matchId, String score) async {
    try {
      await _firestore
        .collection('liveScores')
        .doc(matchId)
        .set({
          'score': score,
          'updatedAt': FieldValue.serverTimestamp()
        }, SetOptions(merge: true));
    } catch (e) {
      print('Update live score error: $e');
      throw e;
    }
  }
  
  // Get all live scores
  Stream<Map<String, String>> getAllLiveScores() {
    return _firestore
      .collection('liveScores')
      .snapshots()
      .map((snapshot) {
        Map<String, String> scores = {};
        for (var doc in snapshot.docs) {
          scores[doc.id] = doc.data()['score'] as String? ?? '';
        }
        return scores;
      });
  }
}