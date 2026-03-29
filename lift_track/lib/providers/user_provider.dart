// lib/providers/user_provider.dart

import 'package:flutter/foundation.dart';
import '../models/hive_models.dart';
import '../repositories/workout_repository.dart';
import '../services/hive_service.dart';

class UserProvider extends ChangeNotifier {
  final UserRepository _repo = UserRepository();
  final BodyWeightRepository _bwRepo = BodyWeightRepository();
  List<UserModel> _users = [];
  UserModel? _activeUser;

  List<UserModel> get users => _users;
  UserModel? get activeUser => _activeUser;
  String? get activeUserId => _activeUser?.id;

  Future<void> init() async {
    _users = _repo.getAll();
    final savedId = HiveService.activeUserId;
    if (savedId != null) {
      _activeUser = _repo.getById(savedId);
    }
    if (_activeUser == null && _users.isNotEmpty) {
      _activeUser = _users.first;
    }
    notifyListeners();
  }

  Future<void> setActiveUser(UserModel user) async {
    _activeUser = user;
    await HiveService.setActiveUserId(user.id);
    notifyListeners();
  }

  Future<UserModel> createUser(String name, {double? bodyWeight}) async {
    final user = await _repo.create(name, bodyWeight: bodyWeight);
    _users = _repo.getAll();
    notifyListeners();
    return user;
  }

  Future<void> updateUser(UserModel user) async {
    await _repo.update(user);
    _users = _repo.getAll();
    if (_activeUser?.id == user.id) _activeUser = user;
    notifyListeners();
  }

  Future<void> deleteUser(String id) async {
    await _repo.delete(id);
    _users = _repo.getAll();
    if (_activeUser?.id == id) {
      _activeUser = _users.isNotEmpty ? _users.first : null;
    }
    notifyListeners();
  }

  // ── Body weight tracking ────────────────────────────────────────
  List<BodyWeightEntryModel> getBodyWeightHistory(String userId) =>
      _bwRepo.getByUser(userId);

  BodyWeightEntryModel? getLatestBodyWeight(String userId) =>
      _bwRepo.getLatest(userId);

  Future<void> logBodyWeight(String userId, double weight, {String? notes}) async {
    await _bwRepo.create(userId: userId, weight: weight, notes: notes);
    // Also update user's current body weight
    final user = _repo.getById(userId);
    if (user != null) {
      user.bodyWeight = weight;
      await _repo.update(user);
      if (_activeUser?.id == userId) _activeUser = user;
    }
    notifyListeners();
  }

  Future<void> deleteBodyWeightEntry(String id) async {
    await _bwRepo.delete(id);
    notifyListeners();
  }
}
