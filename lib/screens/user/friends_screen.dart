import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/friend_model.dart';
import '../../providers/friends_provider.dart';
import '../../utils/app_theme.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  bool _initialLoading = true;
  String? _initialError;
  StreamSubscription<List<FriendModel>>? _sub;

  @override
  void initState() {
    super.initState();
    _startInitialListen();
  }

  void _startInitialListen() {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      setState(() {
        _initialLoading = false;
        _initialError = 'Usuario no autenticado';
      });
      return;
    }

    final friendsProv = context.read<FriendsProvider>();
    final stream = friendsProv.getFriends(firebaseUser.uid);

    // Escuchamos el primer evento o error y gestionamos un timeout
    _sub = stream.listen((data) {
      // Primer evento recibido: desactivar loader inicial
      if (mounted) {
        setState(() {
          _initialLoading = false;
          _initialError = null;
        });
      }
    }, onError: (e) {
      if (mounted) {
        setState(() {
          _initialLoading = false;
          _initialError = e.toString();
        });
      }
    });

    // Timeout de 5 segundos para evitar spinner eterno
    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;
      if (_initialLoading) {
        // No llegó primer evento en 5s -> marcar error de timeout
        setState(() {
          _initialLoading = false;
          _initialError = 'Tiempo de espera agotado al cargar amigos';
        });
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _retry() {
    setState(() {
      _initialLoading = true;
      _initialError = null;
    });
    _sub?.cancel();
    _startInitialListen();
  }

  void _showAddFriendDialog(BuildContext context) {
    final ctrl = TextEditingController();
    final firebaseUser = FirebaseAuth.instance.currentUser;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Agregar amigo'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
              hintText: 'Correo del amigo', labelText: 'Correo electrónico'),
          keyboardType: TextInputType.emailAddress,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (firebaseUser == null) return;
              final friendsProv = context.read<FriendsProvider>();
              final email = ctrl.text.trim();
              if (email.isEmpty) return;
              Navigator.pop(dialogContext);

              final ok = await friendsProv.addFriend(firebaseUser.uid, email);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(ok
                        ? 'Amigo agregado correctamente'
                        : friendsProv.error ?? 'Error al agregar amigo')));
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      return const Scaffold(
        body: Center(child: Text('Usuario no autenticado')),
      );
    }

    final userId = firebaseUser.uid;
    final friendsProv = context.read<FriendsProvider>();

    // Estado inicial: loader / error / retry
    if (_initialLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('Amigos')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_initialError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Amigos')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _initialError!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Amigos'),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon:
                const Icon(Icons.person_add_outlined, color: AppTheme.accentRed),
            onPressed: () => _showAddFriendDialog(context),
          ),
        ],
      ),
      body: StreamBuilder<List<FriendModel>>(
        stream: friendsProv.getFriends(userId),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }

          if (snap.connectionState == ConnectionState.waiting) {
            // Si ya pasamos la inicialización, un waiting aquí puede mostrar loader local
            return const Center(child: CircularProgressIndicator());
          }

          final friends = snap.data ?? [];

          if (friends.isEmpty) {
            return const Center(
              child: Text('Aún no tienes amigos agregados'),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.people, color: Colors.white, size: 32),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${friends.length}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold)),
                          const Text('Amigos totales',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Lista de amigos',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: friends.length,
                  itemBuilder: (_, i) =>
                      _FriendTile(friend: friends[i], userId: userId),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FriendTile extends StatelessWidget {
  final FriendModel friend;
  final String userId;
  const _FriendTile({required this.friend, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: (friend.friendPhotoUrl.isNotEmpty)
                ? CachedNetworkImageProvider(friend.friendPhotoUrl)
                : null,
            child: friend.friendPhotoUrl.isEmpty
                ? const Icon(Icons.person)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(friend.friendName,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    const Icon(Icons.email_outlined,
                        size: 12, color: AppTheme.textGrey),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(friend.friendEmail,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.accentRed)),
                    ),
                  ],
                ),
                if (friend.friendPhone.isNotEmpty)
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined,
                          size: 12, color: AppTheme.textGrey),
                      const SizedBox(width: 4),
                      Text(friend.friendPhone,
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textGrey)),
                    ],
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.accentRed),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Eliminar amigo'),
                  content: Text('¿Eliminar a ${friend.friendName} de tu lista?'),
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
              if (ok == true && context.mounted) {
                await context.read<FriendsProvider>().removeFriend(friend.id);
              }
            },
          ),
        ],
      ),
    );
  }
}