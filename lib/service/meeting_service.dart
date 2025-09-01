import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:video_call/data/models/ice_candidate_model.dart';
import 'package:video_call/data/models/participant.dart';
import 'package:video_call/data/models/session_description.dart';

class MeetingService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createRoom(String roomId, Participant me) async {
    final roomRef = _firestore.collection('rooms').doc(roomId);

    await roomRef.set({
      'createdAt': DateTime.now().toIso8601String(),
      'active': true,
      'participants': {me.uid: me.toMap()},
    });
  }

  Future<bool> isExistRoom(String roomId) {
    try {
      return _firestore
          .collection('rooms')
          .doc(roomId)
          .get()
          .then((doc) => doc.exists);
    } catch (e) {
      log(e.toString());
    }

    return Future.value(false);
  }

  Future<void> joinRoom(String roomId, Participant me) async {
    final roomRef = _firestore.collection('rooms').doc(roomId);
    await roomRef.update({'participants.${me.uid}': me.toMap()});
  }

  Future<void> leaveRoom(String roomId, String uid) async {
    final roomRef = _firestore.collection('rooms').doc(roomId);

    await _firestore.runTransaction((transaction) async {
      final snap = await transaction.get(roomRef);
      if (!snap.exists) return;

      final data = snap.data() as Map<String, dynamic>;
      final participants = Map<String, dynamic>.from(
        data['participants'] ?? {},
      );

      // Remove participant
      participants.remove(uid);

      if (participants.isEmpty) {
        // Last person leaving → delete or mark inactive
        transaction.update(roomRef, {
          'participants': participants,
          'active': false,
        });
      } else {
        transaction.update(roomRef, {'participants': participants});
      }
    });
  }

  Stream<List<Participant>> listenParticipants(String roomId) {
    return _firestore.collection('rooms').doc(roomId).snapshots().map((snap) {
      final data = snap.data();
      if (data == null || data['participants'] == null) return [];
      final participantsMap = Map<String, dynamic>.from(data['participants']);
      return participantsMap.values
          .map((p) => Participant.fromMap(Map<String, dynamic>.from(p)))
          .toList();
    });
  }

  Future<void> addOffer(String roomId, SessionDescription offer) async {
    await _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('offers')
        .doc('${offer.from}_${offer.to}')
        .set(offer.toMap());
  }

  Future<void> addAnswer(String roomId, SessionDescription answer) async {
    await _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('answers')
        .doc('${answer.from}_${answer.to}')
        .set(answer.toMap());
  }

  Future<void> addCandidate(String roomId, IceCandidateModel candidate) async {
    await _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('candidates')
        .add(candidate.toMap());
  }

  Stream<List<SessionDescription>> listenOffers(String roomId) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('offers')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => SessionDescription.fromMap(doc.data()))
              .toList(),
        );
  }

  Stream<List<SessionDescription>> listenAnswers(String roomId) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('answers')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => SessionDescription.fromMap(doc.data()))
              .toList(),
        );
  }

  Stream<List<IceCandidateModel>> listenCandidates(String roomId) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('candidates')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => IceCandidateModel.fromMap(doc.data()))
              .toList(),
        );
  }

  /// If no active participants remain, delete entire room.
  Future<void> maybeDeleteRoom(String roomId) async {
    final roomRef = _firestore.collection('rooms').doc(roomId);
    final snap = await roomRef.get();

    if (!snap.exists) return;

    final data = snap.data()!;
    final participants = Map<String, dynamic>.from(data['participants'] ?? {});

    if (participants.isEmpty || !(data['active'] ?? true)) {
      // delete subcollections first
      for (final sub in ['offers', 'answers', 'candidates']) {
        final coll = await roomRef.collection(sub).get();
        for (var doc in coll.docs) {
          await doc.reference.delete();
        }
      }
      // finally delete the room
      await roomRef.delete();
    }
  }

  // Updated portions of MeetingService
  Future<void> removeUserArtifacts(String roomId, String uid) async {
    final roomRef = _firestore.collection('rooms').doc(roomId);

    try {
      // Use batch for better performance
      WriteBatch batch = _firestore.batch();

      // Remove candidates
      final candidates = await roomRef.collection('candidates').get();
      for (var doc in candidates.docs) {
        final data = doc.data();
        if (data['from'] == uid || data['to'] == uid) {
          batch.delete(doc.reference);
        }
      }

      // Remove offers
      final offers = await roomRef.collection('offers').get();
      for (var doc in offers.docs) {
        final data = doc.data();
        if (data['from'] == uid || data['to'] == uid) {
          batch.delete(doc.reference);
        }
      }

      // Remove answers
      final answers = await roomRef.collection('answers').get();
      for (var doc in answers.docs) {
        final data = doc.data();
        if (data['from'] == uid || data['to'] == uid) {
          batch.delete(doc.reference);
        }
      }

      await batch.commit();
    } catch (e) {
      log('Error removing user artifacts: $e');
    }
  }
}
