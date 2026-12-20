import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Model data akun yang didaftarkan oleh user
class RegisteredUser {
  final String email;
  final String password;
  final String role; // 'claimer' | 'resto'
  final String name;
  final String? phone;
  final String? category;
  final String? address;
  final String? date; // format ISO-8601
  final String? preferredTime; // format HH:mm
  final int dailyQuota;
  final List<String> interests;
  final bool isVolunteer;

  String get id => email.toLowerCase();

  const RegisteredUser({
    required this.email,
    required this.password,
    required this.role,
    required this.name,
    this.phone,
    this.category,
    this.address,
    this.date,
    this.preferredTime,
    this.dailyQuota = 3,
    this.interests = const [],
    this.isVolunteer = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'password': password,
      'role': role,
      'name': name,
      'phone': phone,
      'category': category,
      'address': address,
      'date': date,
      'preferredTime': preferredTime,
      'dailyQuota': dailyQuota,
      'interests': interests,
      'isVolunteer': isVolunteer,
    };
  }

  factory RegisteredUser.fromMap(Map<String, dynamic> map) {
    final rawInterests = map['interests'];
    return RegisteredUser(
      email: map['email'] as String? ?? '',
      password: map['password'] as String? ?? '',
      role: map['role'] as String? ?? 'claimer',
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String?,
      category: map['category'] as String?,
      address: map['address'] as String?,
      date: map['date'] as String?,
      preferredTime: map['preferredTime'] as String?,
      dailyQuota: map['dailyQuota'] as int? ?? 3,
      interests: rawInterests is List
          ? rawInterests.map((e) => e.toString()).toList()
          : const [],
      isVolunteer: map['isVolunteer'] as bool? ?? false,
    );
  }
}

/// Implementasi sessionStorage dengan persistent storage (SharedPreferences)
class SessionStorage {
  static final Map<String, dynamic> _storage = {};
  static SharedPreferences? _prefs;
  static bool _initialized = false;

  /// Inisialisasi awal saat aplikasi dijalankan (sebelum runApp)
  static Future<void> init() async {
    if (_initialized) return;
    try {
      _prefs = await SharedPreferences.getInstance();
      final keys = _prefs?.getKeys() ?? {};
      for (final key in keys) {
        final val = _prefs?.get(key);
        if (val is String) {
          final trimmed = val.trim();
          if ((trimmed.startsWith('{') && trimmed.endsWith('}')) ||
              (trimmed.startsWith('[') && trimmed.endsWith(']'))) {
            try {
              _storage[key] = jsonDecode(trimmed);
              continue;
            } catch (_) {
              // Jika bukan JSON valid, gunakan string aslinya
            }
          }
        }
        if (val != null) {
          _storage[key] = val;
        }
      }
      _initialized = true;
    } catch (e) {
      debugPrint('[SessionStorage] SharedPreferences init error: $e');
    }
  }

  /// Simpan data ke memory & persistent storage
  static void setItem(String key, dynamic value) {
    _storage[key] = value;
    try {
      if (_prefs != null) {
        if (value is String) {
          _prefs!.setString(key, value);
        } else if (value is bool) {
          _prefs!.setBool(key, value);
        } else if (value is int) {
          _prefs!.setInt(key, value);
        } else if (value is double) {
          _prefs!.setDouble(key, value);
        } else {
          _prefs!.setString(key, jsonEncode(value));
        }
      }
    } catch (e) {
      debugPrint('[SessionStorage] setItem error: $e');
    }
  }

  /// Ambil data dari storage
  static dynamic getItem(String key) {
    return _storage[key];
  }

  /// Hapus satu item
  static void removeItem(String key) {
    _storage.remove(key);
    try {
      _prefs?.remove(key);
    } catch (_) {}
  }

  /// Bersihkan seluruh data
  static void clear() {
    _storage.clear();
    try {
      _prefs?.clear();
    } catch (_) {}
  }

  static bool containsKey(String key) {
    return _storage.containsKey(key);
  }

  static Map<String, dynamic> getAll() {
    return Map.unmodifiable(_storage);
  }
}

