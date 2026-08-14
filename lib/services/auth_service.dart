import 'package:flutter/foundation.dart';

class UserAccount {
  final String id;
  final String name;
  final String role; // Farmer, Processor, Distributor, Retailer, Regulator
  final String organization;

  UserAccount({
    required this.id,
    required this.name,
    required this.role,
    required this.organization,
  });
}

class AuthService extends ChangeNotifier {
  static final List<UserAccount> demoUsers = [
    UserAccount(
      id: 'USR-FARMER-01',
      name: 'Rahul Patil',
      role: 'Farmer',
      organization: 'Kopargaon Farm',
    ),
    UserAccount(
      id: 'USR-PROCESSOR-01',
      name: 'Anita Sharma',
      role: 'Processor',
      organization: 'ABC Processing Unit',
    ),
    UserAccount(
      id: 'USR-DISTRIBUTOR-01',
      name: 'Vikram Singh',
      role: 'Distributor',
      organization: 'XYZ Logistics Hub',
    ),
    UserAccount(
      id: 'USR-RETAILER-01',
      name: 'Sanjay Mehta',
      role: 'Retailer',
      organization: 'FreshMart Supermarket',
    ),
    UserAccount(
      id: 'USR-REGULATOR-01',
      name: 'Dr. Aris',
      role: 'Regulator',
      organization: 'Food Safety Authority',
    ),
  ];

  late UserAccount _currentUser;
  UserAccount get currentUser => _currentUser;

  AuthService() {
    _currentUser = demoUsers.first;
  }

  void switchUser(UserAccount newUser) {
    _currentUser = newUser;
    notifyListeners();
  }

  bool canCreateBatch() {
    return currentUser.role == 'Farmer' || currentUser.role == 'Processor';
  }

  bool canRecordCheckpoint(String batchOwnerOrg) {
    if (currentUser.role == 'Regulator') return true;
    return true; // Any custodian in supply chain can record checkpoint when handed over
  }

  bool canSplitBatch() {
    return currentUser.role == 'Processor' || currentUser.role == 'Farmer';
  }

  bool canMergeBatch() {
    return currentUser.role == 'Processor';
  }

  bool canInitiateRecall() {
    return currentUser.role == 'Regulator' || currentUser.role == 'Farmer' || currentUser.role == 'Processor';
  }
}
