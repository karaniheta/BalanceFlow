import 'dart:convert';
import 'dart:math' as math;

/// Stateful in-memory backend simulator for BalanceFlow Demo Mode.
///
/// Keeps groups, members, expenses, settlements, balances, activities,
/// notifications, and user profile synchronized across all screens.
class DemoBackend {
  DemoBackend._() {
    reset();
  }

  static final DemoBackend instance = DemoBackend._();

  static const String defaultEmail = 'heta.karani@balanceflow.demo';
  static const String defaultPassword = 'demo1994';

  late bool _isAuthenticated;
  late String _currentUserId;
  late List<Map<String, dynamic>> _users;
  late List<_DemoGroup> _groups;
  late List<Map<String, dynamic>> _notifications;
  int _idCounter = 100;

  void reset() {
    _idCounter = 100;
    _isAuthenticated = true;
    _currentUserId = 'u_1';

    _users = [
      {
        'id': 'u_1',
        'fullName': 'Heta Karani',
        'email': defaultEmail,
        'handle': '@hetakarani',
        'bio': 'Splitting road trips, cafe runs & apartment tabs with zero drama.',
        'phone': '+91 98765 43210',
        'city': 'Mumbai, IN',
        
        'currency': 'INR (Rs.)',
        'splitPreference': 'Equal Split',
      },
      {
        'id': 'u_2',
        'fullName': 'Maya Kapoor',
        'email': 'maya.kapoor@balanceflow.demo',
      },
      {
        'id': 'u_3',
        'fullName': 'Rohan Verma',
        'email': 'rohan.verma@balanceflow.demo',
      },
      {
        'id': 'u_4',
        'fullName': 'Tara Nair',
        'email': 'tara.nair@balanceflow.demo',
      },
      {
        'id': 'u_5',
        'fullName': 'Kabir Joshi',
        'email': 'kabir.joshi@balanceflow.demo',
      },
      {
        'id': 'u_6',
        'fullName': 'Neha Deshmukh',
        'email': 'neha.deshmukh@balanceflow.demo',
      },
    ];

    _groups = [
      _DemoGroup(
        id: 'g_1',
        name: "Goa Road Trip '94",
        description:
            'Beach shacks, scooter rentals, fuel & sunset dinners in North Goa',
        createdById: 'u_1',
        members: [
          _DemoMember(userId: 'u_1', role: 'owner'),
          _DemoMember(userId: 'u_2', role: 'member'),
          _DemoMember(userId: 'u_3', role: 'member'),
          _DemoMember(userId: 'u_4', role: 'member'),
        ],
        expenses: [
          _DemoExpense(
            id: 'e_1',
            title: 'Beachside Shack Dinner',
            amount: 3200,
            paidById: 'u_1',
          ),
          _DemoExpense(
            id: 'e_2',
            title: 'Scooter Rentals (4 Days)',
            amount: 2400,
            paidById: 'u_2',
          ),
          _DemoExpense(
            id: 'e_3',
            title: 'Highway Fuel & Tolls',
            amount: 1600,
            paidById: 'u_3',
          ),
          _DemoExpense(
            id: 'e_4',
            title: 'Vinyl Cafe Brunch',
            amount: 1200,
            paidById: 'u_4',
          ),
        ],
        settlementHistory: [
          _DemoSettlement(
            id: 's_1',
            payerId: 'u_4',
            receiverId: 'u_1',
            amount: 450,
            settledAt: '2 days ago',
          ),
        ],
        activities: [
          {
            'id': 'a_1',
            'action': 'Added expense "Beachside Shack Dinner" (Rs. 3200)',
            'createdByName': 'Heta Karani',
            'createdAt': 'Today, 6:40 PM',
          },
          {
            'id': 'a_2',
            'action': 'Tara Nair settled Rs. 450 with Heta Karani',
            'createdByName': 'Tara Nair',
            'createdAt': '2 days ago',
          },
          {
            'id': 'a_3',
            'action': 'Added expense "Scooter Rentals (4 Days)" (Rs. 2400)',
            'createdByName': 'Maya Kapoor',
            'createdAt': '3 days ago',
          },
        ],
      ),
      _DemoGroup(
        id: 'g_2',
        name: 'Apartment 4B Utilities',
        description: 'Monthly rent split, Wi-Fi, electricity & Sunday groceries',
        createdById: 'u_1',
        members: [
          _DemoMember(userId: 'u_1', role: 'owner'),
          _DemoMember(userId: 'u_5', role: 'member'),
          _DemoMember(userId: 'u_3', role: 'member'),
        ],
        expenses: [
          _DemoExpense(
            id: 'e_5',
            title: 'Fiber Internet & Cable',
            amount: 1350,
            paidById: 'u_1',
          ),
          _DemoExpense(
            id: 'e_6',
            title: 'Organic Groceries Run',
            amount: 2100,
            paidById: 'u_5',
          ),
          _DemoExpense(
            id: 'e_7',
            title: 'Electricity Bill',
            amount: 1950,
            paidById: 'u_3',
          ),
        ],
        settlementHistory: [
          _DemoSettlement(
            id: 's_2',
            payerId: 'u_5',
            receiverId: 'u_1',
            amount: 300,
            settledAt: '5 days ago',
          ),
        ],
        activities: [
          {
            'id': 'a_4',
            'action': 'Added expense "Electricity Bill" (Rs. 1950)',
            'createdByName': 'Rohan Verma',
            'createdAt': 'Yesterday, 11:15 AM',
          },
          {
            'id': 'a_5',
            'action': 'Kabir Joshi settled Rs. 300 with Heta Karani',
            'createdByName': 'Kabir Joshi',
            'createdAt': '5 days ago',
          },
        ],
      ),
      _DemoGroup(
        id: 'g_3',
        name: 'Friday Retro Arcade Night',
        description: 'Arcade tokens, diner milkshakes, pizza slices & cab home',
        createdById: 'u_1',
        members: [
          _DemoMember(userId: 'u_1', role: 'owner'),
          _DemoMember(userId: 'u_2', role: 'member'),
          _DemoMember(userId: 'u_6', role: 'member'),
        ],
        expenses: [
          _DemoExpense(
            id: 'e_8',
            title: 'Deep Dish Pizza & Fries',
            amount: 1800,
            paidById: 'u_2',
          ),
          _DemoExpense(
            id: 'e_9',
            title: 'Arcade Tokens & Bowling',
            amount: 1500,
            paidById: 'u_1',
          ),
          _DemoExpense(
            id: 'e_10',
            title: 'Late Night Milkshakes',
            amount: 600,
            paidById: 'u_6',
          ),
        ],
        settlementHistory: [],
        activities: [
          {
            'id': 'a_6',
            'action': 'Added expense "Deep Dish Pizza & Fries" (Rs. 1800)',
            'createdByName': 'Maya Kapoor',
            'createdAt': '3 days ago',
          },
        ],
      ),
      _DemoGroup(
        id: 'g_4',
        name: 'Indie Music Fest Weekend',
        description: 'Weekend passes, Airbnb loft & festival vinyl merch',
        createdById: 'u_1',
        members: [
          _DemoMember(userId: 'u_1', role: 'owner'),
          _DemoMember(userId: 'u_4', role: 'member'),
          _DemoMember(userId: 'u_5', role: 'member'),
          _DemoMember(userId: 'u_6', role: 'member'),
        ],
        expenses: [
          _DemoExpense(
            id: 'e_11',
            title: 'Airbnb Loft Booking',
            amount: 6400,
            paidById: 'u_1',
          ),
          _DemoExpense(
            id: 'e_12',
            title: 'Shuttle & Parking',
            amount: 800,
            paidById: 'u_4',
          ),
        ],
        settlementHistory: [],
        activities: [
          {
            'id': 'a_7',
            'action': 'Added expense "Airbnb Loft Booking" (Rs. 6400)',
            'createdByName': 'Heta Karani',
            'createdAt': '4 days ago',
          },
        ],
      ),
    ];

    _notifications = [
      {
        'id': 'n_1',
        'title': 'New expense in Goa Road Trip \'94',
        'message': 'Maya Kapoor added Scooter Rentals (4 Days) for Rs. 2,400.',
        'createdAt': 'Today, 5:15 PM',
        'isRead': false,
      },
      {
        'id': 'n_2',
        'title': 'Settlement received',
        'message': 'Tara Nair paid you Rs. 450 in Goa Road Trip \'94.',
        'createdAt': '2 days ago',
        'isRead': false,
      },
      {
        'id': 'n_3',
        'title': 'Apartment 4B Utilities updated',
        'message': 'Rohan Verma logged Electricity Bill (Rs. 1,950).',
        'createdAt': '3 days ago',
        'isRead': true,
      },
      {
        'id': 'n_4',
        'title': 'Welcome to BalanceFlow 90s Edition',
        'message': 'Demo Mode is active — feel free to add expenses and settle tabs.',
        'createdAt': 'This week',
        'isRead': true,
      },
    ];
  }

