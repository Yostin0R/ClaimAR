.PHONY: help analyze test test-e2e fmt lint pub-get pub-upgrade build-apk build-web docker-up docker-down clean ci

help:
	@echo "ClaimAR — Makefile"
	@echo ""
	@echo "Móvil (Flutter):"
	@echo "  make analyze   Ejecutar flutter analyze"
	@echo "  make test      Ejecutar flutter test (unit + widget)"
	@echo "  make test-e2e  Ejecutar flutter test integration_test (requiere emulador Android)"
	@echo "  make fmt       Ejecutar flutter format"
	@echo "  make pub-get   Ejecutar flutter pub get"
	@echo "  make build-apk Generar APK de debug"
	@echo "  make build-web Generar build web"
	@echo ""
	@echo "ML (Python):"
	@echo "  make ml-test   Ejecutar pytest en services/ml"
	@echo "  make ml-lint   Ejecutar flake8 / pylint si existe"
	@echo ""
	@echo "Infraestructura:"
	@echo "  make docker-up   Levantar compose (postgres, ml, api, worker)"
	@echo "  make docker-down Bajar compose"
	@echo ""
	@echo "CI:"
	@echo "  make ci        Ejecutar analyze + test + ml-test"
	@echo "  make clean     Limpiar build y cache generados"

# ---------------------------------------------------------- Móvil

analyze:
	cd apps/mobile && flutter analyze

test:
	cd apps/mobile && flutter test

test-e2e:
	cd apps/mobile && flutter test integration_test/app_e2e_test.dart

fmt:
	cd apps/mobile && dart format lib/ test/ integration_test/ tool/

pub-get:
	cd apps/mobile && flutter pub get

pub-upgrade:
	cd apps/mobile && flutter pub upgrade

build-apk:
	cd apps/mobile && flutter build apk --debug

build-web:
	cd apps/mobile && flutter build web

clean:
	cd apps/mobile && flutter clean
	rm -rf apps/mobile/.dart_tool
	rm -rf services/ml/.pytest_cache
	find . -type d -name __pycache__ -not -path './.git/*' -exec rm -rf {} + 2>/dev/null || true

# ---------------------------------------------------------- ML

ml-test:
	cd services/ml && python -m pytest tests/ -v

ml-lint:
	cd services/ml && python -m flake8 src/ tests/ scripts/ 2>/dev/null || echo "flake8 no instalado; omitiendo"

# ---------------------------------------------------------- Infra

docker-up:
	docker compose up -d

docker-down:
	docker compose down

# ---------------------------------------------------------- CI

ci: analyze test ml-test
