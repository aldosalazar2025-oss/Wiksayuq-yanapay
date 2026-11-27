import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'prenatal_store.dart';

class AddControlDialog extends StatefulWidget {
  const AddControlDialog({super.key, required this.store});
  final PrenatalStore store;
  @override
  State<AddControlDialog> createState() => _AddControlDialogState();
}

class _AddControlDialogState extends State<AddControlDialog> {
  final name = TextEditingController();
  final facility = TextEditingController(text: 'CS Chilca');
  DateTime? date;
  bool saving = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    facility.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (name.text.trim().isEmpty) {
      setState(() => error = 'Ingresa el nombre del control');
      return;
    }
    if (date == null) {
      setState(() => error = 'Selecciona la fecha del control');
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await widget.store.add(date!, facility.text, name: name.text);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted)
        setState(() {
          saving = false;
          error = 'No se pudo guardar. Intenta nuevamente.';
        });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Añadir control',
            style: TextStyle(color: AppColors.primary)),
        content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: name,
              enabled: !saving,
              textCapitalization: TextCapitalization.sentences,
              decoration:
                  const InputDecoration(labelText: 'Nombre del control')),
          const SizedBox(height: 18),
          OutlinedButton.icon(
              icon: const Icon(Icons.calendar_month),
              label:
                  Text(date == null ? 'Seleccionar fecha' : controlDate(date!)),
              onPressed: saving
                  ? null
                  : () async {
                      final now = DateTime.now();
                      final selected = await showDatePicker(
                          context: context,
                          initialDate: date ?? now,
                          firstDate: DateTime(now.year - 1),
                          lastDate: DateTime(now.year + 3),
                          helpText: 'Fecha del control',
                          cancelText: 'Cancelar',
                          confirmText: 'Aceptar');
                      if (selected != null && mounted)
                        setState(() {
                          date = selected;
                          error = null;
                        });
                    }),
          const SizedBox(height: 18),
          TextField(
              controller: facility,
              enabled: !saving,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  labelText: 'Centro de salud', hintText: 'CS Chilca')),
          if (error != null)
            Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(error!, style: const TextStyle(color: Colors.red))),
        ])),
        actions: [
          TextButton(
              onPressed: saving ? null : () => Navigator.pop(context),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: saving ? null : save,
              child: Text(saving ? 'Guardando…' : 'Guardar'))
        ],
      );
}

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key, required this.store});
  final PrenatalStore store;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final due = store.due(DateTime.now());
        return ListView(padding: const EdgeInsets.all(20), children: [
          if (due.isEmpty)
            const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No tienes controles pendientes para hoy.',
                    textAlign: TextAlign.center)),
          for (final control in due)
            Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Material(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const Icon(Icons.notifications_active,
                        color: AppColors.primary),
                    title: Text(
                        'Hoy ${controlLongDate(control.date)} te toca ${control.name} en ${control.facility}. No olvides acudir.',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => ControlDetailsDialog(
                            store: store, control: control)),
                  ),
                )),
        ]);
      });
}

class ControlDetailsDialog extends StatefulWidget {
  const ControlDetailsDialog(
      {super.key, required this.store, required this.control});
  final PrenatalStore store;
  final PrenatalControl control;
  @override
  State<ControlDetailsDialog> createState() => _ControlDetailsDialogState();
}

class _ControlDetailsDialogState extends State<ControlDetailsDialog> {
  bool saving = false;
  String? error;
  @override
  Widget build(BuildContext context) => AlertDialog(
        clipBehavior: Clip.antiAlias,
        titlePadding: EdgeInsets.zero,
        title: Container(
            width: double.infinity,
            color: AppColors.primary,
            padding: const EdgeInsets.all(20),
            child: Text(widget.control.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold))),
        content: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text('Fecha: ${controlDate(widget.control.date)}'),
              const SizedBox(height: 12),
              Text('Centro de salud: ${widget.control.facility}'),
              if (error != null)
                Text(error!, style: const TextStyle(color: Colors.red)),
            ])),
        actions: [
          TextButton(
              onPressed: saving ? null : () => Navigator.pop(context),
              child: const Text('Cerrar')),
          FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setState(() => saving = true);
                      try {
                        await widget.store.complete(widget.control.id);
                        if (context.mounted) Navigator.pop(context);
                      } catch (_) {
                        if (mounted)
                          setState(() {
                            saving = false;
                            error = 'No se pudo guardar. Intenta nuevamente.';
                          });
                      }
                    },
              child: Text(saving ? 'Guardando…' : 'CONTROL CUMPLIDO'))
        ],
      );
}

class ControlsScreen extends StatefulWidget {
  const ControlsScreen({super.key, required this.store});
  final PrenatalStore store;
  @override
  State<ControlsScreen> createState() => _ControlsScreenState();
}

class _ControlsScreenState extends State<ControlsScreen> {
  @override
  void initState() {
    super.initState();
    widget.store.load();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (widget.store.controls.isEmpty)
                const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('Aún no tienes controles registrados.',
                        textAlign: TextAlign.center)),
              for (final control in widget.store.controls)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                      color: control.completed
                          ? const Color(0xFFE2F3E5)
                          : AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12)),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                            control.completed
                                ? Icons.check_circle
                                : Icons.calendar_month,
                            color: control.completed
                                ? const Color(0xFF278144)
                                : AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(control.name,
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Text('Fecha: ${controlDate(control.date)}'),
                              const SizedBox(height: 4),
                              Text('Centro de salud: ${control.facility}'),
                              if (control.completed)
                                const Padding(
                                    padding: EdgeInsets.only(top: 8),
                                    child: Text('Control cumplido',
                                        style: TextStyle(
                                            color: Color(0xFF278144)))),
                            ])),
                      ]),
                ),
              const SizedBox(height: 10),
              FilledButton.icon(
                  onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => AddControlDialog(store: widget.store)),
                  icon: const Icon(Icons.add),
                  label: const Text('Añadir control')),
            ],
          ));
}
