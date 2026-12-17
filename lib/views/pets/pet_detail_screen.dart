import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/care_event.dart';
import '../../models/pet.dart';
import '../../viewmodels/pet_detail_viewmodel.dart';
import '../care/care_event_form_screen.dart';
import '../widgets/feedback.dart';
import '../widgets/pet_avatar.dart';
import '../widgets/state_views.dart';
import 'pet_form_screen.dart';

/// Fiche d'un animal avec ses soins (vaccins, repas, véto…).
class PetDetailScreen extends StatelessWidget {
  static const route = '/pets/detail';
  const PetDetailScreen({super.key});

  Future<void> _deletePet(BuildContext context, Pet pet) async {
    final yes = await confirm(
      context,
      title: 'Supprimer ${pet.name} ?',
      message:
          'Sa fiche et tout son historique de soins seront supprimés '
          'définitivement.',
      confirmLabel: 'Supprimer',
    );
    if (!yes || !context.mounted) return;
    final vm = context.read<PetDetailViewModel>();
    final ok = await vm.deletePet();
    if (!context.mounted) return;
    if (ok) {
      showMessage(context, '${pet.name} a été supprimé.');
      Navigator.pop(context);
    } else {
      showMessage(context, vm.errorMessage!, error: true);
    }
  }

  void _openEventForm(BuildContext context, Pet pet, [CareEvent? event]) {
    Navigator.pushNamed(
      context,
      CareEventFormScreen.route,
      arguments: CareEventFormArgs(
        petId: pet.id,
        petName: pet.name,
        event: event,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PetDetailViewModel>();
    final pet = vm.pet;

    if (vm.isPetLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (vm.streamError != null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorState(message: vm.streamError!),
      );
    }
    if (pet == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off,
          title: 'Animal introuvable',
          message: "Cette fiche n'existe plus.",
        ),
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEventForm(context, pet),
        icon: const Icon(Icons.add),
        label: const Text('Soin'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: Text(pet.name),
            actions: [
              IconButton(
                tooltip: 'Modifier',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.pushNamed(
                  context,
                  PetFormScreen.route,
                  arguments: pet,
                ),
              ),
              IconButton(
                tooltip: 'Supprimer',
                icon: const Icon(Icons.delete_outline),
                onPressed: vm.isLoading ? null : () => _deletePet(context, pet),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: _PetHeader(pet: pet, vm: vm),
          ),
          SliverToBoxAdapter(child: _FilterBar(vm: vm)),
          if (vm.totalEvents == 0)
            const SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.event_note_outlined,
                title: 'Aucun soin enregistré',
                message:
                    'Ajoutez un vaccin, un repas ou un rendez-vous '
                    'chez le vétérinaire avec le bouton « Soin ».',
              ),
            )
          else ...[
            ..._section(context, pet, 'En retard', vm.overdue, AppTheme.danger),
            ..._section(context, pet, 'À venir', vm.upcoming, null),
            ..._section(context, pet, 'Historique', vm.history, null),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }

  List<Widget> _section(
    BuildContext context,
    Pet pet,
    String title,
    List<CareEvent> events,
    Color? color,
  ) {
    if (events.isEmpty) return const [];
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        sliver: SliverToBoxAdapter(
          child: Text(
            '$title (${events.length})',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: color),
          ),
        ),
      ),
      SliverList.builder(
        itemCount: events.length,
        itemBuilder: (ctx, i) => _CareEventTile(
          event: events[i],
          onEdit: () => _openEventForm(context, pet, events[i]),
        ),
      ),
    ];
  }
}

class _PetHeader extends StatelessWidget {
  final Pet pet;
  final PetDetailViewModel vm;
  const _PetHeader({required this.pet, required this.vm});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = vm.nextVaccine;
    final weight = pet.weightKg == null
        ? null
        : '${NumberFormat('#.##', 'fr_FR').format(pet.weightKg)} kg';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Hero(
                        tag: 'pet-${pet.id}',
                        child: PetAvatar(pet: pet, size: 88, radius: 20),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _InfoRow(
                              icon: Icons.category_outlined,
                              text: pet.breed.isEmpty
                                  ? pet.species.label
                                  : '${pet.species.label} · ${pet.breed}',
                            ),
                            if (pet.ageLabel != null)
                              _InfoRow(
                                icon: Icons.cake_outlined,
                                text: pet.ageLabel!,
                              ),
                            if (weight != null)
                              _InfoRow(
                                icon: Icons.monitor_weight_outlined,
                                text: weight,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (pet.notes.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    Text(pet.notes, style: theme.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
          if (next != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Row(
                children: [
                  const Icon(Icons.vaccines, color: AppTheme.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Prochain vaccin : ${next.title}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _relativeDay(next.date),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.textTheme.bodySmall?.color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final PetDetailViewModel vm;
  const _FilterBar({required this.vm});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          FilterChip(
            label: const Text('Tout'),
            selected: vm.filter == null,
            onSelected: (_) => vm.setFilter(null),
          ),
          for (final t in CareType.values)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: FilterChip(
                avatar: Icon(t.icon, size: 18, color: t.color),
                label: Text(t.label),
                selected: vm.filter == t,
                onSelected: (_) => vm.setFilter(vm.filter == t ? null : t),
              ),
            ),
        ],
      ),
    );
  }
}

class _CareEventTile extends StatelessWidget {
  final CareEvent event;
  final VoidCallback onEdit;
  const _CareEventTile({required this.event, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<PetDetailViewModel>();
    return Dismissible(
      key: ValueKey(event.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) => confirm(
        context,
        title: 'Supprimer ce soin ?',
        message: '« ${event.title} » sera supprimé.',
        confirmLabel: 'Supprimer',
      ),
      onDismissed: (_) async {
        final ok = await vm.deleteEvent(event);
        if (context.mounted && !ok) {
          showMessage(context, vm.errorMessage!, error: true);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Card(
          child: ListTile(
            onTap: onEdit,
            leading: CircleAvatar(
              backgroundColor: event.type.color.withValues(alpha: 0.15),
              child: Icon(event.type.icon, color: event.type.color),
            ),
            title: Text(
              event.title,
              style: event.done
                  ? const TextStyle(decoration: TextDecoration.lineThrough)
                  : null,
            ),
            subtitle: Text(
              '${event.type.label} · ${_relativeDay(event.date)}'
              '${event.notes.isNotEmpty ? '\n${event.notes}' : ''}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            isThreeLine: event.notes.isNotEmpty,
            trailing: Checkbox(
              value: event.done,
              onChanged: (_) => vm.toggleDone(event),
            ),
          ),
        ),
      ),
    );
  }
}

/// « Aujourd'hui à 14:30 », « Demain à 09:00 », « lun. 3 févr. 2027 ».
String _relativeDay(DateTime date) {
  final today = DateUtils.dateOnly(DateTime.now());
  final diff = DateUtils.dateOnly(date).difference(today).inDays;
  final time = DateFormat('HH:mm').format(date);
  return switch (diff) {
    0 => "Aujourd'hui à $time",
    1 => 'Demain à $time',
    -1 => 'Hier à $time',
    _ => DateFormat('EEE d MMM yyyy', 'fr_FR').format(date),
  };
}
