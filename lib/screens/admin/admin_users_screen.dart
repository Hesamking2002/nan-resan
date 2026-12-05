import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nan_resan/services/auth_service.dart';
import 'package:nan_resan/models/user_model.dart';
import 'package:nan_resan/theme/app_theme.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('مدیریت ساکنان'),
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: auth.getAllUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('خطا: ${snapshot.error}'));
          }

          final users = (snapshot.data ?? [])
              .where((u) => u.role == 'customer')
              .toList();

          // Sort by room number
          users.sort((a, b) {
            final ra = int.tryParse(a.roomNumber) ?? 0;
            final rb = int.tryParse(b.roomNumber) ?? 0;
            return ra.compareTo(rb);
          });

          if (users.isEmpty) {
            return const Center(
              child: Text('ساکنی ثبت نشده است',
                  style: TextStyle(color: AppTheme.textSecondary)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: user.approved
                        ? AppTheme.success
                        : AppTheme.warning,
                    child: Text(
                      user.roomNumber,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(user.name),
                  subtitle: Text('${user.phone} • واحد ${user.roomNumber}'),
                  trailing: user.approved
                      ? const Icon(Icons.check_circle, color: AppTheme.success)
                      : ElevatedButton(
                          onPressed: () async {
                            await auth.approveUser(user.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${user.name} تأیید شد'),
                                  backgroundColor: AppTheme.success,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(80, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text('تأیید'),
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
