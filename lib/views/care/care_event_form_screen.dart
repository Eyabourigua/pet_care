import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../models/care_event.dart';
import '../../viewmodels/care_event_form_viewmodel.dart';
import '../widgets/app_text_field.dart';
import '../widgets/feedback.dart';
import '../widgets/loading_button.dart';

/// Arguments de navigation du formulaire de soin.
class CareEventFormArgs {
  final String petId;
  final String petName;
  final CareEvent? event;
  const CareEventFormArgs({
    required this.petId,
    required this.petName,
    this.event,
  });
}

class CareEventFormScreen extends StatefulWidget {
  static const route = '/care/form';
  final CareEventFormArgs args;
  const CareEventFormScreen({super.key, required this.args});

  @override
  State<CareEventFormScreen> createState() => _CareEventFormScreenState();
}

class _CareEventFormScreenState extends State<CareEventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.args.event?.title);
  late final _notes = TextEditingController(text: widget.args.event?.notes);
  late CareType _type = widget.args.event?.type ?? CareType.vaccine;
  late DateTime _date = widget.args.event?.date ?? DateTime.now();
  late bool _done = widget.args.event?.done ?? false;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  String get _titleHint => switch (_type) {
    CareType.vaccine => 'ex. Rage, CHPPiL…',
    CareType.vet => 'ex. Contrôle annuel',
    CareType.meal => 'ex. Croquettes 80 g',
    CareType.medication => 'ex. Vermifuge',
    CareType.grooming => 'ex. Coupe des griffes',
    CareType.other => 'ex. Promenade',
  };

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 5),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    setState(() {
      _date = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _date.hour,
        time?.minute ?? _date.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<CareEventFormViewModel>();
    final ok = await vm.save(
      CareEvent(
        petId: widget.args.petId,
        type: _type,
        title: _title.text.trim(),
        date: _date,
        notes: _notes.text.trim(),
        done: _done,
      ),
    );
    if (!mounted) return;
    if (ok) {
      showMessage(context, vm.isEditing ? 'Soin modifié.' : 'Soin ajouté.');
      Navigator.pop(context);
    } else {
      showMessage(context, vm.errorMessage!, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CareEventFormViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          vm.isEditing
              ? 'Modifier le soin'
              : 'Nouveau soin pour ${widget.args.petName}',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Type de soin',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in CareType.values)
                      ChoiceChip(
                        avatar: Icon(t.icon, size: 18, color: t.color),
                        label: Text(t.label),
                        selected: _type == t,
                        onSelected: (_) => setState(() => _type = t),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                AppTextField(
                  controller: _title,
                  label: 'Intitulé * ($_titleHint)',
                  icon: _type.icon,
                  validator: (v) =>
                      Validators.requiredField(v, field: "L'intitulé"),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickDateTime,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date et heure',
                      prefixIcon: Icon(Icons.event),
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      DateFormat(
                        "EEEE d MMMM yyyy 'à' HH:mm",
                        'fr_FR',
                      ).format(_date),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _notes,
                  label: 'Notes (dose, clinique, rappel…)',
                  icon: Icons.notes,
                  maxLines: 3,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Déjà effectué'),
                  value: _done,
                  onChanged: (v) => setState(() => _done = v),
                ),
                const SizedBox(height: 16),
                LoadingButton(
                  label: vm.isEditing ? 'Enregistrer' : 'Ajouter le soin',
                  icon: Icons.save_outlined,
                  isLoading: vm.isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}