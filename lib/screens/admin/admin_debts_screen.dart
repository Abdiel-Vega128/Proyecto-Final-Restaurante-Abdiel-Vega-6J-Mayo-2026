import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/debt_provider.dart';
import '../../models/debt_model.dart';
import '../../utils/app_theme.dart';

class AdminDebtsScreen extends StatelessWidget {
  const AdminDebtsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Deudas'), leading: const BackButton()),
      body: StreamBuilder<List<DebtModel>>(
        stream: context.read<DebtProvider>().getAllDebts(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final debts = snap.data!;
          final totalPending = debts
              .where((d) => d.status == 'pending')
              .fold(0.0, (s, d) => s + d.amount);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.accentRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total pendiente',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('\$${totalPending.toStringAsFixed(0)}',
                          style: const TextStyle(
                              color: AppTheme.accentRed,
                              fontWeight: FontWeight.bold,
                              fontSize: 20)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: debts.length,
                  itemBuilder: (_, i) =>
                      _AdminDebtTile(debt: debts[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AdminDebtTile extends StatelessWidget {
  final DebtModel debt;
  const _AdminDebtTile({required this.debt});

  @override
  Widget build(BuildContext context) {
    final debtProv = context.read<DebtProvider>();
    final isPending = debt.status == 'pending';
    final dateStr =
        DateFormat('d MMM yyyy', 'es').format(debt.createdAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
          Icon(
            isPending ? Icons.access_time : Icons.check_circle_outline,
            color: isPending ? AppTheme.accentRed : Colors.green,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(debt.orderDescription,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(dateStr,
                    style: const TextStyle(
                        color: AppTheme.textGrey, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('\$${debt.amount.toStringAsFixed(0)}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isPending
                          ? AppTheme.accentRed
                          : AppTheme.textGrey)),
              if (isPending)
                TextButton(
                  onPressed: () => debtProv.payDebt(debt.id),
                  style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 0)),
                  child: const Text('Marcar pagado',
                      style: TextStyle(fontSize: 11)),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: AppTheme.accentRed, size: 20),
            onPressed: () => debtProv.deleteDebt(debt.id),
          ),
        ],
      ),
    );
  }
}