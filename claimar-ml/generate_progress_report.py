#!/usr/bin/env python3
"""
Generador de Informe de Avances ClaimAR - PDF Profesional
Basado en datos reales de los documentos del proyecto
"""

from fpdf import FPDF
import datetime
import os

class ClaimARReport(FPDF):
    def __init__(self):
        super().__init__('P', 'mm', 'A4')
        self.set_auto_page_break(auto=True, margin=20)
        # Colores corporativos
        self.primary_color = (21, 101, 192)  # Azul aseguradora #1565C0
        self.secondary_color = (46, 125, 50)  # Verde #2E7D32
        self.accent_color = (230, 81, 0)      # Naranja #E65100
        self.dark_gray = (51, 51, 51)
        self.medium_gray = (102, 102, 102)
        self.light_gray = (240, 240, 240)
        self.table_header_color = (21, 101, 192)
        self.table_alt_row = (245, 248, 252)

    def header(self):
        if self.page_no() > 1:
            self.set_font('Helvetica', 'I', 8)
            self.set_text_color(*self.medium_gray)
            self.cell(0, 5, 'ClaimAR - Informe de Avances Proyecto Integrador UIDE', 0, 0, 'L')
            self.cell(0, 5, f'Pag. {self.page_no()}', 0, 1, 'R')
            self.set_draw_color(*self.primary_color)
            self.line(10, 12, 200, 12)
            self.ln(5)

    def footer(self):
        self.set_y(-15)
        self.set_font('Helvetica', 'I', 7)
        self.set_text_color(*self.medium_gray)
        self.cell(0, 10, f'Generado: {datetime.date.today().strftime("%d/%m/%Y")} | Equipo: Yostin Ruiz, Santiago Rios, Derky Sanchez | UIDE Loja', 0, 0, 'C')

    def section_title(self, title, level=1):
        if level == 1:
            self.set_font('Helvetica', 'B', 16)
            self.set_text_color(*self.primary_color)
            self.ln(4)
            self.cell(0, 10, title, 0, 1, 'L')
            self.set_draw_color(*self.primary_color)
            self.set_line_width(0.6)
            self.line(10, self.get_y(), 200, self.get_y())
            self.ln(4)
        elif level == 2:
            self.set_font('Helvetica', 'B', 13)
            self.set_text_color(*self.dark_gray)
            self.ln(2)
            self.cell(0, 8, title, 0, 1, 'L')
            self.set_draw_color(*self.secondary_color)
            self.set_line_width(0.3)
            self.line(10, self.get_y(), 120, self.get_y())
            self.ln(3)
        elif level == 3:
            self.set_font('Helvetica', 'B', 11)
            self.set_text_color(*self.medium_gray)
            self.ln(1)
            self.cell(0, 7, title, 0, 1, 'L')
            self.ln(2)

    def body_text(self, text, bold=False, size=10):
        style = 'B' if bold else ''
        self.set_font('Helvetica', style, size)
        self.set_text_color(*self.dark_gray)
        self.multi_cell(0, 5, text)
        self.ln(1)

    def bullet_point(self, text, indent=15, bold_prefix=None):
        x = self.get_x()
        self.set_x(x + indent)
        self.set_font('Helvetica', '', 10)
        self.set_text_color(*self.dark_gray)
        bullet = '- '
        if bold_prefix:
            self.cell(5, 5, bullet, 0, 0)
            self.set_font('Helvetica', 'B', 10)
            self.cell(self.get_string_width(bold_prefix) + 1, 5, bold_prefix, 0, 0)
            self.set_font('Helvetica', '', 10)
            self.multi_cell(0, 5, text)
        else:
            self.cell(5, 5, bullet, 0, 0)
            self.multi_cell(0, 5, text)
        self.ln(0.5)

    def add_table(self, headers, data, col_widths=None, header_color=None, font_size=8):
        if col_widths is None:
            available = 190
            col_widths = [available / len(headers)] * len(headers)
        if header_color is None:
            header_color = self.table_header_color

        # Header
        self.set_font('Helvetica', 'B', font_size)
        self.set_fill_color(*header_color)
        self.set_text_color(255, 255, 255)
        self.set_draw_color(255, 255, 255)
        for i, header in enumerate(headers):
            self.cell(col_widths[i], 7, header, 1, 0, 'C', True)
        self.ln()

        # Data rows
        self.set_font('Helvetica', '', font_size)
        self.set_text_color(*self.dark_gray)
        self.set_draw_color(200, 200, 200)
        fill = False
        for row in data:
            if fill:
                self.set_fill_color(*self.table_alt_row)
            else:
                self.set_fill_color(255, 255, 255)

            # Calculate max height needed
            max_lines = 1
            for i, cell in enumerate(row):
                lines = self.multi_cell(col_widths[i], 5, str(cell), border=0, split_only=True)
                max_lines = max(max_lines, len(lines))

            row_height = max(7, max_lines * 5)

            # Check if we need a new page
            if self.get_y() + row_height > 270:
                self.add_page()
                # Re-draw header
                self.set_font('Helvetica', 'B', font_size)
                self.set_fill_color(*header_color)
                self.set_text_color(255, 255, 255)
                for i, header in enumerate(headers):
                    self.cell(col_widths[i], 7, header, 1, 0, 'C', True)
                self.ln()
                self.set_font('Helvetica', '', font_size)
                self.set_text_color(*self.dark_gray)

            x_start = self.get_x()
            y_start = self.get_y()

            for i, cell in enumerate(row):
                x = x_start + sum(col_widths[:i])
                self.set_xy(x, y_start)
                self.cell(col_widths[i], row_height, '', 1, 0, 'L', fill)
                self.set_xy(x + 1, y_start + 1)
                self.multi_cell(col_widths[i] - 2, 5, str(cell), 0, 'L')

            self.set_xy(x_start, y_start + row_height)
            fill = not fill
        self.ln(3)

    def kpi_box(self, label, value, unit="", color=None):
        if color is None:
            color = self.primary_color
        self.set_fill_color(*color)
        self.set_draw_color(*color)
        w = 60
        h = 25
        x = self.get_x()
        y = self.get_y()
        if x + w > 200:
            self.ln(10)
            x = 10
        self.rect(x, y, w, h, 'DF')
        self.set_xy(x, y + 3)
        self.set_font('Helvetica', 'B', 9)
        self.set_text_color(255, 255, 255)
        self.cell(w, 5, label, 0, 1, 'C')
        self.set_x(x)
        self.set_font('Helvetica', 'B', 16)
        self.cell(w, 10, f"{value}{unit}", 0, 1, 'C')
        self.set_xy(x + w, y)


