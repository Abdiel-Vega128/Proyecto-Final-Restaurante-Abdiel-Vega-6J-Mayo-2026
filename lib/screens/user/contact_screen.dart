import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../utils/app_theme.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Contacto'), leading: const BackButton()),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CachedNetworkImage(
              imageUrl:
                  'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) =>
                  Container(height: 200, color: Colors.grey[300]),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Información de contacto',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen)),
                  const SizedBox(height: 16),
                  _ContactTile(Icons.location_on_outlined, 'Dirección',
                      'Av. Roma 123, Centro\nChihuahua, Chih. 31000'),
                  const SizedBox(height: 12),
                  _ContactTile(Icons.phone_outlined, 'Teléfono',
                      '+52 656 123 4567'),
                  const SizedBox(height: 12),
                  _ContactTile(Icons.email_outlined, 'Email',
                      'contacto@restauranteita.com'),
                  const SizedBox(height: 12),
                  _ContactTile(Icons.access_time_outlined, 'Horario',
                      'Lunes - Domingo\n12:00 PM – 11:00 PM'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ContactTile(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primaryGreen),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: AppTheme.textGrey, fontSize: 12)),
              Text(value,
                  style: const TextStyle(
                      color: AppTheme.accentRed,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}