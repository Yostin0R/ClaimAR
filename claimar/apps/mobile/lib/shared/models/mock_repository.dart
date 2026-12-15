import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/constants/enums.dart';
import '../models/models.dart';

/// Repositorio en memoria con datos simulados.
///
/// Reemplaza al backend mientras no exista la API: login, casos,
/// análisis IA, sincronización y notificaciones son simulados.
class MockRepository extends ChangeNotifier {
  MockRepository._() {
    _seed();
  }

  static final MockRepository instance = MockRepository._();

  /// Contraseña de prueba para todos los usuarios simulados.
  static const demoPassword = 'demo123';

  final List<AppUser> users = const [
    AppUser(
      id: 'u5',
      email: 'asegurado@claimar.app',
      fullName: 'Pedro Salinas',
      role: UserRole.asegurado,
      phone: '+593 99 000 0005',
    ),
    AppUser(
      id: 'u1',
      email: 'inspector@claimar.app',
      fullName: 'Carlos Mendoza',
      role: UserRole.inspector,
      phone: '+593 99 000 0001',
    ),
    AppUser(
      id: 'u2',
      email: 'ajustador@claimar.app',
      fullName: 'María Torres',
      role: UserRole.ajustador,
      phone: '+593 99 000 0002',
    ),
    AppUser(
      id: 'u3',
      email: 'supervisor@claimar.app',
      fullName: 'Luis Jaramillo',
      role: UserRole.supervisor,
      phone: '+593 99 000 0003',
    ),
    AppUser(
      id: 'u4',
      email: 'admin@claimar.app',
      fullName: 'Ana Castillo',
      role: UserRole.admin,
      phone: '+593 99 000 0004',
    ),
  ];

  AppUser? currentUser;
  final List<Policy> policies = [];
  final List<ClaimCase> cases = [];
  final List<AppNotification> notifications = [];
  bool offlineMode = false;
  DateTime? lastSync;
  int _caseCounter = 1270;

  // ---------------------------------------------------------------- Auth

