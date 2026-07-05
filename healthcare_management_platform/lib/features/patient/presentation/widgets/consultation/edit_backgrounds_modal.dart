import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/patient_background.dart';
import 'package:healthcare_management_platform/features/patient/di/patient_providers.dart';

class EditBackgroundsModal extends ConsumerStatefulWidget {
  final String patientId;
  final List<PatientBackground> initialBackgrounds;

  const EditBackgroundsModal({
    super.key,
    required this.patientId,
    required this.initialBackgrounds,
  });

  @override
  ConsumerState<EditBackgroundsModal> createState() => _EditBackgroundsModalState();
}

class _EditBackgroundsModalState extends ConsumerState<EditBackgroundsModal> {
  late List<PatientBackground> _tempList;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tempList = List.from(widget.initialBackgrounds);
  }

  void _addItem(String type) {
    setState(() {
      _tempList.add(PatientBackground(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        patientId: widget.patientId,
        type: type,
        description: '',
        createdAt: DateTime.now(),
      ));
    });
  }

  void _removeItem(int index) {
    setState(() => _tempList.removeAt(index));
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      final repository = ref.read(patientRepositoryProvider);
      await repository.updatePatientBackgrounds(widget.patientId, _tempList);
      
      ref.invalidate(patientDetailProvider(widget.patientId));
      
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 800),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Editar Antecedentes', style: Theme.of(context).textTheme.headlineSmall),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  children: [
                    _buildSection('Alergias', 'allergy'),
                    _buildSection('Comorbidades', 'comorbidity'),
                    _buildSection('MUC', 'muc'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _isLoading ? null : _save,
                  child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('SALVAR ALTERAÇÕES'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String type) {
    final items = _tempList.asMap().entries.where((e) => e.value.type == type).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              TextButton.icon(
                onPressed: () => _addItem(type),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Adicionar'),
              ),
            ],
          ),
        ),
        ...items.map((entry) => Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: entry.value.description,
                  decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
                  onChanged: (val) => _tempList[entry.key] = entry.value.copyWith(description: val),
                ),
              ),
              IconButton(onPressed: () => _removeItem(entry.key), icon: const Icon(Icons.delete_outline, color: Colors.red)),
            ],
          ),
        )),
        const Divider(),
      ],
    );
  }
}