/// Helper Otentikasi Berbasis SessionStorage
class RebiteAuthSession {
  // Akun Default
  static const String defaultClaimerEmail = 'admin@rebite.com';
  static const String defaultClaimerPassword = '12345678';

  static const String defaultRestoEmail = 'adminResto@rebite.com';
  static const String defaultRestoPassword = '12345678';

  static const String _usersListKey = 'rebite_registered_users_list';

  /// Inisialisasi daftar user bawaan jika belum ada
  static void _ensureInitialized() {
    if (!SessionStorage.containsKey(_usersListKey)) {
      final initialUsers = <String, Map<String, dynamic>>{
        defaultClaimerEmail.toLowerCase(): const RegisteredUser(
          email: defaultClaimerEmail,
          password: defaultClaimerPassword,
          role: 'claimer',
          name: 'Admin Claimer Demo',
          phone: '081234567890',
          dailyQuota: 3,
          interests: ['Karbo & Lauk', 'Roti & Pastry'],
        ).toMap(),
        defaultRestoEmail.toLowerCase(): const RegisteredUser(
          email: defaultRestoEmail,
          password: defaultRestoPassword,
          role: 'resto',
          name: 'Admin Resto Demo',
          category: 'Restoran / Rumah Makan',
          address: 'Jl. Pemuda No. 10, Medan',
          dailyQuota: 20,
          interests: ['Donasi Tunawisma', 'Diskon Surplus'],
        ).toMap(),
      };
      SessionStorage.setItem(_usersListKey, initialUsers);
    }
  }

  /// Pendaftaran User Baru ke sessionStorage
  static bool registerUser(RegisteredUser user) {
    _ensureInitialized();
    final usersMap = Map<String, dynamic>.from(
      SessionStorage.getItem(_usersListKey) as Map? ?? {},
    );

    final cleanEmail = user.email.trim().toLowerCase();
    usersMap[cleanEmail] = user.toMap();
    SessionStorage.setItem(_usersListKey, usersMap);

    // Simpan juga secara individual
    SessionStorage.setItem('user_$cleanEmail', user.toMap());
    return true;
  }

  /// Mengecek apakah email sudah terdaftar
  static bool isEmailRegistered(String email) {
    _ensureInitialized();
    final usersMap = Map<String, dynamic>.from(
      SessionStorage.getItem(_usersListKey) as Map? ?? {},
    );
    return usersMap.containsKey(email.trim().toLowerCase());
  }

  /// Validasi Login (Mendukung Akun Default & Akun Baru dari sessionStorage)
  static bool validateLogin(String email, String password, {String? role}) {
    _ensureInitialized();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPassword = password.trim();

    // Cek dari sessionStorage (sudah mencakup akun default dari _ensureInitialized)
    final usersMap = Map<String, dynamic>.from(
      SessionStorage.getItem(_usersListKey) as Map? ?? {},
    );

    if (usersMap.containsKey(cleanEmail)) {
      final userData = Map<String, dynamic>.from(usersMap[cleanEmail] as Map);
      final registeredUser = RegisteredUser.fromMap(userData);

      if (registeredUser.password == cleanPassword) {
        if (role == null || registeredUser.role == role) {
          SessionStorage.setItem('current_logged_user', registeredUser.toMap());
          return true;
        }
      }
    }

    return false;
  }

