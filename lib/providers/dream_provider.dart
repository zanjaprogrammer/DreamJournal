import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../models/dream_entry.dart';
import '../services/storage_service.dart';
import '../services/firestore_service.dart';
import '../services/gamification_service.dart';

class DreamProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  final FirestoreService _firestoreService = FirestoreService();
  final GamificationService _gamificationService = GamificationService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<DreamEntry> _dreams = [];
  int _streak = 0;
  StreamSubscription<List<DreamEntry>>? _firestoreSubscription;
  bool _isCloudSynced = false;

  List<DreamEntry> get dreams {
    _dreams.sort((a, b) => b.date.compareTo(a.date));
    return _dreams;
  }

  int get streak => _streak;
  bool get isCloudSynced => _isCloudSynced;

  DreamProvider() {
    // Listen to auth state changes
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        _switchToCloudStorage();
      } else {
        _switchToLocalStorage();
      }
    });
  }

  Future<void> loadDreams() async {
    await _storageService.init();
    
    // Check if user is logged in
    if (_auth.currentUser != null) {
      _switchToCloudStorage();
    } else {
      _dreams = _storageService.getDreams();
      await _updateStreak();
      notifyListeners();
    }
  }

  void _switchToCloudStorage() {
    _isCloudSynced = true;
    
    // Cancel any existing subscription
    _firestoreSubscription?.cancel();
    
    // Listen to Firestore stream
    _firestoreSubscription = _firestoreService.getDreamsStream()?.listen((cloudDreams) {
      _dreams = cloudDreams;
      _updateStreak();
      notifyListeners();
    });
  }

  void _switchToLocalStorage() {
    _isCloudSynced = false;
    
    // Cancel Firestore subscription
    _firestoreSubscription?.cancel();
    
    // Load from local storage
    _dreams = _storageService.getDreams();
    _updateStreak();
    notifyListeners();
  }

  Future<void> _updateStreak() async {
    try {
      _streak = await _gamificationService.calculateStreak(_dreams);
    } catch (e) {
      debugPrint('Error calculating streak: $e');
      _streak = 0;
    }
  }

  Future<void> addDream(DreamEntry dream) async {
    if (_isCloudSynced) {
      await _firestoreService.addDream(dream);
      // Firestore listener will update _dreams automatically
    } else {
      await _storageService.addDream(dream);
      _dreams = _storageService.getDreams();
      await _updateStreak();
      notifyListeners();
    }
  }

  Future<void> updateDream(DreamEntry dream) async {
    if (_isCloudSynced) {
      await _firestoreService.updateDream(dream);
      // Firestore listener will update _dreams automatically
    } else {
      await _storageService.updateDream(dream);
      _dreams = _storageService.getDreams();
      await _updateStreak();
      notifyListeners();
    }
  }

  Future<void> deleteDream(String id) async {
    if (_isCloudSynced) {
      await _firestoreService.deleteDream(id);
      // Firestore listener will update _dreams automatically
    } else {
      await _storageService.deleteDream(id);
      _dreams = _storageService.getDreams();
      await _updateStreak();
      notifyListeners();
    }
  }

  // Migrate local dreams to cloud (call this after first login)
  Future<void> migrateToCloud() async {
    if (!_isCloudSynced) return;
    
    final localDreams = _storageService.getDreams();
    if (localDreams.isNotEmpty) {
      await _firestoreService.migrateLocalDreams(localDreams);
      debugPrint('Migrated ${localDreams.length} dreams to cloud');
    }
  }

  @override
  void dispose() {
    _firestoreSubscription?.cancel();
    super.dispose();
  }
}