  Map<String, dynamic> get currentUser => _userById(_currentUserId);

  String? getToken() {
    if (!_isAuthenticated) return null;
    return _buildDemoJwt(currentUser['email'] as String);
  }

  void saveToken(String token) {
    _isAuthenticated = token.isNotEmpty;
  }

  void clearToken() {
    _isAuthenticated = false;
  }

  String _buildDemoJwt(String email) {
    final header = base64Url.encode(utf8.encode('{"alg":"HS256","typ":"JWT"}'));
    final payload = base64Url.encode(
      utf8.encode(jsonEncode({'sub': email, 'demo': true})),
    );
    return '$header.$payload.demo_signature';
  }

  Future<dynamic> handleRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));

    final uri = Uri.parse(endpoint);
    final path = uri.path;

    // --- Auth ---
    if (method == 'POST' && path == '/api/auth/login') {
      final email = (body?['email']?.toString().trim() ?? '');
      if (email.isNotEmpty) {
        final existing = _users.where(
          (u) => (u['email'] as String).toLowerCase() == email.toLowerCase(),
        );
        if (existing.isNotEmpty) {
          _currentUserId = existing.first['id'] as String;
        } else {
          // Keep Heta's curated demo groups visible while updating email if custom
          currentUser['email'] = email;
        }
      }
      _isAuthenticated = true;
      return {'token': getToken(), 'user': Map<String, dynamic>.from(currentUser)};
    }

    if (method == 'POST' && path == '/api/auth/register') {
      final fullName = (body?['fullName']?.toString().trim() ?? '');
      final email = (body?['email']?.toString().trim() ?? '');
      if (fullName.isNotEmpty) {
        currentUser['fullName'] = fullName;
      }
      if (email.isNotEmpty) {
        currentUser['email'] = email;
      }
      return {'message': 'Registration successful'};
    }

    if (method == 'POST' &&
        (path == '/api/auth/send-otp' ||
            path == '/api/auth/verify-otp' ||
            path == '/api/auth/reset-password')) {
      return {'ok': true};
    }

    // --- Profile ---
    if (method == 'GET' &&
        (path == '/api/users/profile' || path == '/api/profile')) {
      return _buildProfilePayload();
    }

    if (method == 'PUT' &&
        (path == '/api/users/profile' || path == '/api/profile')) {
      final fullName = body?['fullName']?.toString().trim() ?? '';
      if (fullName.isNotEmpty) {
        currentUser['fullName'] = fullName;
      }
      return _buildProfilePayload();
    }

    if (method == 'POST' && path == '/api/users/change-password') {
      return {'ok': true};
    }

    // --- Dashboard & Notifications ---
    if (method == 'GET' && path == '/api/dashboard') {
      return _dashboardSummary();
    }

    if (method == 'GET' && path == '/api/dashboard/stats') {
      return _dashboardStats();
    }

    if (method == 'GET' && path == '/api/notifications') {
      return {
        'notifications':
            _notifications.map((n) => Map<String, dynamic>.from(n)).toList(),
      };
    }

    final notifReadMatch =
        RegExp(r'^/api/notifications/([^/]+)/read$').firstMatch(path);
    if (method == 'PATCH' && notifReadMatch != null) {
      final id = notifReadMatch.group(1)!;
      for (final n in _notifications) {
        if (n['id'] == id) {
          n['isRead'] = true;
        }
      }
      return {'ok': true};
    }

    if (method == 'PATCH' && path == '/api/notifications/read-all') {
      for (final n in _notifications) {
        n['isRead'] = true;
      }
      return {'ok': true};
    }

    // --- Search ---
    if (method == 'GET' && path == '/api/search/groups') {
      final q = (uri.queryParameters['q'] ?? '').trim().toLowerCase();
      final filtered = _groups
          .where(
            (g) =>
                q.isEmpty ||
                g.name.toLowerCase().contains(q) ||
                g.description.toLowerCase().contains(q),
          )
          .map(_serializeGroupSummary)
          .toList();
      return {'groups': filtered};
    }

    if (method == 'GET' && path == '/api/search/users') {
      final q = (uri.queryParameters['q'] ?? '').trim().toLowerCase();
      final filtered = _users
          .where(
            (u) =>
                q.isEmpty ||
                (u['fullName'] as String).toLowerCase().contains(q) ||
                (u['email'] as String).toLowerCase().contains(q),
          )
          .map((u) => Map<String, dynamic>.from(u))
          .toList();
      return {'users': filtered};
    }

    // --- Groups Collection ---
    if (method == 'GET' &&
        (path == '/api/groups/my-groups' || path == '/api/groups')) {
      return {'groups': _groups.map(_serializeGroupSummary).toList()};
    }

    if (method == 'POST' && path == '/api/groups') {
      final name = (body?['name']?.toString().trim() ?? 'New Group');
      final description = (body?['description']?.toString().trim() ?? '');
      final id = 'g_${++_idCounter}';
      final group = _DemoGroup(
        id: id,
        name: name,
        description: description,
        createdById: _currentUserId,
        members: [_DemoMember(userId: _currentUserId, role: 'owner')],
        expenses: [],
        settlementHistory: [],
        activities: [
          {
            'id': 'a_${++_idCounter}',
            'action': 'Created group "$name"',
            'createdByName': currentUser['fullName'],
            'createdAt': 'Just now',
          },
        ],
      );
      _groups.insert(0, group);
      _addNotification(
        'Group created',
        'You started "$name". Add members and expenses anytime!',
      );
      return _serializeGroupSummary(group);
    }

    // --- Group Sub-resources ---
    final groupMatch = RegExp(r'^/api/groups/([^/]+)(/.*)?$').firstMatch(path);
    if (groupMatch != null) {
      final groupId = groupMatch.group(1)!;
      final subPath = groupMatch.group(2) ?? '';
      final group = _findGroup(groupId);

      if (subPath.isEmpty) {
        if (method == 'GET') {
          return _serializeGroupSummary(group);
        }
        if (method == 'DELETE') {
          _groups.removeWhere((g) => g.id == groupId);
          _addNotification('Group deleted', 'Removed "${group.name}".');
          return {'ok': true};
        }
      }

      if (subPath == '/leave' && method == 'POST') {
        _groups.removeWhere((g) => g.id == groupId);
        _addNotification('Left group', 'You left "${group.name}".');
        return {'ok': true};
      }

      if (subPath == '/members') {
        if (method == 'GET') {
          return {'members': _serializeMembers(group)};
        }
        if (method == 'POST') {
          final email = (body?['email']?.toString().trim() ?? '');
          final user = _findOrCreateUserByEmail(email);
          final alreadyInGroup =
              group.members.any((m) => m.userId == user['id']);
          if (!alreadyInGroup) {
            group.members.add(
              _DemoMember(userId: user['id'] as String, role: 'member'),
            );
            group.activities.insert(0, {
              'id': 'a_${++_idCounter}',
              'action': 'Added ${user['fullName']} to the group',
              'createdByName': currentUser['fullName'],
              'createdAt': 'Just now',
            });
            _addNotification(
              'Member added to ${group.name}',
              '${user['fullName']} joined the group.',
            );
          }
          return {'members': _serializeMembers(group)};
        }
      }

      final memberMatch = RegExp(r'^/members/([^/]+)$').firstMatch(subPath);
      if (memberMatch != null && method == 'DELETE') {
        final userId = memberMatch.group(1)!;
        final user = _userById(userId);
        group.members.removeWhere((m) => m.userId == userId);
        group.activities.insert(0, {
          'id': 'a_${++_idCounter}',
          'action': 'Removed ${user['fullName']} from the group',
          'createdByName': currentUser['fullName'],
          'createdAt': 'Just now',
        });
        return {'ok': true};
      }

      if (subPath == '/expenses') {
        if (method == 'GET') {
          return {'expenses': _serializeExpenses(group)};
        }
        if (method == 'POST') {
          final title = (body?['title']?.toString().trim() ?? 'Expense');
          final amount = _toNum(body?['amount']);
          group.expenses.insert(
            0,
            _DemoExpense(
              id: 'e_${++_idCounter}',
              title: title,
              amount: amount.toDouble(),
              paidById: _currentUserId,
            ),
          );
          group.activities.insert(0, {
            'id': 'a_${++_idCounter}',
            'action':
                'Added expense "$title" (Rs. ${amount.toStringAsFixed(0)})',
            'createdByName': currentUser['fullName'],
            'createdAt': 'Just now',
          });
          _addNotification(
            'New expense in ${group.name}',
            '${currentUser['fullName']} added $title (Rs. ${amount.toStringAsFixed(0)}).',
          );
          return {'expenses': _serializeExpenses(group)};
        }
      }

      final expenseMatch = RegExp(r'^/expenses/([^/]+)$').firstMatch(subPath);
      if (expenseMatch != null) {
        final expenseId = expenseMatch.group(1)!;
        if (method == 'PATCH') {
          final title = body?['title']?.toString().trim();
          final amount = body?['amount'];
          for (final e in group.expenses) {
            if (e.id == expenseId) {
              if (title != null && title.isNotEmpty) e.title = title;
              if (amount != null) e.amount = _toNum(amount).toDouble();
              group.activities.insert(0, {
                'id': 'a_${++_idCounter}',
                'action':
                    'Updated expense "${e.title}" (Rs. ${e.amount.toStringAsFixed(0)})',
                'createdByName': currentUser['fullName'],
                'createdAt': 'Just now',
              });
            }
          }
          return {'expenses': _serializeExpenses(group)};
        }
        if (method == 'DELETE') {
          final target = group.expenses
              .where((e) => e.id == expenseId)
              .map((e) => e.title)
              .firstOrNull;
          group.expenses.removeWhere((e) => e.id == expenseId);
          if (target != null) {
            group.activities.insert(0, {
              'id': 'a_${++_idCounter}',
              'action': 'Deleted expense "$target"',
              'createdByName': currentUser['fullName'],
              'createdAt': 'Just now',
            });
          }
          return {'ok': true};
        }
      }

      if (subPath == '/balances' && method == 'GET') {
        return {'balances': _computeBalances(group)};
      }

      if (subPath == '/settlements') {
        if (method == 'GET') {
          return {'settlements': _computeSuggestedSettlements(group)};
        }
        if (method == 'POST') {
          final payerId = body?['payerId']?.toString() ?? '';
          final receiverId = body?['receiverId']?.toString() ?? '';
          final amount = _toNum(body?['amount']).toDouble();
          group.settlementHistory.insert(
            0,
            _DemoSettlement(
              id: 's_${++_idCounter}',
              payerId: payerId,
              receiverId: receiverId,
              amount: amount,
              settledAt: 'Just now',
            ),
          );
          final payerName = _userById(payerId)['fullName'];
          final receiverName = _userById(receiverId)['fullName'];
          group.activities.insert(0, {
            'id': 'a_${++_idCounter}',
            'action':
                '$payerName settled Rs. ${amount.toStringAsFixed(0)} with $receiverName',
            'createdByName': currentUser['fullName'],
            'createdAt': 'Just now',
          });
          _addNotification(
            'Settlement recorded in ${group.name}',
            '$payerName paid $receiverName Rs. ${amount.toStringAsFixed(0)}.',
          );
          return {'ok': true};
        }
      }

      if (subPath == '/settlements/history' && method == 'GET') {
        return {
          'history': group.settlementHistory
              .map(
                (s) => {
                  'id': s.id,
                  'payerId': s.payerId,
                  'receiverId': s.receiverId,
                  'payerName': _userById(s.payerId)['fullName'],
                  'receiverName': _userById(s.receiverId)['fullName'],
                  'amount': s.amount,
                  'settledAt': s.settledAt,
                },
              )
              .toList(),
        };
      }

      if (subPath == '/activities' && method == 'GET') {
        return {
          'activities':
              group.activities.map((a) => Map<String, dynamic>.from(a)).toList(),
        };
      }
    }

    return {'ok': true};
  }

  _DemoGroup _findGroup(String groupId) {
    return _groups.firstWhere(
      (g) => g.id == groupId,
      orElse: () => _groups.first,
    );
  }

  Map<String, dynamic> _userById(String userId) {
    return _users.firstWhere(
      (u) => u['id'] == userId,
      orElse: () => {'id': userId, 'fullName': 'Member', 'email': ''},
    );
  }

  Map<String, dynamic> _findOrCreateUserByEmail(String email) {
    final normalized = email.trim().toLowerCase();
    for (final user in _users) {
      if ((user['email'] as String).toLowerCase() == normalized) {
        return user;
      }
    }
    final localPart = normalized.split('@').first;
    final words = localPart
        .split(RegExp(r'[._-]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .toList();
    final derivedName = words.isEmpty ? 'New Member' : words.join(' ');
    final created = {
      'id': 'u_${++_idCounter}',
      'fullName': derivedName,
      'email': email.trim(),
    };
    _users.add(created);
    return created;
  }

  Map<String, dynamic> _serializeGroupSummary(_DemoGroup group) {
    final total = group.expenses.fold<double>(0, (sum, e) => sum + e.amount);
    return {
      'id': group.id,
      'name': group.name,
      'description': group.description,
      'createdByName': _userById(group.createdById)['fullName'],
      'memberCount': group.members.length,
      'totalExpenses': total,
    };
  }

  List<Map<String, dynamic>> _serializeMembers(_DemoGroup group) {
    return group.members.map((m) {
      final user = _userById(m.userId);
      return {
        'id': m.userId,
        'userId': m.userId,
        'role': m.role,
        'user': Map<String, dynamic>.from(user),
      };
    }).toList();
  }

  List<Map<String, dynamic>> _serializeExpenses(_DemoGroup group) {
    return group.expenses.map((e) {
      return {
        'id': e.id,
        'title': e.title,
        'amount': e.amount,
        'paidBy': e.paidById,
        'createdByName': _userById(e.paidById)['fullName'],
      };
    }).toList();
  }

  List<Map<String, dynamic>> _computeBalances(_DemoGroup group) {
    final count = group.members.length;
    if (count == 0) return [];

    final paidByUser = <String, double>{
      for (final m in group.members) m.userId: 0,
    };
    final shareByUser = <String, double>{
      for (final m in group.members) m.userId: 0,
    };

    for (final expense in group.expenses) {
      paidByUser[expense.paidById] =
          (paidByUser[expense.paidById] ?? 0) + expense.amount;
      final split = expense.amount / count;
      for (final m in group.members) {
        shareByUser[m.userId] = (shareByUser[m.userId] ?? 0) + split;
      }
    }

    // Apply recorded settlements: payer pays out (+paid), receiver gets settled (+owes offset)
    final netAdjustment = <String, double>{
      for (final m in group.members) m.userId: 0,
    };
    for (final s in group.settlementHistory) {
      netAdjustment[s.payerId] = (netAdjustment[s.payerId] ?? 0) + s.amount;
      netAdjustment[s.receiverId] =
          (netAdjustment[s.receiverId] ?? 0) - s.amount;
    }

    return group.members.map((m) {
      final user = _userById(m.userId);
      final paid = paidByUser[m.userId] ?? 0;
      final share = shareByUser[m.userId] ?? 0;
      final net = (paid - share) + (netAdjustment[m.userId] ?? 0);
      return {
        'userId': m.userId,
        'userName': user['fullName'],
        'email': user['email'],
        'paid': paid,
        'owes': share,
        'netBalance': net,
      };
    }).toList();
  }

  List<Map<String, dynamic>> _computeSuggestedSettlements(_DemoGroup group) {
    final balances = _computeBalances(group);
    final creditors = <Map<String, dynamic>>[];
    final debtors = <Map<String, dynamic>>[];

    for (final b in balances) {
      final net = (b['netBalance'] as double);
      if (net > 0.5) {
        creditors.add({
          'userId': b['userId'],
          'name': b['userName'],
          'remaining': net,
        });
      } else if (net < -0.5) {
        debtors.add({
          'userId': b['userId'],
          'name': b['userName'],
          'remaining': -net,
        });
      }
    }

    final suggestions = <Map<String, dynamic>>[];
    var i = 0;
    var j = 0;
    while (i < debtors.length && j < creditors.length) {
      final debtor = debtors[i];
      final creditor = creditors[j];
      final dRem = debtor['remaining'] as double;
      final cRem = creditor['remaining'] as double;
      final amount = math.min(dRem, cRem);

      if (amount > 0.5) {
        suggestions.add({
          'payerId': debtor['userId'],
          'receiverId': creditor['userId'],
          'payerName': debtor['name'],
          'receiverName': creditor['name'],
          'amount': double.parse(amount.toStringAsFixed(2)),
        });
      }

      debtor['remaining'] = dRem - amount;
      creditor['remaining'] = cRem - amount;
      if ((debtor['remaining'] as double) <= 0.5) i++;
      if ((creditor['remaining'] as double) <= 0.5) j++;
    }

    return suggestions;
  }

  Map<String, dynamic> _buildProfilePayload() {
    final summary = _dashboardSummary();
    final stats = _dashboardStats();
    var userPaid = 0.0;
    for (final group in _groups) {
      for (final e in group.expenses) {
        if (e.paidById == _currentUserId) userPaid += e.amount;
      }
    }
    return {
      ...Map<String, dynamic>.from(currentUser),
      'stats': {
        'totalGroups': summary['totalGroups'],
        'totalExpenses': summary['totalExpenses'],
        'totalPaid': userPaid,
        'totalOwed': summary['totalOwed'],
        'totalSettlements': stats['totalSettlements'],
      },
    };
  }

  Map<String, dynamic> _dashboardSummary() {
    var totalExpensesCount = 0;
    var totalSpent = 0.0;
    var totalOwed = 0.0;

    for (final group in _groups) {
      totalExpensesCount += group.expenses.length;
      for (final e in group.expenses) {
        totalSpent += e.amount;
      }
      final balances = _computeBalances(group);
      for (final b in balances) {
        if (b['userId'] == _currentUserId) {
          final net = b['netBalance'] as double;
          if (net > 0) totalOwed += net;
        }
      }
    }

    return {
      'totalGroups': _groups.length,
      'totalExpenses': totalExpensesCount,
      'totalSpent': totalSpent,
      'totalOwed': totalOwed,
    };
  }

  Map<String, dynamic> _dashboardStats() {
    final totalExpensesCount =
        _groups.fold<int>(0, (sum, g) => sum + g.expenses.length);
    final totalSettlementsCount =
        _groups.fold<int>(0, (sum, g) => sum + g.settlementHistory.length);
    return {
      'totalUsers': _users.length,
      'totalGroups': _groups.length,
      'totalExpenses': totalExpensesCount,
      'totalSettlements': totalSettlementsCount,
    };
  }

  void _addNotification(String title, String message) {
    _notifications.insert(0, {
      'id': 'n_${++_idCounter}',
      'title': title,
      'message': message,
      'createdAt': 'Just now',
      'isRead': false,
    });
  }

  num _toNum(dynamic value) {
    if (value is num) return value;
    if (value != null) return num.tryParse(value.toString()) ?? 0;
    return 0;
  }
}

class _DemoGroup {
  final String id;
  final String name;
  final String description;
  final String createdById;
  final List<_DemoMember> members;
  final List<_DemoExpense> expenses;
  final List<_DemoSettlement> settlementHistory;
  final List<Map<String, dynamic>> activities;

  _DemoGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.createdById,
    required this.members,
    required this.expenses,
    required this.settlementHistory,
    required this.activities,
  });
}

class _DemoMember {
  final String userId;
  final String role;

  _DemoMember({required this.userId, required this.role});
}

class _DemoExpense {
  final String id;
  String title;
  double amount;
  final String paidById;

  _DemoExpense({
    required this.id,
    required this.title,
    required this.amount,
    required this.paidById,
  });
}

class _DemoSettlement {
  final String id;
  final String payerId;
  final String receiverId;
  final double amount;
  final String settledAt;

  _DemoSettlement({
    required this.id,
    required this.payerId,
    required this.receiverId,
    required this.amount,
    required this.settledAt,
  });
}
