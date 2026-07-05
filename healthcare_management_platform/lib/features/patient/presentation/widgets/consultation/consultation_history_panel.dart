import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthcare_management_platform/features/patient/di/patient_providers.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/consultation.dart';

class ConsultationHistoryPanel extends ConsumerWidget {
  final String patientId;
  final void Function(Consultation) onSelect;

  const ConsultationHistoryPanel({
    super.key,
    required this.patientId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patientAsync = ref.watch(patientDetailProvider(patientId));

    return patientAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erro: $e')),
      data: (patient) {
        final consultations = [...patient.consultations]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        if (consultations.isEmpty) {
          return const Center(
            child: Text(
              'Nenhuma consulta registrada.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: consultations.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final consultation = consultations[index];
            return _ConsultationHistoryTile(
              consultation: consultation,
              onTap: () => onSelect(consultation),
            );
          },
        );
      },
    );
  }
}

class _ConsultationHistoryTile extends StatelessWidget {
  final Consultation consultation;
  final VoidCallback onTap;

  const _ConsultationHistoryTile({
    required this.consultation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = consultation.createdAt;

    final formattedDate =
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      title: Text(
        formattedDate,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: consultation.hma != null
          ? Text(
              consultation.hma!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            )
          : null,
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