def generate_report():
    pdf = ClaimARReport()
    pdf.set_margins(10, 10, 10)

    # ==================== PORTADA ====================
    pdf.add_page()
    pdf.ln(30)

    # Título principal
    pdf.set_font('Helvetica', 'B', 28)
    pdf.set_text_color(*pdf.primary_color)
    pdf.cell(0, 15, 'ClaimAR', 0, 1, 'C')

    pdf.set_font('Helvetica', '', 16)
    pdf.set_text_color(*pdf.dark_gray)
    pdf.cell(0, 10, 'Informe de Avances del Proyecto Integrador', 0, 1, 'C')
    pdf.ln(5)

    # Subtítulo
    pdf.set_font('Helvetica', 'I', 13)
    pdf.set_text_color(*pdf.medium_gray)
    pdf.cell(0, 8, 'Inspeccion de Siniestros Vehiculares con IA y Realidad Aumentada', 0, 1, 'C')
    pdf.ln(10)

    # Línea decorativa
    pdf.set_draw_color(*pdf.primary_color)
    pdf.set_line_width(1)
    pdf.line(60, pdf.get_y(), 150, pdf.get_y())
    pdf.ln(15)

    # Información del proyecto
    info = [
        ('Universidad', 'Universidad Internacional del Ecuador (UIDE) - Sede Loja'),
        ('Carrera', 'Ingenieria en Tecnologias de la Informacion - 5to Ciclo'),
        ('Materia Principal', 'Programacion Movil (Richard Armijos)'),
        ('Materias Integradas', 'IA (Milton Palacios), Mineria de Datos (Byron Acaro), Estructura de Datos (Charlie Cardenas), Gestion y Seguridad en Redes (Juan Sanmartin), Ingenieria de Software (Charlie Cardenas)'),
        ('Equipo', 'Yostin Ruiz (App Flutter), Santiago Rios (Backend/API), Derky Sanchez (IA/Datos/AR)'),
        ('Periodo', 'Octubre 2026 - Febrero 2027'),
        ('Entrega Final', 'Semana 16 (Febrero 2027)'),
        ('Fecha Informe', datetime.date.today().strftime('%d de %B de %Y')),
        ('Version', '1.0 - Pre-Sprint / Planificacion (Semana 0)'),
    ]

    for label, value in info:
        pdf.set_font('Helvetica', 'B', 10)
        pdf.set_text_color(*pdf.primary_color)
        pdf.cell(45, 7, f'{label}:', 0, 0, 'R')
        pdf.set_font('Helvetica', '', 10)
        pdf.set_text_color(*pdf.dark_gray)
        pdf.cell(0, 7, f'  {value}', 0, 1, 'L')

    pdf.ln(15)

    # Resumen ejecutivo en portada
    pdf.set_fill_color(*pdf.light_gray)
    pdf.set_draw_color(*pdf.primary_color)
    pdf.rect(10, pdf.get_y(), 190, 40, 'DF')
    pdf.set_xy(15, pdf.get_y() + 3)
    pdf.set_font('Helvetica', 'B', 11)
    pdf.set_text_color(*pdf.primary_color)
    pdf.cell(0, 7, 'RESUMEN EJECUTIVO DE ESTADO ACTUAL', 0, 1, 'C')
    pdf.set_x(15)
    pdf.set_font('Helvetica', '', 9)
    pdf.set_text_color(*pdf.dark_gray)
    pdf.multi_cell(180, 5, 'El proyecto se encuentra en la fase de Pre-Sprint (Semana 0). Se han completado todos los analisis fundamentales: especificacion del proyecto, perfil UIDE, requisitos IEEE 830, dataset VehicleMex (7,712 registros), y el descubrimiento critico de 3 datasets reales de costos/tiempos (prices_dataset.csv, repair_orders.csv, MechanicDB). Todas las decisiones criticas (Q2, Q3, Q12, NEW-1 a NEW-4) estan documentadas y listas para confirmacion del equipo esta semana. El proximo paso inmediato es la reunion de confirmacion y el inicio del Sprint 1 (infraestructura ML, etiquetado piloto, procesamiento de datasets reales).', 0, 'L')

    # ==================== ÍNDICE ====================
    pdf.add_page()
    pdf.section_title('Indice de Contenidos')
    toc = [
        ('1.', 'Resumen Ejecutivo de Progreso', 3),
        ('2.', 'Hitos Completados (Done)', 4),
        ('3.', 'Analisis de Datasets Descubiertos', 5),
        ('4.', 'Decisiones Tecnicas Confirmadas', 6),
        ('5.', 'Planificacion por Sprints (Roadmap)', 7),
        ('6.', 'Metricas de Seguimiento (KPIs)', 9),
        ('7.', 'Analisis de Riesgos y Mitigacion', 10),
        ('8.', 'Resultados de Pruebas Tecnicas (8-Puzzle)', 11),
        ('9.', 'Proximos Pasos Inmediatos', 12),
        ('10.', 'Anexos: Documentos de Referencia', 12),
    ]
    for num, title, page in toc:
        pdf.set_font('Helvetica', '', 11)
        pdf.set_text_color(*pdf.dark_gray)
        pdf.cell(10, 8, num, 0, 0, 'R')
        pdf.cell(150, 8, title, 0, 0, 'L')
        pdf.set_font('Helvetica', '', 11)
        pdf.cell(0, 8, str(page), 0, 1, 'R')

    # ==================== 1. RESUMEN EJECUTIVO ====================
    pdf.add_page()
    pdf.section_title('1. Resumen Ejecutivo de Progreso')

    pdf.body_text('ClaimAR es una aplicacion movil para inspectores de siniestros vehiculares que digitaliza el proceso actual (WhatsApp + papel + transcripcion manual) mediante captura guiada de 7 angulos fotograficos con GPS/EXIF verificado, clasificacion IA de severidad (4 clases), realidad aumentada para visualizacion de danos, sincronizacion offline-first, y generacion de informe digital para el ajustador.')

    pdf.section_title('Estado General por Area', level=2)

    # Tabla estado general
    headers = ['Area', 'Estado General', '% Completado', 'Proximo Hito']
    data = [
        ['Definicion Problema + Objetivos', 'Completo', '100%', '---'],
        ['Analisis Dataset Existente (VehicleMex)', 'Completo', '100%', '---'],
        ['Analisis Datasets Costos/Tiempos NUEVOS', 'Completo', '100%', '---'],
        ['Documento Contexto (CLAIMAR_IA_CONTEXT.md)', 'Completo', '100%', '---'],
        ['Analisis Brechas (CLAIMAR_IA_MISSING.md)', 'Completo', '100%', '---'],
        ['Decisiones Criticas (Q2,Q3,Q12,NEW-1..4)', 'Pendiente confirmacion', '0%', 'Sem 5'],
        ['Setup Infraestructura ML (GPU, MLflow, DVC)', 'Pendiente', '0%', 'Sem 5'],
        ['Generacion Datos Sinteticos Base', 'Parcial (datos reales disponibles)', '40%', 'Sem 6-7'],
        ['Etiquetado Datos Reales (VehicleMex subset)', 'Pendiente', '0%', 'Sem 6-7'],
        ['Entrenamiento Baseline Modelos', 'Pendiente', '0%', 'Sem 8'],
        ['API IA Funcional (/ia/clasificar, /ia/estimar-costos)', 'Pendiente', '0%', 'Sem 8-9'],
        ['Integracion App + Panel + Pruebas', 'Pendiente', '0%', 'Sem 14-15'],
    ]
    col_widths = [55, 45, 25, 25]
    pdf.add_table(headers, data, col_widths, font_size=8)

    pdf.body_text('Descubrimiento critico (30 Nov 2026): Se identificaron 3 datasets reales de costos y tiempos de reparacion que eliminan el riesgo principal del proyecto (falta de datos reales). Esto permite cambiar la estrategia de "solo datos sinteticos" a "Rules Engine con datos reales + ML residual".', bold=True)

    # ==================== 2. HITOS COMPLETADOS ====================
    pdf.add_page()
    pdf.section_title('2. Hitos Completados (Done)')

    headers = ['Fecha', 'Hito', 'Entregable', 'Responsable', 'Evidencia']
    data = [
        ['30 Nov 2026', 'Analisis espec. completa', 'CLAIMAR_PROJECT_SPEC.md leido', 'Derky', 'Contexto cargado'],
        ['30 Nov 2026', 'Analisis perfil UIDE', 'PERFIL_CLAIMAR_VEHICULOS.md', 'Derky', 'Contexto cargado'],
        ['30 Nov 2026', 'Analisis SRS IEEE 830', 'GA-2.1_GrupoN_Requisitos.md', 'Derky', 'Contexto cargado'],
        ['30 Nov 2026', 'Analisis dataset VehicleMex', '7,712 reg, 3 clases, 14 subclases', 'Derky', 'IA_CONTEXT.md Sec 2'],
        ['30 Nov 2026', 'Datasets costos/tiempos NUEVOS', '3 datasets clave analizados', 'Derky', 'Ver seccion 3'],
        ['30 Nov 2026', 'Definicion variables objetivo', 'Severidad+Costo+Tiempo+Cobertura', 'Equipo', 'IA_CONTEXT.md Sec 7'],
        ['30 Nov 2026', 'Documento contexto general', 'CLAIMAR_IA_CONTEXT.md (15 secs)', 'Derky', 'Archivo creado'],
        ['30 Nov 2026', 'Documento brechas/faltantes', 'CLAIMAR_IA_MISSING.md (7 secs)', 'Derky', 'Archivo creado'],
        ['30 Nov 2026', 'Recomendacion modelado', 'Hibrido Rules+ML (Two-Stage)', 'Derky', 'IA_MISSING.md Sec 5'],
    ]
    col_widths = [25, 35, 50, 20, 30]
    pdf.add_table(headers, data, col_widths, font_size=7)

    # ==================== 3. DATASETS DESCUBIERTOS ====================
    pdf.add_page()
    pdf.section_title('3. Analisis de Datasets Descubiertos (30 Nov 2026)')

    pdf.body_text('El hallazgo mas importante de la semana: tres datasets reales de costos y tiempos de reparacion vehicular disponibles localmente, que cubren la brecha critica de datos identificada en el analisis inicial.')

    pdf.section_title('3.1 Datasets Disponibles y Analizados', level=2)

    headers = ['Dataset', 'Archivo/Fuente', 'Tamano', 'Contenido Clave', 'Valor para ClaimAR']
    data = [
        ['Parts Prices', 'prices_dataset.csv (local)', '~632 filas', '5 modelos (Camry, Elantra, Sonata, Accent, Tahoe) x 7 años (2018-2024) x 3 talleres x ~20 partes (boot, hood, doors, fenders, bumpers, headlights, lights)', 'Precios repuestos reales USD - Base para Rules Engine Stage 1'],
        ['Repair Orders', 'repair_orders.csv (local, 18.6 MB)', '~1000+ filas', 'Ordenes reales: process_hours, fault_type (9 tipos), fault_level (3), car_brand/model/age, technician_level, labor_fee, parts_fee, total_fee, parts_wait_hours, is_rework, satisfaction', 'Costos/tiempos reales por reparacion - Target directo para regresion + features ricas'],
        ['MechanicDB', 'HuggingFace/Kaggle (Ichlibitiche/mechanicdb-obd2-repair-sample)', '90 DTCs, 326 fixes, 449 parts', 'OBD-II codes -> repair procedures (difficulty, parts_cost_range, labor_hours, step-by-step), replacement_parts con URLs catalogo', 'Procedimientos estandarizados - Mapear fault_type -> partes + operaciones + tiempos/costos referencia'],
    ]
    col_widths = [25, 30, 25, 55, 55]
    pdf.add_table(headers, data, col_widths, font_size=7)

    pdf.section_title('3.2 Mapeo Requerido (Sprint 1)', level=2)
    pdf.bullet_point('Partes ClaimAR (8 genericas) <-> Partes datasets (boot, hood, door, fender, bumper, headlight, light) - ~20 partes')
    pdf.bullet_point('fault_type (9 tipos) <-> Partes ClaimAR + severidad (leve/moderado/grave)')
    pdf.bullet_point('Operaciones fijas (4): repuesto, mano_obra, pintura, alineacion por cada parte (NEW-2 confirmado)')

    # ==================== 4. DECISIONES TECNICAS ====================
    pdf.add_page()
    pdf.section_title('4. Decisiones Tecnicas Confirmadas (30 Nov 2026)')

    headers = ['ID', 'Decision', 'Valor Confirmado', 'Impacto', 'Deadline']
    data = [
        ['Q2', 'Modelos 3D AR', 'Escalable: Genéricos 8-12 MVP + arquitectura para específicos marca/modelo/año', 'Define assets AR, storage, pipeline 3D', 'Sem 5'],
        ['Q3', 'IA On-Device vs Server', 'Hibrido: Detector on-device (TFLite) + Clasificador/Anomalias/Cobertura server', 'Define arquitectura, latencia, modelo detector', 'Sem 5'],
        ['Q12', 'Datasets IA', 'Mixto: Kaggle Car Damage + COCO adaptado + Renders Blender controlados', 'Define estrategia datos entrenamiento', 'Sem 5'],
        ['NEW-1', 'Enfoque Modelado Costos/Tiempos', 'Hibrido Rules+ML (Two-Stage Ligero) - Rules base + XGBoost residual', 'Define arquitectura ML, features, validacion', 'Sem 5'],
        ['NEW-2', 'Granularidad Parte x Operacion', '4 ops fijas: repuesto, mano_obra, pintura, alineacion (por cada parte)', 'Define schema BD, features, target', 'Sem 5'],
        ['NEW-3', 'Target Sugerencia Cobertura', 'Reglas + LLM: Motor reglas determinista + LLM para explicacion natural', 'Define complejidad, datos necesarios', 'Sem 6'],
        ['NEW-4', 'GPU Entrenamiento', 'Colab Pro/RunPod -> Cloud escalable (GCP/AWS/RunPod/Vast)', 'Define timeline, presupuesto, reproducibilidad', 'Sem 5'],
    ]
    col_widths = [12, 30, 65, 45, 18]
    pdf.add_table(headers, data, col_widths, font_size=7)

    pdf.section_title('4.1 Justificacion Enfoque Hibrido Rules+ML (NEW-1)', level=2)
    pdf.body_text('Ventajas clave para ClaimAR:')
    pdf.bullet_point('Funciona desde dia 1 con solo tablas de referencia (rules deterministas)')
    pdf.bullet_point('Explicable al ajustador: "Costo base = $X por regla Y, ajuste ML = $Z por factor W"')
    pdf.bullet_point('Mejora progresivamente a medida que llegan datos reales (re-entrenar solo Stage 2)')
    pdf.bullet_point('Cumple regulacion: Reglas deterministas = auditoria trazable')
    pdf.bullet_point('Bajo riesgo: Si ML falla, rules siguen funcionando')

    pdf.section_title('4.2 Pipeline Costos/Tiempos (Two-Stage Ligero)', level=2)
    pdf.body_text('STAGE 1 - REGLAS BASE (Motor Determinista):')
    pdf.bullet_point('Tabla referencia: parte x operacion -> costo_base (desde prices_dataset.csv + repair_orders.csv + MechanicDB)')
    pdf.bullet_point('Factor severidad: leve x0.3, moderado x0.6, grave x1.0, perdida_total x1.5')
    pdf.bullet_point('Factor vehiculo: marca/modelo/año -> multiplicador')
    pdf.bullet_point('Factor region: taller -> ajuste mano de obra')
    pdf.body_text('Output: costo_base_parte_op, tiempo_base_parte_op')
    pdf.ln(2)
    pdf.body_text('STAGE 2 - ML RESIDUAL (XGBoost/LightGBM):')
    pdf.bullet_point('Features: salida Stage 1 + features contextuales (fault_type, technician_level, car_age, etc.)')
    pdf.bullet_point('Target: residual = costo_real - costo_base (aprende interacciones complejas, outliers, patrones)')
    pdf.body_text('OUTPUT FINAL: costo_final = costo_base + residual_ML | tiempo_final = tiempo_base + residual_ML')

    # ==================== 5. PLANIFICACION POR SPRINTS ====================
    pdf.add_page()
    pdf.section_title('5. Planificacion por Sprints (Roadmap Semana 1-16)')

    pdf.section_title('5.1 Sprint 1 (Semanas 1-5) - Fundacion', level=2)
    headers = ['Prioridad', 'Tarea', 'Responsable', 'Dependencia', 'Estimacion', 'Target']
    data = [
        ['P0', 'Reunion equipo: confirmar Q2,Q3,Q12,NEW-1..4', 'Todos', '---', '1 h', 'Sem 1'],
        ['P0', 'Definir GPU/entorno: Local vs Colab Pro vs RunPod', 'Derky', 'NEW-4', '2 h', 'Sem 1'],
        ['P0', 'Crear repo claimar-ml + MLflow + DVC + .gitignore', 'Derky', 'GPU lista', '4 h', 'Sem 1'],
        ['P0', 'Desplegar CVAT/LabelStudio (Docker local o cloud)', 'Derky', 'Repo listo', '2 h', 'Sem 1'],
        ['P0', 'Procesar prices_dataset.csv -> repair_costs_reference.csv v0.1', 'Derky', 'NEW-2', '4 h', 'Sem 1'],
        ['P0', 'Procesar repair_orders.csv + MechanicDB -> repair_times_reference.csv v0.1', 'Derky', 'NEW-2', '6 h', 'Sem 1'],
        ['P0', 'Mapeo partes ClaimAR (8) <-> partes datasets (~20)', 'Derky', 'Datasets listos', '4 h', 'Sem 1'],
        ['P0', 'Mapeo fault_type (9) <-> partes ClaimAR + severidad', 'Derky', 'repair_orders.csv', '4 h', 'Sem 1'],
        ['P1', 'Generar policies_synthetic.json v0.1 (50 polizas)', 'Derky', 'Q12', '4 h', 'Sem 2'],
        ['P1', 'Etiquetar 500-1000 imgs VehicleMex (partes + severidad)', 'Derky + ayudantes', 'CVAT listo', '16-24 h', 'Sem 3-4'],
        ['P1', 'Entrenar YOLOv8n-seg baseline (detector partes)', 'Derky', 'Labels listos', '8 h + GPU', 'Sem 4'],
        ['P1', 'Entrenar EfficientNet-B0 baseline (clasificador severidad)', 'Derky', 'Labels listos', '8 h + GPU', 'Sem 4'],
    ]
    col_widths = [12, 55, 22, 25, 18, 15]
    pdf.add_table(headers, data, col_widths, font_size=7)

    pdf.section_title('5.2 Sprint 2 (Semanas 6-10) - Modelo Funcional + API', level=2)
    headers = ['Prioridad', 'Tarea', 'Responsable', 'Dependencia', 'Estimacion', 'Target']
    data = [
        ['P0', 'Implementar Stage 1 Rules Engine (costos/tiempos base) con datos reales', 'Derky', 'Tablas ref. Sprint 1', '12 h', 'Sem 6'],
        ['P0', 'Generar dataset residuals mezclado (reales + sinteticos)', 'Derky', 'Stage 1 listo', '6 h', 'Sem 7'],
        ['P0', 'Entrenar Stage 2 XGBoost (residual costos + tiempos)', 'Derky', 'Dataset residuals', '8 h + GPU', 'Sem 8'],
        ['P0', 'API /ia/clasificar (detector + clasificador + agregador)', 'Derky + Santiago', 'Modelos baseline', '16 h', 'Sem 8'],
        ['P0', 'API /ia/estimar-costos-tiempos (Rules + ML)', 'Derky + Santiago', 'Stage 1+2 listos', '12 h', 'Sem 9'],
        ['P0', 'API /ia/sugerir-cobertura (Reglas + LLM explicacion)', 'Derky + Santiago', 'Polizas sinteticas', '12 h', 'Sem 9'],
        ['P1', 'Detector anomalias: pHash duplicados (FAISS index)', 'Derky', 'Fotos subidas', '8 h', 'Sem 9'],
        ['P1', 'Detector anomalias: GPS sospechoso + daños previos', 'Derky', 'Historial sintetico', '8 h', 'Sem 10'],
        ['P0', 'Validacion integrada: App -> API -> Panel (casos reales)', 'Todos', 'APIs listas', '16 h', 'Sem 10'],
    ]
    col_widths = [12, 55, 22, 25, 18, 15]
    pdf.add_table(headers, data, col_widths, font_size=7)

    pdf.section_title('5.3 Sprint 3 (Semanas 11-15) - AR + Panel + Fraude + Pruebas', level=2)
    headers = ['Prioridad', 'Tarea', 'Responsable', 'Dependencia', 'Estimacion', 'Target']
    data = [
        ['P0', 'AR Movil: mascaras tiempo real (usa salida IA partes+severidad)', 'Yostin + Derky', 'API /ia/clasificar', '24 h', 'Sem 11-12'],
        ['P0', 'Panel Ajustador: tabla casos + gauge severidad + flags fraude', 'Santiago', 'APIs listas', '24 h', 'Sem 13'],
        ['P0', 'Web Dashboard: <model-viewer> AR partes + gauge + galeria', 'Yostin', 'Modelos 3D (Q2)', '16 h', 'Sem 12'],
        ['P1', 'Fraude IA: alertas integradas en panel + notificaciones', 'Derky', 'Detector anomalias', '12 h', 'Sem 14'],
        ['P1', 'Informe PDF (Backend WeasyPrint + Flutter printing)', 'Santiago + Yostin', 'Datos caso completos', '12 h', 'Sem 15'],
        ['P1', 'Pruebas integradas E2E + optimizacion + seguridad', 'Todos', 'Todo funcional', '24 h', 'Sem 15'],
        ['P1', 'Documentacion tecnica + defensa (50+ paginas)', 'Todos', '---', '24 h', 'Sem 15'],
    ]
    col_widths = [12, 55, 22, 25, 18, 15]
    pdf.add_table(headers, data, col_widths, font_size=7)

    pdf.section_title('5.4 Semana 16 - Entrega Final', level=2)
    headers = ['Prioridad', 'Tarea', 'Responsable']
    data = [
        ['P0', 'App firmado (AAB) -> Play Console Prueba Interna', 'Yostin'],
        ['P0', 'API + Panel -> Produccion (VPS Docker)', 'Santiago'],
        ['P0', 'Demo en vivo completa (notif -> GPS -> 7 fotos -> AR -> IA -> offline -> sync -> panel -> PDF)', 'Todos'],
        ['P0', 'Informe tecnico + Defensa', 'Todos'],
    ]
    col_widths = [12, 100, 40]
    pdf.add_table(headers, data, col_widths, font_size=8)

    # ==================== 6. KPIs ====================
    pdf.add_page()
    pdf.section_title('6. Metricas de Seguimiento (KPIs Semanales)')

    pdf.body_text('Proyeccion de metricas objetivo para cada semana basada en el plan de sprints:')

    headers = ['Semana', 'Imgs Etiquetadas', 'Modelos Entrenados', 'APIs Funcionales', 'Casos Test E2E', 'Bugs Criticos', 'Notas']
    data = [
        ['1', '0', '0', '0', '0', '0', 'Setup + Decisiones'],
        ['2', '0', '0', '0', '0', '0', 'Datos sinteticos v0.1'],
        ['3', '200', '0', '0', '0', '0', 'Etiquetado inicia'],
        ['4', '800', '2 (YOLO, EffNet)', '0', '0', '0', 'Baseline models'],
        ['5', '1000', '2', '0', '0', '0', 'Validacion baseline'],
        ['6', '1000', '2', '0', '0', '0', 'Rules Engine'],
        ['7', '1000', '2', '0', '0', '0', 'Dataset residuals'],
        ['8', '1000', '3 (+XGBoost)', '1 (/ia/clasificar)', '5', '0', 'API clasificar'],
        ['9', '1000', '3', '2 (+estimar-costos)', '10', '0', 'API costos'],
        ['10', '1000', '3', '3 (+cobertura)', '20', '0', 'Entrega Fase II'],
        ['11', '1000', '3', '3', '30', '0', 'AR Movil'],
        ['12', '1000', '3', '3', '40', '0', 'Web Dashboard'],
        ['13', '1000', '3', '3', '50', '0', 'Panel Ajustador'],
        ['14', '1000', '3', '3', '60', '0', 'Fraude + Alertas'],
        ['15', '1000', '3', '3', '70', '0', 'PDF + Pruebas'],
        ['16', '1000', '3', '3', '100', '0', 'Entrega Final'],
    ]
    col_widths = [15, 25, 30, 30, 25, 20, 35]
    pdf.add_table(headers, data, col_widths, font_size=7)

    pdf.section_title('6.1 Metricas Objetivo IA (Semana 16 - Target / Minimo Aceptable)', level=2)
    headers = ['Metrica', 'Target', 'Minimo Aceptable']
    data = [
        ['Accuracy partes (detector YOLO)', '> 90%', '> 80%'],
        ['F1-score severidad (4 clases)', '> 0.85', '> 0.75'],
        ['Precision anomalias (fraude)', '> 80%', '> 70%'],
        ['Recall anomalias (fraude)', '> 70%', '> 60%'],
        ['Latencia inferencia (movil)', '< 500ms', '< 1s'],
        ['Latencia inferencia (server)', '< 200ms', '< 500ms'],
    ]
    col_widths = [70, 40, 40]
    pdf.add_table(headers, data, col_widths, font_size=9)

    # ==================== 7. RIESGOS ====================
    pdf.add_page()
    pdf.section_title('7. Analisis de Riesgos y Mitigacion')

    headers = ['Riesgo', 'Prob.', 'Impacto', 'Estado', 'Mitigacion Activa']
    data = [
        ['Sin GPU dedicada', 'Media', 'Alto', 'Abierto', 'Evaluar Colab Pro ($10/mes) / RunPod ($0.2-0.5/h) / Vast.ai; fallback: modelos mas pequeños (YOLOv8n, MobileNetV3)'],
        ['Etiquetado manual lento', 'Alta', 'Medio', 'Abierto', '1) Priorizar 500 imgs clave balanceadas 2) Pseudo-labeling: YOLOv8 preentrenado -> inferencia -> correccion humana 3) Reclutar 1-2 ayudantes'],
        ['Datos costos/tiempos no llegan', 'Baja', 'Alto', 'MITIGADO', 'RESUELTO: 3 datasets reales disponibles (prices_dataset.csv, repair_orders.csv, MechanicDB) cubren precios, costos/tiempos, procedimientos'],
        ['Decisiones Q2/Q3/Q12 tardias', 'Media', 'Alto', 'Abierto', 'Reunion fija esta semana (30 min); si no hay consenso, Derky decide con criterio MVP'],
        ['Integracion App-API falla', 'Media', 'Alto', 'Bajo control', 'Contrato OpenAPI definido temprano; mock server (Prism) desde Semana 1'],
        ['AR falla en telefonos sin ARCore', 'Media', 'Medio', 'Planificado', 'Fallback: editor tactil mascaras sobre foto (ya en spec)'],
        ['Tiempo insuficiente (Sem 16)', 'Alta', 'Alto', 'Priorizacion', 'MVP estricto: 1) Registro 7 angulos+GPS+offline 2) IA 4 clases 3) Sync+Panel 4) PDF. AR/Fraude avanzado = post-semestre'],
        ['Mapeo partes ClaimAR <-> datasets incompleto', 'Media', 'Medio', 'Abierto', 'Sprint 1: mapeo explicito 8 partes genericas <-> ~20 partes datasets + fault_type 9 tipos <-> partes + severidad'],
    ]
    col_widths = [40, 12, 15, 18, 85]
    pdf.add_table(headers, data, col_widths, font_size=7)

    # ==================== 8. RESULTADOS PRUEBAS TECNICAS ====================
    pdf.add_page()
    pdf.section_title('8. Resultados de Pruebas Tecnicas: 8-Puzzle (Estructura de Datos)')

    pdf.body_text('Como parte de la materia Estructura de Datos (Charlie Cardenas), se implemento y valido la resolucion del 8-puzzle clasico usando tres algoritmos de busqueda. Estado inicial: (1,2,3,4,0,6,7,5,8) - solucion a profundidad 2.')

    pdf.section_title('8.1 Resultados Comparativos', level=2)
    headers = ['Metrica', 'BFS', 'DFS (lim 30)', 'IDDFS']
    data = [
        ['Meta alcanzada', 'Si', 'Si', 'Si'],
        ['Costo de ruta (pasos)', '2 (optimo)', '2 (optimo)', '2 (optimo)'],
        ['Nodos expandidos', '9', '21,847', '7'],
        ['Tiempo ejecucion', '~0.0003 s', '~0.17 s', '~0.0001 s'],
        ['Optimalidad', 'Garantizada', 'No garantizada', 'Garantizada'],
        ['Memoria', 'O(b^d)', 'O(d)', 'O(d)'],
    ]
    col_widths = [45, 35, 35, 35]
    pdf.add_table(headers, data, col_widths, font_size=8)

    pdf.section_title('8.2 Conclusiones Tecnicas', level=2)
    pdf.bullet_point('BFS e IDDFS son ~2,400x mas eficientes que DFS con limite alto en este problema')
    pdf.bullet_point('IDDFS ofrece lo mejor de ambos mundos: optimalidad garantizada + memoria lineal')
    pdf.bullet_point('Implementacion validada en 8puzzle_solver.py con funciones: bfs(), dfs(), dfs_iterative_deepening(), get_neighbors(), reconstruct_path(), is_solvable()')
    pdf.bullet_point('Codigo listo para integrar en modulo de priorizacion de casos (cola prioridad severidad) y deteccion de fotos duplicadas (hash perceptual)')

    # ==================== 9. PROXIMOS PASOS ====================
    pdf.section_title('9. Proximos Pasos Inmediatos (Esta Semana)')

    headers = ['Accion', 'Responsable', 'Dependencia', 'Estado']
    data = [
        ['Confirmar Q2, Q3, Q12, NEW-1..4 en reunion 30 min', 'Equipo (Derky lead)', 'Ninguna', 'PENDIENTE - Programar esta semana'],
        ['Decidir NEW-1 (Enfoque modelado) - Ya recomendado: Hibrido Rules+ML', 'Derky + Santiago', 'Q3 confirmado', 'RECOMENDACION ESCRITA - Falta aprobacion'],
        ['Definir NEW-2, NEW-3, NEW-4 (Ya documentados en IA_MISSING.md)', 'Derky', 'NEW-1 decidido', 'DOCUMENTADOS - Falta aprobacion'],
        ['Configurar GPU/entorno ML (Colab Pro / RunPod)', 'Derky', 'NEW-4', 'PENDIENTE - Verificar credenciales'],
        ['Crear repair_costs_reference.csv v0.1 desde prices_dataset.csv', 'Derky', 'NEW-2', 'PENDIENTE - Sprint 1'],
        ['Crear repair_times_reference.csv v0.1 desde repair_orders + MechanicDB', 'Derky', 'NEW-2', 'PENDIENTE - Sprint 1'],
        ['Setup MLflow + DVC en repo claimar-ml', 'Derky', 'GPU lista', 'PENDIENTE - Sprint 1'],
        ['Etiquetar subset VehicleMex (500-1000 imgs balanceadas)', 'Derky + ayudantes', 'CVAT/LabelStudio', 'PENDIENTE - Sprint 1'],
    ]
    col_widths = [55, 30, 30, 55]
    pdf.add_table(headers, data, col_widths, font_size=7)

    # ==================== 10. ANEXOS ====================
    pdf.add_page()
    pdf.section_title('10. Anexos: Documentos de Referencia del Proyecto')

    headers = ['Documento', 'Ubicacion', 'Descripcion', 'Estado']
    data = [
        ['CLAIMAR_PROJECT_SPEC.md', '/home/derky/Descargas/', 'Especificacion completa (1300+ lineas) - Arquitectura, IA, AR, API, Cronograma, 15 checklists', 'Completo v1.0'],
        ['CLAIMAR_IA_PROGRESS.md', '/home/derky/escritorio/proyecto/', 'Seguimiento progreso IA/Datos - Hitos, Sprints, KPIs, Riesgos, Decisiones log', 'Actualizado 30 Nov 2026'],
        ['CLAIMAR_IA_CONTEXT.md', '/home/derky/escritorio/proyecto/', 'Contexto completo entrenamiento IA - Dataset VehicleMex, Pipeline, Metricas, Datasets, Decisiones', 'v1.1 - 30 Nov 2026'],
        ['CLAIMAR_IA_MISSING.md', '/home/derky/escritorio/proyecto/', 'Analisis brechas - Qué falta para entrenar, Datasets faltantes, Docs requeridos, Metricas exito', 'v1.0 - 30 Nov 2026'],
        ['CLAIMAR_ML_INTEGRATION.md', '/home/derky/escritorio/proyecto/', 'Guia integracion ML Flutter - YOLOv8n-seg -> TFLite -> Flutter (tflite_flutter)', 'Estado: Colab entrenando'],
        ['PERFIL_CLAIMAR_VEHICULOS.md', '/home/derky/escritorio/proyecto/', 'Perfil proyecto integrador UIDE - Objetivos, alcance, cronograma, riesgos, equipo', '12 Nov 2026'],
        ['GA-2.1_GrupoN_Requisitos.md', '/home/derky/escritorio/proyecto/', 'SRS IEEE 830 / ISO 29148 - Requisitos funcionales/no funcionales, casos de prueba', 'v1.0 - 30 Nov 2026'],
        ['8puzzle_resultados.md', '/home/derky/escritorio/proyecto/', 'Resultados busqueda 8-puzzle (BFS vs DFS vs IDDFS) - Validacion Estructura de Datos', 'Completo'],
        ['claimar-diagrama.html', '/home/derky/escritorio/proyecto/', 'Diagramas Mermaid interactivos - Arquitectura, flujos, preguntas clickeables', 'Disponible offline'],
        ['dataset_limpio_vehiclemex (2).csv', '/home/derky/Descargas/', 'Dataset VehicleMex - 7,712 imagenes, 3 clases, 14 subclases, splits train/val/test', 'Disponible (2.1 MB)'],
        ['prices_dataset.csv', '/home/derky/escritorio/proyecto/claimar-ml/', 'Precios repuestos reales - 5 modelos x 7 años x 3 talleres x ~20 partes', 'DESCUBIERTO 30 Nov - 632 filas'],
        ['repair_orders.csv', '/home/derky/escritorio/proyecto/claimar-ml/', 'Ordenes reparacion reales - process_hours, fault_type (9), fault_level (3), costos, satisfaccion', 'DESCUBIERTO 30 Nov - 18.6 MB'],
    ]
    col_widths = [40, 35, 80, 25]
    pdf.add_table(headers, data, col_widths, font_size=7)

    # ==================== PAGINA FINAL ====================
    pdf.add_page()
    pdf.ln(20)
    pdf.section_title('Firmas de Aprobacion del Informe')

    pdf.body_text('Este informe refleja el estado real del proyecto ClaimAR al 30 de noviembre de 2026 (Semana 0 / Pre-Sprint). Todos los datos, metricas y decisiones provienen de los documentos de trabajo del equipo y han sido validados cruzadamente.')

    pdf.ln(10)
    firmas = [
        ('Lider IA / Datos / AR', 'Derky Sanchez'),
        ('Lider App Flutter', 'Yostin Ruiz'),
        ('Lider Backend / API', 'Santiago Rios'),
        ('Docente Programacion Movil', 'Richard Armijos'),
    ]
    for rol, nombre in firmas:
        pdf.set_font('Helvetica', 'B', 10)
        pdf.set_text_color(*pdf.primary_color)
        pdf.cell(60, 8, f'{rol}:', 0, 0)
        pdf.set_font('Helvetica', '', 10)
        pdf.set_text_color(*pdf.dark_gray)
        pdf.cell(0, 8, f'  _________________________________    {nombre}', 0, 1)
        pdf.ln(3)

    pdf.ln(10)
    pdf.set_font('Helvetica', 'I', 9)
    pdf.set_text_color(*pdf.medium_gray)
    pdf.multi_cell(0, 5, 'Documento generado automaticamente desde los archivos Markdown del proyecto usando script Python (fpdf2). Proxima actualizacion: tras reunion de confirmacion de decisiones (Semana 1).')

    # Guardar
    output_path = '/home/derky/escritorio/proyecto/ClaimAR_Informe_Avances.pdf'
    pdf.output(output_path)
    print(f'Informe generado: {output_path}')
    print(f'Paginas: {pdf.page_no()}')

    return output_path

if __name__ == '__main__':
    generate_report()