  Future<AppUser?> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final normalized = email.trim().toLowerCase();
    for (final u in users) {
      // Se ignoran espacios al inicio o al final (autocompletado del teclado).
      if (u.email == normalized && password.trim() == demoPassword) {
        currentUser = u;
        notifyListeners();
        return u;
      }
    }
    return null;
  }

  /// Simula el ingreso biométrico con el primer usuario de prueba (asegurado).
  Future<AppUser> loginBiometric() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    currentUser = users.first;
    notifyListeners();
    return currentUser!;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  // --------------------------------------------------------------- Casos

  bool get isAsegurado => currentUser?.role == UserRole.asegurado;

  /// Casos visibles para el usuario actual (el asegurado solo ve los suyos).
  List<ClaimCase> get visibleCases => isAsegurado
      ? cases.where((c) => c.reportedById == currentUser!.id).toList()
      : cases;

  /// Bandeja del inspector: autoinspecciones pendientes, por prioridad.
  List<ClaimCase> get pendingReviews {
    final list = cases
        .where(
          (c) =>
              c.origin == CaseOrigin.autoinspeccion &&
              c.status == CaseStatus.pendienteRevision,
        )
        .toList();
    int score(ClaimCase c) =>
        (c.severityIa?.level ?? 0) * 10 +
        c.fraudFlags.length * 5 +
        (c.coverageIa == CoverageSuggestion.requiereRevision ? 3 : 0);
    list.sort((a, b) => score(b).compareTo(score(a)));
    return list;
  }

  List<Policy> get myPolicies => currentUser == null
      ? []
      : policies.where((p) => p.holderId == currentUser!.id).toList();

  Policy? policyByNumber(String number) {
    for (final p in policies) {
      if (p.number == number) return p;
    }
    return null;
  }

  ClaimCase? caseById(String id) {
    for (final c in cases) {
      if (c.id == id) return c;
    }
    return null;
  }

  String nextCaseNumber() => 'SIN-2026-00${_caseCounter + 1}';

  ClaimCase addCase({
    required Vehicle vehicle,
    required AccidentType accidentType,
    required double latitude,
    required double longitude,
    required String address,
    required DateTime accidentDateTime,
    required String description,
    required List<CasePhoto> photos,
  }) {
    _caseCounter++;
    final selfReport = isAsegurado;
    final c = ClaimCase(
      id: 'c$_caseCounter',
      caseNumber: 'SIN-2026-00$_caseCounter',
      vehicle: vehicle,
      origin: selfReport ? CaseOrigin.autoinspeccion : CaseOrigin.campo,
      reportedById: currentUser?.id,
      reportedByName: currentUser?.fullName,
      status: selfReport ? CaseStatus.pendienteRevision : CaseStatus.enProgreso,
      accidentType: accidentType,
      latitude: latitude,
      longitude: longitude,
      address: address,
      accidentDateTime: accidentDateTime,
      description: description,
      inspectorName: selfReport
          ? 'Por asignar'
          : (currentUser?.fullName ?? 'Inspector'),
      photos: photos,
      synced: false,
    );
    cases.insert(0, c);
    notifyListeners();
    // Con señal, las fotos empiezan a subir solas; sin señal quedan en cola.
    unawaited(sincronizarSiHayConexion());
    return c;
  }

  void updateStatus(ClaimCase c, CaseStatus status) {
    c.status = status;
    c.synced = false;
    notifications.insert(
      0,
      AppNotification(
        id: 'n${DateTime.now().microsecondsSinceEpoch}',
        title: 'Cambio de estado',
        body: '${c.caseNumber} ahora está "${status.label}".',
        date: DateTime.now(),
        kind: NotificationKind.cambioEstado,
        caseId: c.id,
      ),
    );
    notifyListeners();
  }

  void toggleFavorite(ClaimCase c) {
    c.favorite = !c.favorite;
    notifyListeners();
  }

  // ------------------------------------------------------------- IA (sim)

  /// Simula el pipeline IA: detección de partes + clasificación 4 clases.
  Future<void> analyzeCase(ClaimCase c) async {
    await Future<void>.delayed(const Duration(milliseconds: 2400));
    final rnd = Random(c.caseNumber.hashCode);
    final candidates = _partsFor(c.accidentType);
    final count = 1 + rnd.nextInt(min(3, candidates.length));
    candidates.shuffle(rnd);

    final base = switch (c.accidentType) {
      AccidentType.vuelco || AccidentType.incendio => 2,
      AccidentType.choque || AccidentType.colisionObjeto => 1,
      _ => 0,
    };

    c.damages = [
      for (final part in candidates.take(count))
        Damage(
          part: part,
          severity: Severity.values[min(3, base + rnd.nextInt(2))],
          confidence: 0.70 + rnd.nextDouble() * 0.27,
          description: _damageText[rnd.nextInt(_damageText.length)],
        ),
    ];
    final worst = c.damages
        .map((d) => d.severity)
        .reduce((a, b) => a.level >= b.level ? a : b);
    c.severityIa = worst;
    c.severityConfidence = 0.72 + rnd.nextDouble() * 0.23;
    c.fraudFlags = [if (c.photos.any((p) => p.fromGallery)) 'foto_repetida'];
    _suggestCoverage(c);
    c.synced = false;
    notifications.insert(
      0,
      AppNotification(
        id: 'n${DateTime.now().microsecondsSinceEpoch}',
        title: 'Análisis IA completado',
        body:
            '${c.caseNumber}: severidad ${worst.label} '
            '(${(c.severityConfidence! * 100).round()}%).',
        date: DateTime.now(),
        kind: NotificationKind.analisisIa,
        caseId: c.id,
      ),
    );
    notifyListeners();
  }

  /// Reglas simuladas de la sugerencia de cobertura (ver spec §5.1).
  void _suggestCoverage(ClaimCase c) {
    final policy = policyByNumber(c.vehicle.policyNumber);
    if (policy == null) {
      c.coverageIa = CoverageSuggestion.requiereRevision;
      c.coverageReason =
          'No se encontró la póliza ${c.vehicle.policyNumber}. Verificar datos.';
    } else if (!policy.coveredTypes.contains(c.accidentType)) {
      c.coverageIa = CoverageSuggestion.probablementeNoCubierto;
      c.coverageReason =
          'El plan ${policy.plan} de la póliza ${policy.number} '
          'no incluye "${c.accidentType.label}".';
    } else if (c.fraudFlags.isNotEmpty || (c.severityConfidence ?? 0) < 0.75) {
      c.coverageIa = CoverageSuggestion.requiereRevision;
      c.coverageReason = c.fraudFlags.isNotEmpty
          ? 'El tipo de siniestro está cubierto, pero hay alertas que un '
                'inspector debe revisar.'
          : 'El tipo de siniestro está cubierto, pero la confianza del '
                'análisis es baja.';
    } else {
      c.coverageIa = CoverageSuggestion.probablementeCubierto;
      c.coverageReason =
          'El plan ${policy.plan} cubre '
          '"${c.accidentType.label}" y las fotos son coherentes con el relato.';
    }
  }

  // ------------------------------------------------------ Revisión inspector

  /// El inspector confirma o rectifica el análisis de la IA.
  void submitReview(
    ClaimCase c, {
    required bool confirmed,
    required Severity severity,
    required CoverageSuggestion coverage,
    required String notes,
    required bool requiresVisit,
  }) {
    final name = currentUser?.fullName ?? 'Inspector';
    c.review = InspectorReview(
      inspectorName: name,
      confirmed: confirmed,
      severity: severity,
      coverage: coverage,
      notes: notes,
      requiresVisit: requiresVisit,
      date: DateTime.now(),
    );
    c.inspectorName = name;
    c.status = requiresVisit
        ? CaseStatus.visitaProgramada
        : CaseStatus.revisado;
    c.synced = false;
    notifications.insert(
      0,
      AppNotification(
        id: 'n${DateTime.now().microsecondsSinceEpoch}',
        title: requiresVisit ? 'Visita programada' : 'Reclamo revisado',
        body: requiresVisit
            ? '${c.caseNumber}: un inspector irá a verificar el vehículo.'
            : '${c.caseNumber}: el inspector ${confirmed ? 'confirmó' : 'rectificó'} '
                  'el análisis (${coverage.label}).',
        date: DateTime.now(),
        kind: NotificationKind.cambioEstado,
        caseId: c.id,
      ),
    );
    notifyListeners();
  }

  // -------------------------------------------------------- Sincronización

  List<ClaimCase> get pendingSync => cases.where((c) => !c.synced).toList();

  /// Cola de subida: fotos guardadas en el equipo que aún no llegan al
  /// servidor, en orden de captura.
  List<(ClaimCase, CasePhoto)> get colaFotos => [
    for (final c in cases)
      for (final p in c.photos)
        if (!p.synced) (c, p),
  ];

  /// true mientras se suben fotos (la pantalla Sincronización muestra el
  /// avance foto por foto).
  bool sincronizando = false;

  /// Al recuperar la conexión se sube sola la cola pendiente.
  void setOfflineMode(bool value) {
    final volvio = offlineMode && !value;
    offlineMode = value;
    notifyListeners();
    if (volvio) unawaited(sincronizarSiHayConexion());
  }

  /// Intenta subir lo pendiente sin molestar si no hay señal. Se llama al
  /// guardar un caso y al volver la conexión.
  Future<void> sincronizarSiHayConexion() async {
    if (offlineMode || sincronizando || pendingSync.isEmpty) return;
    try {
      await syncAll();
    } on StateError {
      // Se perdió la señal a mitad de camino: lo pendiente sigue en cola.
    }
  }

  /// Sube la cola foto por foto y luego marca los casos. Devuelve la
  /// cantidad de casos sincronizados. Lanza [StateError] sin conexión; lo
  /// que ya se subió queda marcado y el resto espera en la cola.
  Future<int> syncAll() async {
    if (offlineMode) {
      throw StateError(
        'Sin conexión. Los datos siguen guardados en el equipo.',
      );
    }
    if (sincronizando) return 0;
    sincronizando = true;
    notifyListeners();
    try {
      // Subida simulada: aún no hay backend. Cada foto tarda un poco y se
      // detiene si se pierde la conexión.
      for (final (_, foto) in colaFotos) {
        await Future<void>.delayed(const Duration(milliseconds: 350));
        if (offlineMode) {
          throw StateError(
            'Se perdió la conexión. Lo que falta se subirá al volver.',
          );
        }
        foto.synced = true;
        notifyListeners();
      }
      final pending = pendingSync;
      await Future<void>.delayed(const Duration(milliseconds: 300));
      for (final c in pending) {
        c.synced = true;
      }
      lastSync = DateTime.now();
      if (pending.isNotEmpty) {
        notifications.insert(
          0,
          AppNotification(
            id: 'n${DateTime.now().microsecondsSinceEpoch}',
            title: 'Sincronización completada',
            body: '${pending.length} caso(s) enviados al servidor.',
            date: DateTime.now(),
            kind: NotificationKind.syncCompleta,
          ),
        );
      }
      return pending.length;
    } finally {
      sincronizando = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------------- Notificaciones

  int get unreadCount => notifications.where((n) => !n.read).length;

  void markRead(AppNotification n) {
    n.read = true;
    notifyListeners();
  }

  void markAllRead() {
    for (final n in notifications) {
      n.read = true;
    }
    notifyListeners();
  }

  // ------------------------------------------------------------- Semilla

  List<VehiclePart> _partsFor(AccidentType type) => switch (type) {
    AccidentType.choque || AccidentType.colisionObjeto => [
      VehiclePart.paragolpesDelantero,
      VehiclePart.capo,
      VehiclePart.faroDelanteroIzq,
      VehiclePart.faroDelanteroDer,
      VehiclePart.puertaDelanteraIzq,
    ],
    AccidentType.caidaObjetos || AccidentType.fenomenoNatural => [
      VehiclePart.capo,
      VehiclePart.puertaDelanteraDer,
      VehiclePart.puertaTraseraIzq,
    ],
    _ => VehiclePart.values.toList(),
  };

  static const _damageText = [
    'Abolladura profunda con pérdida de pintura.',
    'Rayones superficiales en varias zonas.',
    'Deformación estructural visible.',
    'Rotura y desprendimiento parcial.',
    'Fisura en la pieza y anclajes dañados.',
  ];

  List<CasePhoto> _photos(
    double lat,
    double lng,
    DateTime date, {
    bool synced = true,
  }) {
    var i = 0;
    return [
      for (final a in PhotoAngle.requiredAngles)
        CasePhoto(
          angle: a,
          timestamp: date.add(Duration(minutes: 20 + 2 * i++)),
          latitude: lat + 0.00002 * i,
          longitude: lng - 0.00002 * i,
          synced: synced,
        ),
    ];
  }

  void _seed() {
    final now = DateTime.now();

    final d1 = now.subtract(const Duration(hours: 5));
    final d3 = now.subtract(const Duration(days: 2, hours: 3));
    final d4 = now.subtract(const Duration(days: 6));
    final d5 = now.subtract(const Duration(days: 1, hours: 2));
    final d6 = now.subtract(const Duration(hours: 3));

    const kiaRio = Vehicle(
      plate: 'LCD-9012',
      brand: 'Kia',
      model: 'Rio',
      year: 2021,
      color: 'Rojo',
      policyNumber: 'POL-90551',
    );
    const nissanVersa = Vehicle(
      plate: 'LBD-2468',
      brand: 'Nissan',
      model: 'Versa',
      year: 2023,
      color: 'Plata',
      policyNumber: 'POL-30418',
    );

    policies.addAll([
      Policy(
        number: 'POL-90551',
        holderId: 'u5',
        plan: 'Todo riesgo',
        vehicle: kiaRio,
        coveredTypes: AccidentType.values.toSet(),
        exclusions: const ['Conducción en estado etílico', 'Uso comercial'],
      ),
      const Policy(
        number: 'POL-30418',
        holderId: 'u5',
        plan: 'Básico',
        vehicle: nissanVersa,
        coveredTypes: {
          AccidentType.choque,
          AccidentType.colisionObjeto,
          AccidentType.atropello,
          AccidentType.robo,
        },
        exclusions: ['Fenómenos naturales', 'Incendio', 'Vuelco'],
      ),
      for (final n in ['POL-88213', 'POL-77102', 'POL-65234', 'POL-71420'])
        Policy(
          number: n,
          holderId: 'otros',
          plan: 'Todo riesgo',
          vehicle: kiaRio,
          coveredTypes: AccidentType.values.toSet(),
        ),
    ]);

    cases.addAll([
      ClaimCase(
        id: 'c1234',
        caseNumber: 'SIN-2026-001234',
        vehicle: const Vehicle(
          plate: 'LBC-1234',
          brand: 'Toyota',
          model: 'Corolla',
          year: 2022,
          color: 'Blanco',
          policyNumber: 'POL-88213',
          vin: '9BR53ZEC2N1234567',
        ),
        status: CaseStatus.enProgreso,
        accidentType: AccidentType.choque,
        latitude: -3.99313,
        longitude: -79.20422,
        address: 'Av. Universitaria y Mercadillo, Loja',
        accidentDateTime: d1,
        description:
            'Choque lateral izquierdo. Paragolpes y puerta delantera '
            'con abolladura profunda. Faros intactos.',
        inspectorName: 'Carlos Mendoza',
        severityIa: Severity.grave,
        severityConfidence: 0.87,
        damages: const [
          Damage(
            part: VehiclePart.paragolpesDelantero,
            severity: Severity.grave,
            confidence: 0.91,
            description: 'Rotura y desprendimiento parcial.',
          ),
          Damage(
            part: VehiclePart.capo,
            severity: Severity.moderado,
            confidence: 0.82,
            description: 'Abolladura con pérdida de pintura.',
          ),
          Damage(
            part: VehiclePart.puertaDelanteraIzq,
            severity: Severity.grave,
            confidence: 0.88,
            description: 'Deformación estructural visible.',
          ),
        ],
        photos: _photos(-3.99313, -79.20422, d1),
      ),
      ClaimCase(
        id: 'c1241',
        caseNumber: 'SIN-2026-001241',
        vehicle: const Vehicle(
          plate: 'LAA-5678',
          brand: 'Chevrolet',
          model: 'Sail',
          year: 2019,
          color: 'Gris',
          policyNumber: 'POL-77102',
        ),
        status: CaseStatus.asignado,
        accidentType: AccidentType.colisionObjeto,
        latitude: -4.00720,
        longitude: -79.20150,
        address: 'Av. Pío Jaramillo y Catacocha, Loja',
        accidentDateTime: now.subtract(const Duration(hours: 1, minutes: 30)),
        description:
            'Colisión contra poste de alumbrado. Pendiente de inspección.',
        inspectorName: 'Carlos Mendoza',
      ),
      ClaimCase(
        id: 'c1250',
        caseNumber: 'SIN-2026-001250',
        vehicle: kiaRio,
        origin: CaseOrigin.autoinspeccion,
        reportedById: 'u5',
        reportedByName: 'Pedro Salinas',
        coverageIa: CoverageSuggestion.probablementeCubierto,
        coverageReason:
            'El plan Todo riesgo cubre "Fenómeno natural" y las '
            'fotos son coherentes con el relato.',
        status: CaseStatus.pendienteRevision,
        accidentType: AccidentType.fenomenoNatural,
        latitude: -3.98110,
        longitude: -79.20510,
        address: 'Av. 8 de Diciembre, Loja',
        accidentDateTime: d3,
        description: 'Granizada fuerte. Abolladuras pequeñas en capó.',
        inspectorName: 'Por asignar',
        severityIa: Severity.leve,
        severityConfidence: 0.81,
        damages: const [
          Damage(
            part: VehiclePart.capo,
            severity: Severity.leve,
            confidence: 0.81,
            description: 'Abolladuras pequeñas por granizo.',
          ),
        ],
        photos: _photos(-3.98110, -79.20510, d3),
      ),
      ClaimCase(
        id: 'c1257',
        caseNumber: 'SIN-2026-001257',
        vehicle: const Vehicle(
          plate: 'LBF-3456',
          brand: 'Hyundai',
          model: 'Tucson',
          year: 2020,
          color: 'Negro',
          policyNumber: 'POL-65234',
        ),
        status: CaseStatus.revisado,
        accidentType: AccidentType.vuelco,
        latitude: -3.95020,
        longitude: -79.22090,
        address: 'Vía Loja - Catamayo, km 6',
        accidentDateTime: d4,
        description: 'Vuelco en curva. Techo y laterales deformados.',
        inspectorName: 'Carlos Mendoza',
        severityIa: Severity.perdidaTotal,
        severityConfidence: 0.93,
        fraudFlags: const ['danio_previo'],
        damages: const [
          Damage(
            part: VehiclePart.puertaDelanteraDer,
            severity: Severity.perdidaTotal,
            confidence: 0.94,
            description: 'Deformación estructural visible.',
          ),
          Damage(
            part: VehiclePart.puertaTraseraDer,
            severity: Severity.grave,
            confidence: 0.89,
            description: 'Deformación y rotura de cristal.',
          ),
          Damage(
            part: VehiclePart.capo,
            severity: Severity.grave,
            confidence: 0.86,
            description: 'Hundimiento del capó.',
          ),
        ],
        photos: _photos(-3.95020, -79.22090, d4),
      ),
      ClaimCase(
        id: 'c1262',
        caseNumber: 'SIN-2026-001262',
        vehicle: const Vehicle(
          plate: 'LAB-7890',
          brand: 'Suzuki',
          model: 'Vitara',
          year: 2018,
          color: 'Azul',
          policyNumber: 'POL-71420',
        ),
        status: CaseStatus.enProgreso,
        accidentType: AccidentType.choque,
        latitude: -3.99870,
        longitude: -79.19880,
        address: 'Calle Bolívar y Rocafuerte, Loja',
        accidentDateTime: d5,
        description:
            'Alcance por detrás en semáforo. Paragolpes trasero hundido.',
        inspectorName: 'Carlos Mendoza',
        severityIa: Severity.moderado,
        severityConfidence: 0.76,
        fraudFlags: const ['gps_sospechoso'],
        damages: const [
          Damage(
            part: VehiclePart.paragolpesTrasero,
            severity: Severity.moderado,
            confidence: 0.79,
            description: 'Paragolpes hundido y fisurado.',
          ),
        ],
        photos: _photos(-3.99870, -79.19880, d5, synced: false),
        synced: false,
      ),
      ClaimCase(
        id: 'c1265',
        caseNumber: 'SIN-2026-001265',
        vehicle: nissanVersa,
        origin: CaseOrigin.autoinspeccion,
        reportedById: 'u5',
        reportedByName: 'Pedro Salinas',
        status: CaseStatus.pendienteRevision,
        accidentType: AccidentType.fenomenoNatural,
        latitude: -3.97650,
        longitude: -79.21030,
        address: 'Av. Orillas del Zamora, Loja',
        accidentDateTime: d6,
        description:
            'El río se desbordó y el agua llegó hasta las puertas. '
            'El auto no enciende.',
        inspectorName: 'Por asignar',
        severityIa: Severity.grave,
        severityConfidence: 0.84,
        coverageIa: CoverageSuggestion.probablementeNoCubierto,
        coverageReason:
            'El plan Básico de la póliza POL-30418 no incluye '
            '"Fenómeno natural".',
        damages: const [
          Damage(
            part: VehiclePart.puertaDelanteraIzq,
            severity: Severity.grave,
            confidence: 0.84,
            description: 'Marcas de agua y lodo en el interior de la puerta.',
          ),
          Damage(
            part: VehiclePart.paragolpesDelantero,
            severity: Severity.moderado,
            confidence: 0.78,
            description: 'Restos de lodo y desprendimiento parcial.',
          ),
        ],
        photos: _photos(-3.97650, -79.21030, d6),
      ),
    ]);

    notifications.addAll([
      AppNotification(
        id: 'n1',
        title: 'Nuevo caso asignado',
        body: 'SIN-2026-001241 · Chevrolet Sail LAA-5678 en Av. Pío Jaramillo.',
        date: now.subtract(const Duration(hours: 1, minutes: 20)),
        kind: NotificationKind.nuevoCaso,
        caseId: 'c1241',
      ),
      AppNotification(
        id: 'n2',
        title: 'Cambio de estado',
        body: 'SIN-2026-001257 fue marcado como "Revisado" por el ajustador.',
        date: now.subtract(const Duration(hours: 20)),
        kind: NotificationKind.cambioEstado,
        caseId: 'c1257',
      ),
      AppNotification(
        id: 'n3',
        title: 'Sincronización completada',
        body: '3 casos y 21 fotos enviados al servidor.',
        date: now.subtract(const Duration(days: 1, hours: 4)),
        kind: NotificationKind.syncCompleta,
        read: true,
      ),
    ]);

    lastSync = now.subtract(const Duration(days: 1, hours: 4));
  }
}
