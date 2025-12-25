import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/dream_entry.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get the user's dreams collection
  CollectionReference? _getUserDreamsCollection() {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _firestore.collection('users').doc(user.uid).collection('dreams');
  }

  // Stream of dreams (real-time sync)
  Stream<List<DreamEntry>>? getDreamsStream() {
    final collection = _getUserDreamsCollection();
    if (collection == null) return null;

    return collection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return DreamEntry(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          date: (data['date'] as Timestamp).toDate(),
          tags: List<String>.from(data['tags'] ?? []),
          isLucid: data['isLucid'] ?? false,
        );
      }).toList();
    });
  }

  // Add a dream
  Future<void> addDream(DreamEntry dream) async {
    final collection = _getUserDreamsCollection();
    if (collection == null) return;

    await collection.doc(dream.id).set({
      'title': dream.title,
      'description': dream.description,
      'date': Timestamp.fromDate(dream.date),
      'tags': dream.tags,
      'isLucid': dream.isLucid,
    });
  }

  // Update a dream
  Future<void> updateDream(DreamEntry dream) async {
    final collection = _getUserDreamsCollection();
    if (collection == null) return;

    await collection.doc(dream.id).update({
      'title': dream.title,
      'description': dream.description,
      'date': Timestamp.fromDate(dream.date),
      'tags': dream.tags,
      'isLucid': dream.isLucid,
    });
  }

  // Delete a dream
  Future<void> deleteDream(String id) async {
    final collection = _getUserDreamsCollection();
    if (collection == null) return;

    await collection.doc(id).delete();
  }

  // Migrate local dreams to cloud (one-time)
  Future<void> migrateLocalDreams(List<DreamEntry> localDreams) async {
    final collection = _getUserDreamsCollection();
    if (collection == null) return;

    for (var dream in localDreams) {
      await collection.doc(dream.id).set({
        'title': dream.title,
        'description': dream.description,
        'date': Timestamp.fromDate(dream.date),
        'tags': dream.tags,
        'isLucid': dream.isLucid,
      });
    }
  }
}
