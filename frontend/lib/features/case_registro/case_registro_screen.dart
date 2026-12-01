import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/formatters.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/models/models.dart';
import '../../shared/widgets/accident_map.dart';
import '../camera/car_scan_screen.dart';

/// Registro de siniestro: asistente de 4 pasos
/// (vehículo → siniestro + GPS → 7 ángulos guiados → revisión).
class CaseRegistroScreen extends StatefulWidget {
  const CaseRegistroScreen({super.key});

  @override
  State<CaseRegistroScreen> createState() => _CaseRegistroScreenState();
}

class _CaseRegistroScreenState extends State<CaseRegistroScreen> {
  final _repo = MockRepository.instance;
  final _vehicleForm = GlobalKey<FormState>();
  final _accidentForm = GlobalKey<FormState>();

  int _step = 0;
  late final bool _asegurado = _repo.isAsegurado;
  Policy? _selectedPolicy;

  // Vehículo
  final _plate = TextEditingController();
  final _brand = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _color = TextEditingController();
  final _policy = TextEditingController();

  // Siniestro
  AccidentType? _type;
  DateTime _dateTime = DateTime.now();
  final _description = TextEditingController();
  bool _locating = false;
  double? _lat;
  double? _lng;
  double? _accuracy;
  String? _address;

  // Fotos
  final Map<PhotoAngle, CasePhoto> _photos = {};
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _plate,
      _brand,
      _model,
      _year,
      _color,
      _policy,
      _description,
    ]) {
      controller.addListener(_markDirty);
    }
  }

  void _markDirty() {
    if (!_dirty && mounted) setState(() => _dirty = true);
  }

  Future<void> _confirmDiscard(bool didPop) async {
    if (didPop || !_dirty) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Descartar el registro?'),
        content: const Text('Los cambios del siniestro se perderán.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Continuar editando'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    if (!mounted || discard != true) return;
    setState(() => _dirty = false);
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    for (final c in [
      _plate,
      _brand,
      _model,
      _year,
      _color,
      _policy,
      _description,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _requiredDone =>
      PhotoAngle.requiredAngles.where(_photos.containsKey).length;

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _locate() async {
    setState(() => _locating = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      _locating = false;
      _lat = -3.99313;
      _lng = -79.20422;
      _accuracy = 8;
      _address = 'Av. Universitaria y Mercadillo, Loja';
    });
    _markDirty();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (time == null || !mounted) return;
    setState(
      () => _dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
    _markDirty();
  }

  Future<void> _capture(PhotoAngle angle) async {
    final photo = await Navigator.of(context).pushNamed<CasePhoto>(
      Routes.guiaCarro,
      arguments: CarScanArgs(
        angle: angle,
        latitude: _lat ?? -3.99313,
        longitude: _lng ?? -79.20422,
        accuracy: _accuracy ?? 8,
      ),
    );
    if (!mounted) return;
    if (photo != null) {
      setState(() => _photos[angle] = photo);
      _markDirty();
    }
  }

  Future<void> _captureNext() async {
    for (final a in PhotoAngle.values) {
      if (!_photos.containsKey(a)) {
        await _capture(a);
        return;
      }
    }
  }

  bool _validateStep(int step) {
    switch (step) {
      case 0:
        return _vehicleForm.currentState?.validate() ?? false;
      case 1:
        final ok = _accidentForm.currentState?.validate() ?? false;
        if (ok && _lat == null) {
          _snack('Obtén la ubicación GPS del siniestro');
          return false;
        }
        return ok;
      case 2:
        if (_requiredDone < PhotoAngle.requiredAngles.length) {
          _snack(
            'Faltan fotos obligatorias '
            '($_requiredDone/${PhotoAngle.requiredAngles.length})',
          );
          return false;
        }
        return true;
    }
    return true;
  }

  void _continue() {
    if (!_validateStep(_step)) return;
    if (_step < 3) {
      setState(() => _step++);
    } else {
      _save();
    }
  }

  void _save() {
    final c = _repo.addCase(
      vehicle: Vehicle(
        plate: _plate.text.trim().toUpperCase(),
        brand: _brand.text.trim(),
        model: _model.text.trim(),
        year: int.parse(_year.text.trim()),
        color: _color.text.trim(),
        policyNumber: _policy.text.trim(),
      ),
      accidentType: _type!,
      latitude: _lat!,
      longitude: _lng!,
      address: _address!,
      accidentDateTime: _dateTime,
      description: _description.text.trim(),
      photos: _photos.values.toList(),
    );
    _snack(
      _asegurado
          ? 'Reclamo ${c.caseNumber} enviado. Lo analizará la IA y luego un inspector.'
          : 'Caso ${c.caseNumber} guardado en el equipo',
    );
    Navigator.pushReplacementNamed(context, Routes.severidad, arguments: c.id);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) => _confirmDiscard(didPop),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _asegurado ? 'Reportar siniestro' : 'Registrar siniestro',
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  _repo.nextCaseNumber(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          ],
        ),
        body: Stepper(
          currentStep: _step,
          onStepContinue: _continue,
          onStepCancel: _step == 0 ? null : () => setState(() => _step--),
          onStepTapped: (i) {
            if (i < _step) setState(() => _step = i);
          },
          controlsBuilder: (context, details) => Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                FilledButton(
                  onPressed: details.onStepContinue,
                  child: Text(
                    _step == 3
                        ? (_asegurado
                              ? 'Enviar reclamo'
                              : 'Guardar y analizar con IA')
                        : 'Continuar',
                  ),
                ),
                const SizedBox(width: 8),
                if (details.onStepCancel != null)
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: const Text('Atrás'),
                  ),
              ],
            ),
          ),
          steps: [
            Step(
              title: Text(_asegurado ? 'Póliza y vehículo' : 'Vehículo'),
              subtitle: _step > 0 ? Text(_plate.text.toUpperCase()) : null,
              isActive: _step >= 0,
              state: _step > 0 ? StepState.complete : StepState.indexed,
              content: _asegurado ? _policyStep() : _vehicleStep(),
            ),
            Step(
              title: const Text('Siniestro y ubicación'),
              subtitle: _step > 1 && _type != null ? Text(_type!.label) : null,
              isActive: _step >= 1,
              state: _step > 1 ? StepState.complete : StepState.indexed,
              content: _accidentStep(),
            ),
            Step(
              title: const Text('Fotografías guiadas'),
              subtitle: Text(
                '$_requiredDone/${PhotoAngle.requiredAngles.length} obligatorias',
              ),
              isActive: _step >= 2,
              state: _step > 2 ? StepState.complete : StepState.indexed,
              content: _photosStep(),
            ),
            Step(
              title: const Text('Revisión'),
              isActive: _step >= 3,
              content: _reviewStep(),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  Widget _policyStep() {
    final policies = _repo.myPolicies;
    return Form(
      key: _vehicleForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<Policy>(
            initialValue: _selectedPolicy,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Póliza'),
            items: [
              for (final p in policies)
                DropdownMenuItem(
                  value: p,
                  child: Text(
                    '${p.number} · ${p.vehicle.plate} (${p.plan})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (p) {
              if (p == null) return;
              _markDirty();
              setState(() {
                _selectedPolicy = p;
                _plate.text = p.vehicle.plate;
                _brand.text = p.vehicle.brand;
                _model.text = p.vehicle.model;
                _year.text = '${p.vehicle.year}';
                _color.text = p.vehicle.color;
                _policy.text = p.number;
              });
            },
            validator: (v) => v == null ? 'Selecciona tu póliza' : null,
          ),
          if (_selectedPolicy != null) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.directions_car),
                title: Text(_selectedPolicy!.vehicle.description),
                subtitle: Text(
                  '${_selectedPolicy!.vehicle.plate} · ${_selectedPolicy!.vehicle.color}\n'
                  'Plan ${_selectedPolicy!.plan}',
                ),
                isThreeLine: true,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _vehicleStep() {
    return Form(
      key: _vehicleForm,
      child: Column(
        children: [
          TextFormField(
            controller: _plate,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Placa',
              hintText: 'LBC-1234',
            ),
            validator: (v) {
              final r = _required(v);
              if (r != null) return r;
              final ok = RegExp(r'^[A-Za-z]{3}-?\d{3,4}$').hasMatch(v!.trim());
              return ok ? null : 'Formato de placa no válido (ABC-1234)';
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _brand,
                  decoration: const InputDecoration(labelText: 'Marca'),
                  validator: _required,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _model,
                  decoration: const InputDecoration(labelText: 'Modelo'),
                  validator: _required,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _year,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Año'),
                  validator: (v) {
                    final y = int.tryParse(v?.trim() ?? '');
                    if (y == null || y < 1980 || y > DateTime.now().year + 1) {
                      return 'Año no válido';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _color,
                  decoration: const InputDecoration(labelText: 'Color'),
                  validator: _required,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _policy,
            decoration: const InputDecoration(labelText: 'Número de póliza'),
            validator: _required,
          ),
        ],
      ),
    );
  }

  Widget _accidentStep() {
    return Form(
      key: _accidentForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<AccidentType>(
            initialValue: _type,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Tipo de siniestro'),
            items: [
              for (final t in AccidentType.values)
                DropdownMenuItem(
                  value: t,
                  child: Row(
                    children: [
                      Icon(t.icon, size: 20),
                      const SizedBox(width: 8),
                      Flexible(child: Text(t.label)),
                    ],
                  ),
                ),
            ],
            onChanged: (v) {
              _markDirty();
              setState(() => _type = v);
            },
            validator: (v) => v == null ? 'Selecciona el tipo' : null,
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: const Text('Fecha y hora del siniestro'),
            subtitle: Text(formatDateTime(_dateTime)),
            trailing: const Icon(Icons.edit),
            onTap: _pickDateTime,
          ),
          const SizedBox(height: 4),
          if (_lat == null)
            OutlinedButton.icon(
              onPressed: _locating ? null : _locate,
              icon: _locating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
              label: Text(
                _locating ? 'Obteniendo ubicación…' : 'Obtener ubicación GPS',
              ),
            )
          else ...[
            AccidentMap(
              latitude: _lat!,
              longitude: _lng!,
              address: _address!,
              height: 160,
              accuracyMeters: _accuracy,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  const Icon(Icons.gps_fixed, size: 16, color: Colors.green),
                  const SizedBox(width: 6),
                  Text('Precisión ±${_accuracy!.round()} m'),
                  const Spacer(),
                  TextButton(
                    onPressed: _locate,
                    child: const Text('Actualizar'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: _description,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: _asegurado
                  ? 'Relato de lo ocurrido'
                  : 'Observaciones del inspector',
              alignLabelWithHint: true,
              hintText: 'Describe cómo ocurrió y los daños visibles',
            ),
            validator: (v) => (v == null || v.trim().length < 10)
                ? 'Describe el siniestro (mín. 10 caracteres)'
                : null,
          ),
        ],
      ),
    );
  }

  Widget _photosStep() {
    final total = PhotoAngle.requiredAngles.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: _requiredDone / total,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 8),
        Text('$_requiredDone de $total fotos obligatorias capturadas'),
        const SizedBox(height: 8),
        for (final a in PhotoAngle.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: _photos.containsKey(a)
                  ? Colors.green.withValues(alpha: 0.15)
                  : null,
              child: Icon(
                _photos.containsKey(a) ? Icons.check : a.icon,
                color: _photos.containsKey(a) ? Colors.green : null,
              ),
            ),
            title: Text(a.required ? a.label : '${a.label} (opcional)'),
            subtitle: Text(
              _photos[a] == null
                  ? a.description
                  : '${_photos[a]!.fromGallery ? 'Galería' : 'Cámara'} · '
                        '${formatTime(_photos[a]!.timestamp)} · GPS ±${_photos[a]!.accuracy.round()} m',
            ),
            trailing: IconButton(
              icon: Icon(
                _photos.containsKey(a)
                    ? Icons.refresh
                    : Icons.photo_camera_outlined,
              ),
              onPressed: () => _capture(a),
            ),
            onTap: () => _capture(a),
          ),
        if (_photos.length < PhotoAngle.values.length)
          FilledButton.tonalIcon(
            onPressed: _captureNext,
            icon: const Icon(Icons.photo_camera),
            label: const Text('Capturar siguiente ángulo'),
          ),
      ],
    );
  }

  Widget _reviewStep() {
    final text = Theme.of(context).textTheme;
    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(k, style: text.bodySmall)),
          Expanded(child: Text(v)),
        ],
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            row(
              'Vehículo',
              '${_brand.text} ${_model.text} ${_year.text} · ${_plate.text.toUpperCase()}',
            ),
            row('Póliza', _policy.text),
            row('Tipo', _type?.label ?? '-'),
            row('Fecha', formatDateTime(_dateTime)),
            row('Ubicación', _address ?? '-'),
            row('Fotos', '${_photos.length} ($_requiredDone obligatorias)'),
            row('Observaciones', _description.text),
            const Divider(),
            Row(
              children: [
                const Icon(Icons.save_outlined, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Se guardará en el equipo y se sincronizará cuando haya conexión.',
                    style: text.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
