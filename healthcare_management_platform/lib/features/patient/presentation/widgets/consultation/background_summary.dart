import 'package:flutter/material.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/patient_background.dart';

class BackgroundSummary extends StatelessWidget {
  final List<PatientBackground> backgrounds;
  final VoidCallback onEdit;

  const BackgroundSummary({
    super.key,
    required this.backgrounds,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final allergy = backgrounds.where((e) => e.type == 'allergy').map((e) => e.description).join(', ');
    final comorbidity = backgrounds.where((e) => e.type == 'comorbidity').map((e) => e.description).join(', ');
    final muc = backgrounds.where((e) => e.type == 'muc').map((e) => e.description).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Antecedentes Atuais (Snapshot)', style: TextStyle(fontWeight: FontWeight.bold)),
            IconButton(onPressed: onEdit, icon: const Icon(Icons.edit, size: 20)),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildInfoBox('Alergias', allergy.isEmpty ? '-' : allergy),
            _buildInfoBox('Comorbidades', comorbidity.isEmpty ? '-' : comorbidity),
            _buildInfoBox('MUC', muc.isEmpty ? '-' : muc),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoBox(String title, String content) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blueGrey.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
          const SizedBox(height: 4),
          Text(content, style: const TextStyle(fontSize: 13), maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
