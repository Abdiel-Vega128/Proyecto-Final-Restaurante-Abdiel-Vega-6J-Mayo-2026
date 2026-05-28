import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/user_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Usuarios'), leading: const BackButton()),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection(AppConstants.usersCollection)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snap.data!.docs
              .map((d) =>
                  UserModel.fromMap(d.data() as Map<String, dynamic>, d.id))
              .toList();
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (_, i) => _UserAdminTile(user: users[i]),
          );
        },
      ),
    );
  }
}

class _UserAdminTile extends StatelessWidget {
  final UserModel user;
  const _UserAdminTile({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: user.photoUrl.isNotEmpty
                ? CachedNetworkImageProvider(user.photoUrl)
                : null,
            child: user.photoUrl.isEmpty
                ? const Icon(Icons.person)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(user.email,
                    style: const TextStyle(
                        color: AppTheme.textGrey, fontSize: 12)),
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: user.role == 'admin'
                        ? AppTheme.accentRed
                        : AppTheme.primaryGreen,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    user.role == 'admin' ? 'Admin' : 'Usuario',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'toggle_role') {
                final newRole =
                    user.role == 'admin' ? 'user' : 'admin';
                await FirebaseFirestore.instance
                    .collection(AppConstants.usersCollection)
                    .doc(user.id)
                    .update({'role': newRole});
              } else if (v == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Eliminar usuario'),
                    content: const Text('¿Estás seguro?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar')),
                      ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Eliminar')),
                    ],
                  ),
                );
                if (ok == true) {
                  await FirebaseFirestore.instance
                      .collection(AppConstants.usersCollection)
                      .doc(user.id)
                      .delete();
                }
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'toggle_role',
                child: Text(user.role == 'admin'
                    ? 'Cambiar a Usuario'
                    : 'Cambiar a Admin'),
              ),
              const PopupMenuItem(
                  value: 'delete', child: Text('Eliminar')),
            ],
          ),
        ],
      ),
    );
  }
}