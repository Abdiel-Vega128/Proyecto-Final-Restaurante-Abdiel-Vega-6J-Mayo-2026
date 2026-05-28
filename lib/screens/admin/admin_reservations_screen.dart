import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/reservation_provider.dart';
import '../../models/reservation_model.dart';
import '../../utils/app_theme.dart';

class AdminReservationsScreen extends StatelessWidget {
  const AdminReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Reservaciones'), leading: const BackButton()),
      body: StreamBuilder<List<ReservationModel>>(
        stream: context.read<ReservationProvider>().getAllReservations(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final reservations = snap.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reservations.length,
            itemBuilder: (_, i) =>
                _ReservationAdminCard(reservation: reservations[i]),
          );
        },
      ),
    );
  }
}

class _ReservationAdminCard extends StatelessWidget {
  final ReservationModel reservation;
  const _ReservationAdminCard({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final resProv = context.read<ReservationProvider>();
    final dateStr =
        DateFormat('d MMM yyyy', 'es').format(reservation.date);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(reservation.userName,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: AppTheme.accentRed),
                onPressed: () =>
                    resProv.deleteReservation(reservation.id),
              ),
            ],
          ),
          Text('$dateStr a las ${reservation.time}',
              style: const TextStyle(color: AppTheme.textGrey)),
          Text('${reservation.numberOfPeople} personas · ${reservation.location}',
              style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 8),
          DropdownButton<String>(
            value: reservation.status,
            items: const [
              DropdownMenuItem(
                  value: 'Pendiente', child: Text('Pendiente')),
              DropdownMenuItem(
                  value: 'Confirmada', child: Text('Confirmada')),
              DropdownMenuItem(
                  value: 'Cancelada', child: Text('Cancelada')),
            ],
            onChanged: (v) {
              if (v != null) {
                resProv.updateStatus(reservation.id, v);
              }
            },
          ),
        ],
      ),
    );
  }
}