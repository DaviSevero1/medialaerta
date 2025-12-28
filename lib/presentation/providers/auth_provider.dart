import 'package:flutter/foundation.dart';
import '../../domain/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/constants/app_constants.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;
  bool get isCaregiver => _currentUser?.userType == AppConstants.userTypeCaregiver;
  bool get isPatient => _currentUser?.userType == AppConstants.userTypePatient;

  AuthProvider() {
    _init();
  }

  void _init() {
    try {
      _authRepository.authStateChanges.listen((user) {
        if (user != null && _currentUser != null) {
          _loadUserData(_currentUser!.id);
        }
      });
    } catch (e) {
      // Firebase não está configurado, ignorar
      debugPrint('Firebase não configurado: $e');
    }
  }

  Future<bool> signInWithPhone(String phoneNumber) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final user = await _authRepository.signInWithPhoneNumber(phoneNumber);
      
      if (user != null) {
        _currentUser = user;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Usuário não encontrado';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> createUser({
    required String phoneNumber,
    required String userType,
    String? name,
    String? linkedPatientId,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final user = await _authRepository.createUser(
        phoneNumber: phoneNumber,
        userType: userType,
        name: name,
        linkedPatientId: linkedPatientId,
      );

      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _loadUserData(String userId) async {
    try {
      final user = await _authRepository.getUserById(userId);
      if (user != null) {
        _currentUser = user;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateUser(UserModel user) async {
    try {
      await _authRepository.updateUser(user);
      _currentUser = user;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

