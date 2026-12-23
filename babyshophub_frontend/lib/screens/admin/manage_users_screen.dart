
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'edit_user_screen.dart';
import 'add_user_screen.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  late Future<List<dynamic>> _usersFuture;

  final TextEditingController _searchController =
  TextEditingController();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  void _loadUsers() {
    _usersFuture = ApiService.getUsers();
  }

  Future<void> _refreshUsers() async {
    setState(() {
      _loadUsers();
    });
    await _usersFuture;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FA),
      appBar: AppBar(
        title: const Text(
          'Manage Users',
          style: TextStyle(
            color: Color(0xFF30243A),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(
          color: Color(0xFF30243A),
        ),
        actions: [
          IconButton(
            tooltip: 'Add User',
            icon: const Icon(
              Icons.person_add_alt_1,
              color: Color(0xFFE85D9E),
            ),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddUserScreen(),
                ),
              );

              if (result == true) {
                _refreshUsers();
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFE85D9E),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final users = snapshot.data ?? [];

          final filteredUsers = users.where((user) {
            final name = user['fullName']
                ?.toString()
                .toLowerCase() ??
                '';

            final email = user['email']
                ?.toString()
                .toLowerCase() ??
                '';

            return name.contains(_searchQuery) ||
                email.contains(_searchQuery);
          }).toList();

          return RefreshIndicator(
            onRefresh: _refreshUsers,
            color: const Color(0xFFE85D9E),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search users...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFFE85D9E),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.trim().toLowerCase();
                    });
                  },
                ),
                const SizedBox(height: 20),

                Text(
                  'Registered Users (${users.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF30243A),
                  ),
                ),
                const SizedBox(height: 12),

                if (filteredUsers.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(
                      child: Text('No users found.'),
                    ),
                  ),

                ...filteredUsers.map((user) {
                  final createdAt =
                  DateTime.tryParse(
                    user['createdAt']?.toString() ?? '',
                  );

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Color(0xFFE85D9E),
                            ),
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditUserScreen(
                                    user: Map<String, dynamic>.from(user),
                                  ),
                                ),
                              );

                              if (result == true) {
                                _refreshUsers();
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete User?'),
                                  content: Text(
                                    'Are you sure you want to delete ${user['fullName']}?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                try {
                                  await ApiService.deleteUser(
                                    id: user['id'].toString(),
                                  );

                                  if (!mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('User deleted successfully!'),
                                    ),
                                  );

                                  _refreshUsers();
                                } catch (e) {
                                  if (!mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      ),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFFFE6F0),
                        child: Icon(
                          Icons.person_outline,
                          color: Color(0xFFE85D9E),
                        ),
                      ),
                      title: Text(
                        user['fullName'] ?? 'Unknown User',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          '${user['email'] ?? 'No email'}\n'
                              'Role: ${user['role'] ?? 'User'}\n'
                              'Joined: ${createdAt == null ? 'Unknown' : '${createdAt.day}/${createdAt.month}/${createdAt.year}'}',
                        ),
                      ),
                      isThreeLine: true,
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
