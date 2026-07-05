import 'package:flutter/material.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/consultation.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/consultation_snapshot.dart';

class ConsultationDetailPanel extends StatelessWidget {
  final Consultation consultation;
  final VoidCallback? onClose;

  const ConsultationDetailPanel({
    super.key,
    required this.consultation,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onClose != null)
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Fechar comparação',
              onPressed: onClose,
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSnapshotsSection(theme),
                const SizedBox(height: 24),

                Text('HMA:', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildContentBox(consultation.hma ?? 'Nenhuma informação registrada.', theme),
                const SizedBox(height: 24),

                Text('Conduta:', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildContentBox(consultation.conduct ?? 'Nenhuma conduta registrada.', theme),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSnapshotsSection(ThemeData theme) {
    final snapshotsByType = <String, List<ConsultationSnapshot>>{
      'allergy': [],
      'comorbidity': [],
      'muc': [],
    };

    for (var s in consultation.snapshots) {
      if (snapshotsByType.containsKey(s.type)) {
        snapshotsByType[s.type]!.add(s);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Antecedentes na data da consulta:', 
             style: theme.textTheme.labelLarge?.copyWith(color: Colors.grey[700])),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildSnapshotSummary('Alergias', snapshotsByType['allergy']!),
            _buildSnapshotSummary('Comorbidades', snapshotsByType['comorbidity']!),
            _buildSnapshotSummary('MUC', snapshotsByType['muc']!),
          ],
        ),
      ],
    );
  }

  Widget _buildSnapshotSummary(String label, List<ConsultationSnapshot> list) {
    final text = list.isEmpty ? '-' : list.map((e) => e.description).join(', ');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blueGrey.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildContentBox(String content, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        content,
        style: theme.textTheme.bodyLarge,
      ),
    );
  }
}
