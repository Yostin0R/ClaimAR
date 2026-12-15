import 'package:flutter_test/flutter_test.dart';

import 'package:claimar/core/constants/enums.dart';
import 'package:claimar/shared/models/mock_repository.dart';

void main() {
  final repo = MockRepository.instance;

  test('El asegurado solo ve sus reclamos', () async {
    await repo.login('asegurado@claimar.app', MockRepository.demoPassword);
    expect(repo.visibleCases, isNotEmpty);
    expect(repo.visibleCases.every((c) => c.reportedById == 'u5'), isTrue);
  });

  test('La IA sugiere "no cubierto" si el plan no incluye el tipo', () async {
    await repo.login('asegurado@claimar.app', MockRepository.demoPassword);
    final policy = repo.myPolicies.firstWhere((p) => p.plan == 'Básico');
    final c = repo.addCase(
      vehicle: policy.vehicle,
      accidentType: AccidentType.incendio,
      latitude: -3.99,
      longitude: -79.2,
      address: 'Loja',
      accidentDateTime: DateTime.now(),
      description: 'Incendio en el motor',
      photos: [],
    );
    expect(c.origin, CaseOrigin.autoinspeccion);
    expect(c.status, CaseStatus.pendienteRevision);
    await repo.analyzeCase(c);
    expect(c.coverageIa, CoverageSuggestion.probablementeNoCubierto);
  });

  test('El inspector rectifica y programa visita', () async {
    await repo.login('inspector@claimar.app', MockRepository.demoPassword);
    final pending = repo.pendingReviews;
    expect(pending, isNotEmpty);
    final c = pending.first;
    repo.submitReview(
      c,
      confirmed: false,
      severity: Severity.moderado,
      coverage: CoverageSuggestion.requiereRevision,
      notes: 'Verificar en sitio',
      requiresVisit: true,
    );
    expect(c.status, CaseStatus.visitaProgramada);
    expect(c.effectiveSeverity, Severity.moderado);
    expect(repo.pendingReviews.contains(c), isFalse);
  });
}