  /// Mengambil seluruh daftar user dari sessionStorage
  static List<RegisteredUser> getAllUsers() {
    _ensureInitialized();
    final usersMap = Map<String, dynamic>.from(
      SessionStorage.getItem(_usersListKey) as Map? ?? {},
    );
    return usersMap.values
        .whereType<Map>()
        .map((e) => RegisteredUser.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Mengambil data user berdasarkan email
  static RegisteredUser? getUser(String email) {
    _ensureInitialized();
    final cleanEmail = email.trim().toLowerCase();
    final usersMap = Map<String, dynamic>.from(
      SessionStorage.getItem(_usersListKey) as Map? ?? {},
    );

    if (usersMap.containsKey(cleanEmail)) {
      final userData = Map<String, dynamic>.from(usersMap[cleanEmail] as Map);
      return RegisteredUser.fromMap(userData);
    }
    return null;
  }
}

/// Provider autentikasi yang mengelola state login/register berbasis SessionStorage
class AuthProvider extends ChangeNotifier {
  String _selectedRole = 'claimer'; // State String ('claimer' | 'resto')
  bool _rememberMe = true; // State bool
  bool _obscurePassword = true; // State bool
  bool _partnerAutoAccept = true; // State bool (Switch khusus Mitra)
  String? _errorMessage; // State String?
  RegisteredUser? _currentPerson; // State Object RegisteredUser

  // State List<RegisteredUser> yang dimuat dari SessionStorage (single source of truth)
  final List<RegisteredUser> _people = [];

  AuthProvider() {
    _loadPeopleFromSession();
  }

  void _loadPeopleFromSession() {
    _people
      ..clear()
      ..addAll(RebiteAuthSession.getAllUsers());
  }

  String get selectedRole => _selectedRole;
  bool get rememberMe => _rememberMe;
  bool get obscurePassword => _obscurePassword;
  bool get partnerAutoAccept => _partnerAutoAccept;
  String? get errorMessage => _errorMessage;
  RegisteredUser? get currentPerson => _currentPerson;
  List<RegisteredUser> get people => List.unmodifiable(_people);

  /// Mengambil daftar RegisteredUser sesuai peran ('claimer' atau 'resto')
  List<RegisteredUser> peopleByRole(String role) =>
      _people.where((p) => p.role == role).toList();

  void setRole(String role) {
    if (_selectedRole == role) return;
    _selectedRole = role;
    _errorMessage = null;
    notifyListeners();
  }

  void toggleRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void setPartnerAutoAccept(bool value) {
    _partnerAutoAccept = value;
    notifyListeners();
  }

  void setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Validasi login dan simpan objek RegisteredUser yang sedang aktif
  bool login({
    required String email,
    required String password,
    required String role,
  }) {
    final cleanEmail = email.trim();
    final cleanPass = password.trim();

    if (cleanEmail.isEmpty || cleanPass.isEmpty) {
      _errorMessage = role == 'resto'
          ? 'Harap isi email restoran dan kata sandi.'
          : 'Harap isi email dan kata sandi.';
      notifyListeners();
      return false;
    }

    final isAuthValid = RebiteAuthSession.validateLogin(
      cleanEmail,
      cleanPass,
      role: role,
    );

    if (!isAuthValid) {
      final defaultHint = role == 'resto'
          ? '${RebiteAuthSession.defaultRestoEmail} / ${RebiteAuthSession.defaultRestoPassword}'
          : '${RebiteAuthSession.defaultClaimerEmail} / ${RebiteAuthSession.defaultClaimerPassword}';
      _errorMessage = 'Email atau kata sandi salah!\nGunakan: $defaultHint';
      notifyListeners();
      return false;
    }

    // Ambil RegisteredUser dari SessionStorage & sinkronkan ke list lokal
    final stored = RebiteAuthSession.getUser(cleanEmail);
    final user = stored ??
        RegisteredUser(
          name: role == 'resto' ? 'Mitra Restoran' : 'Claimer ReBite',
          email: cleanEmail,
          password: cleanPass,
          role: role,
        );

    final existingIdx = _people.indexWhere(
      (p) => p.email.toLowerCase() == cleanEmail.toLowerCase(),
    );
    if (existingIdx != -1) {
      _currentPerson = _people[existingIdx];
    } else {
      _people.add(user);
      _currentPerson = user;
    }

    _errorMessage = null;
    notifyListeners();
    return true;
  }

  /// Mendaftarkan objek RegisteredUser baru ke `List<RegisteredUser>` & SessionStorage
  bool registerPerson(RegisteredUser user) {
    if (RebiteAuthSession.isEmailRegistered(user.email)) {
      _errorMessage = 'Email ${user.email} sudah terdaftar dalam sesi ini!';
      notifyListeners();
      return false;
    }

    RebiteAuthSession.registerUser(user);
    _people.add(user);
    _currentPerson = user;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  void logout() {
    _currentPerson = null;
    _errorMessage = null;
    notifyListeners();
  }
}
