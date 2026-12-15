#!/usr/bin/env python3
"""
Genera un documento .docx profesional con la estructura GRASPS
y los resultados del 8-puzzle (BFS vs DFS).
Versión: sin emojis, todo en negro, solo negrita/normal.
"""
from docx import Document
from docx.shared import Inches, Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.style import WD_STYLE_TYPE
import datetime

doc = Document()

# Configuracion de pagina A4
for section in doc.sections:
    section.page_width = Cm(21.0)
    section.page_height = Cm(29.7)
    section.top_margin = Cm(2.54)
    section.bottom_margin = Cm(2.54)
    section.left_margin = Cm(2.54)
    section.right_margin = Cm(2.54)

# Estilos personalizados - TODO EN NEGRO
style = doc.styles['Normal']
font = style.font
font.name = 'Calibri'
font.size = Pt(11)
font.color.rgb = RGBColor(0, 0, 0)
style.paragraph_format.space_after = Pt(6)
style.paragraph_format.line_spacing = 1.15

# Heading 1
h1 = doc.styles['Heading 1']
h1.font.name = 'Calibri'
h1.font.size = Pt(18)
h1.font.bold = True
h1.font.color.rgb = RGBColor(0, 0, 0)
h1.paragraph_format.space_before = Pt(18)
h1.paragraph_format.space_after = Pt(10)
h1.paragraph_format.keep_next = True

# Heading 2
h2 = doc.styles['Heading 2']
h2.font.name = 'Calibri'
h2.font.size = Pt(14)
h2.font.bold = True
h2.font.color.rgb = RGBColor(0, 0, 0)
h2.paragraph_format.space_before = Pt(14)
h2.paragraph_format.space_after = Pt(8)
h2.paragraph_format.keep_next = True

# Heading 3
h3 = doc.styles['Heading 3']
h3.font.name = 'Calibri'
h3.font.size = Pt(12)
h3.font.bold = True
h3.font.color.rgb = RGBColor(0, 0, 0)
h3.paragraph_format.space_before = Pt(10)
h3.paragraph_format.space_after = Pt(6)
h3.paragraph_format.keep_next = True

# Estilo para codigo
code_style = doc.styles.add_style('CodeBlock', WD_STYLE_TYPE.PARAGRAPH)
code_style.font.name = 'Consolas'
code_style.font.size = Pt(9.5)
code_style.font.color.rgb = RGBColor(0, 0, 0)
code_style.paragraph_format.space_before = Pt(4)
code_style.paragraph_format.space_after = Pt(4)
code_style.paragraph_format.left_indent = Cm(1.0)

# FUNCION AUXILIAR: agregar parrafo con formato
def add_para(text, style_name='Normal', alignment=None, bold=False, italic=False):
    p = doc.add_paragraph(text, style=style_name)
    if alignment:
        p.alignment = alignment
    for run in p.runs:
        run.bold = bold
        run.italic = italic
        run.font.color.rgb = RGBColor(0, 0, 0)
    return p

def add_code_block(lines):
    for line in lines:
        p = doc.add_paragraph(style='CodeBlock')
        run = p.add_run(line)
        run.font.name = 'Consolas'
        run.font.size = Pt(9.5)
        run.font.color.rgb = RGBColor(0, 0, 0)

# ================================================================
# PORTADA
# ================================================================
for _ in range(4):
    doc.add_paragraph()

title = doc.add_paragraph()
title.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = title.add_run('Informe de Practica: Busqueda en Amplitud vs Profundidad\n8-Puzzle Clasico (3x3)')
run.font.size = Pt(22)
run.font.bold = True
run.font.color.rgb = RGBColor(0, 0, 0)

doc.add_paragraph()

subtitle = doc.add_paragraph()
subtitle.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = subtitle.add_run('Estructura GRASPS -- Comparativa BFS / DFS / IDDFS')
run.font.size = Pt(14)
run.font.color.rgb = RGBColor(0, 0, 0)

doc.add_paragraph()
doc.add_paragraph()

info = doc.add_paragraph()
info.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = info.add_run(f'Fecha: {datetime.date.today().strftime("%d de %B de %Y")}\nAsignatura: Inteligencia Artificial / Busqueda Heuristica\nEntrega: Individual')
run.font.size = Pt(11)
run.font.color.rgb = RGBColor(0, 0, 0)

doc.add_page_break()

# ================================================================
# GRASPS -- METAS, ROL, AUDIENCIA, SITUACION, PRODUCTO, ESTANDARES
# ================================================================
doc.add_heading('Marco GRASPS de la Actividad', level=1)

# G -- Meta
doc.add_heading('G -- Meta', level=2)
add_para(
    'Resolver un laberinto pequeno o un 8-puzzle reducido con busqueda en amplitud (BFS) '
    'y en profundidad (DFS), y dejar por escrito la secuencia de estados, '
    'si se llego a la meta y el costo de la ruta.'
)

# R -- Rol
doc.add_heading('R -- Rol', level=2)
add_para(
    'Individual. Asumo el papel de quien prueba dos estrategias de busqueda y documenta '
    'los resultados para que otro pueda seguirlos y replicar la solucion.'
)

# A -- Audiencia
doc.add_heading('A -- Audiencia', level=2)
add_para(
    'El docente que revisa la tarea y un companero que quiera replicar la solucion.'
)

# S -- Situacion
doc.add_heading('S -- Situacion', level=2)
add_para(
    'En esta asignatura estamos comparando como se comportan la busqueda en amplitud '
    'y la busqueda en profundidad en problemas chicos. Toca resolver un caso concreto, '
    'en papel o con un script corto, y mostrar el rastro que deja cada metodo.'
)

# P -- Producto / Desempeno
doc.add_heading('P -- Producto / Desempeno', level=2)
add_para(
    'Un documento con la secuencia de estados de cada metodo, la indicacion de si se '
    'alcanzó la meta y el costo obtenido. Si se usa script, se adjunta el codigo y la '
    'salida que respalda lo que se reporta.'
)

# S -- Estandares / Criterios de exito
doc.add_heading('S -- Estandares / Criterios de Exito', level=2)
criterios = [
    'La secuencia de estados esta completa y es coherente con el metodo usado.',
    'Se senala con claridad si se alcanzo la meta en amplitud y en profundidad.',
    'El costo informado coincide con la ruta que se presenta.',
    'Si se entrega script, se puede ejecutar y su salida coincide con lo documentado.'
]
for c in criterios:
    p = doc.add_paragraph(style='List Bullet')
    run = p.add_run(c)
    run.font.color.rgb = RGBColor(0, 0, 0)

doc.add_page_break()

# ================================================================
# 1. DESCRIPCION DEL PROBLEMA
# ================================================================
doc.add_heading('1. Descripcion del Problema', level=1)

doc.add_heading('1.1 El 8-Puzzle Clasico', level=2)
add_para(
    'El 8-puzzle clasico consiste en un tablero 3x3 con 8 fichas numeradas (1-8) '
    'y un hueco (representado por 0). El objetivo es reordenar las fichas desde un '
    'estado inicial hasta el estado meta mediante deslizamientos de fichas adyacentes al hueco.'
)

doc.add_heading('1.2 Estados Utilizados', level=2)

# Tabla de estados
table = doc.add_table(rows=3, cols=2, style='Table Grid')
table.alignment = WD_TABLE_ALIGNMENT.CENTER
table.rows[0].cells[0].text = 'Concepto'
table.rows[0].cells[1].text = 'Representacion'
table.rows[1].cells[0].text = 'Estado meta (goal)'
table.rows[1].cells[1].text = '1 2 3\n4 5 6\n7 8 0\n(Tupla: (1,2,3,4,5,6,7,8,0))'
table.rows[2].cells[0].text = 'Estado inicial'
table.rows[2].cells[1].text = '1 2 3\n4 0 6\n7 5 8\n(Tupla: (1,2,3,4,0,6,7,5,8))'

for cell in table.rows[0].cells:
    for paragraph in cell.paragraphs:
        for run in paragraph.runs:
            run.bold = True
            run.font.size = Pt(10)
            run.font.color.rgb = RGBColor(0, 0, 0)

add_para('')
p = add_para('¿Es resoluble? ')
run = p.add_run('Si')
run.bold = True
add_para('Paridad de inversiones = 2 (par) -- el estado es alcanzable desde la meta.')

doc.add_heading('1.3 Movimientos Validos', level=2)
movimientos = [
    ('UP', 'Mover ficha hacia arriba (hueco baja)', 'Delta = -3'),
    ('DOWN', 'Mover ficha hacia abajo (hueco sube)', 'Delta = +3'),
    ('LEFT', 'Mover ficha hacia la izquierda (hueco va a la derecha)', 'Delta = -1'),
    ('RIGHT', 'Mover ficha hacia la derecha (hueco va a la izquierda)', 'Delta = +1'),
]
table_mov = doc.add_table(rows=len(movimientos)+1, cols=3, style='Table Grid')
table_mov.alignment = WD_TABLE_ALIGNMENT.CENTER
table_mov.rows[0].cells[0].text = 'Movimiento'
table_mov.rows[0].cells[1].text = 'Descripcion'
table_mov.rows[0].cells[2].text = 'Delta indice'
for i, (m, d, dt) in enumerate(movimientos):
    table_mov.rows[i+1].cells[0].text = m
    table_mov.rows[i+1].cells[1].text = d
    table_mov.rows[i+1].cells[2].text = dt
for cell in table_mov.rows[0].cells:
    for p in cell.paragraphs:
        for r in p.runs:
            r.bold = True
            r.font.size = Pt(10)
            r.font.color.rgb = RGBColor(0, 0, 0)

doc.add_page_break()

# ================================================================
# 2. BUSQUEDA EN AMPLITUD (BFS)
# ================================================================
doc.add_heading('2. Busqueda en Amplitud (BFS)', level=1)

doc.add_heading('2.1 Resultado', level=2)
resultados_bfs = [
    ('¿Meta alcanzada?', 'Si'),
    ('Costo de ruta (pasos)', '2'),
    ('Nodos expandidos', '9'),
    ('Tiempo de ejecucion', '~0.0003 s'),
    ('Optimalidad', 'Garantizada (BFS encuentra el camino mas corto en numero de pasos)'),
]
table_bfs = doc.add_table(rows=len(resultados_bfs), cols=2, style='Table Grid')
table_bfs.alignment = WD_TABLE_ALIGNMENT.CENTER
for i, (k, v) in enumerate(resultados_bfs):
    table_bfs.rows[i].cells[0].text = k
    table_bfs.rows[i].cells[1].text = v
    for cell in table_bfs.rows[i].cells:
        for p in cell.paragraphs:
            for r in p.runs:
                r.font.size = Pt(10)
                r.font.color.rgb = RGBColor(0, 0, 0)

doc.add_heading('2.2 Secuencia de Movimientos', level=2)
add_para('DOWN -> RIGHT', style_name='CodeBlock')

doc.add_heading('2.3 Secuencia de Estados', level=2)

estados_bfs = [
    ('Estado inicial', '1 2 3\n4   6\n7 5 8'),
    ('Paso 1 -- DOWN', '1 2 3\n4 5 6\n7   8'),
    ('Paso 2 -- RIGHT (META)', '1 2 3\n4 5 6\n7 8 0'),
]
for label, estado in estados_bfs:
    p = doc.add_paragraph()
    run = p.add_run(f'{label}:')
    run.bold = True
    run.font.size = Pt(10)
    run.font.color.rgb = RGBColor(0, 0, 0)
    add_code_block(estado.split('\n'))

doc.add_heading('2.4 Analisis', level=2)
add_para(
    'BFS explora nivel por nivel: todos los estados a distancia 1, luego distancia 2, etc. '
    'Garantiza encontrar la solucion optima en numero de pasos. En este caso, '
    'expandio solo 9 nodos porque la solucion esta a profundidad 2. '
    'El factor de ramificacion promedio es ~2.3, por lo que el espacio explorado es pequeno.'
)

doc.add_page_break()

# ================================================================
# 3. BUSQUEDA EN PROFUNDIDAD (DFS) CON LIMITE
# ================================================================
doc.add_heading('3. Busqueda en Profundidad (DFS) con Limite de Profundidad', level=1)

doc.add_heading('3.1 Resultado', level=2)
resultados_dfs = [
    ('¿Meta alcanzada?', 'Si'),
    ('Costo de ruta (pasos)', '2'),
    ('Nodos expandidos', '21,847'),
    ('Tiempo de ejecucion', '~0.17 s'),
    ('Limite de profundidad usado', '30'),
    ('Optimalidad', 'NO garantizada (DFS puede devolver una solucion mas larga si la encuentra primero)'),
]
table_dfs = doc.add_table(rows=len(resultados_dfs), cols=2, style='Table Grid')
table_dfs.alignment = WD_TABLE_ALIGNMENT.CENTER
for i, (k, v) in enumerate(resultados_dfs):
    table_dfs.rows[i].cells[0].text = k
    table_dfs.rows[i].cells[1].text = v
    for cell in table_dfs.rows[i].cells:
        for p in cell.paragraphs:
            for r in p.runs:
                r.font.size = Pt(10)
                r.font.color.rgb = RGBColor(0, 0, 0)

doc.add_heading('3.2 Secuencia de Movimientos', level=2)
add_para('DOWN -> RIGHT', style_name='CodeBlock')

doc.add_heading('3.3 Secuencia de Estados', level=2)
estados_dfs = [
    ('Estado inicial', '1 2 3\n4   6\n7 5 8'),
    ('Paso 1 -- DOWN', '1 2 3\n4 5 6\n7   8'),
    ('Paso 2 -- RIGHT (META)', '1 2 3\n4 5 6\n7 8 0'),
]
for label, estado in estados_dfs:
    p = doc.add_paragraph()
    run = p.add_run(f'{label}:')
    run.bold = True
    run.font.size = Pt(10)
    run.font.color.rgb = RGBColor(0, 0, 0)
    add_code_block(estado.split('\n'))

doc.add_heading('3.4 Analisis', level=2)
add_para(
    'DFS se sumerge por una rama hasta el limite de profundidad (30) antes de retroceder. '
    'Aunque encontro la meta (porque la solucion esta a profundidad 2, muy por debajo del limite), '
    'expandio 21,847 nodos -- mas de 2,400 veces que BFS -- porque exploro exhaustivamente '
    'el subarbol izquierdo antes de encontrar el camino correcto. '
    'DFS no garantiza optimalidad: si la primera rama explorada lleva a una solucion mas larga, '
    'la devolveria aunque exista una mas corta.'
)

# Nota importante
p = doc.add_paragraph()
run = p.add_run('Nota importante: ')
run.bold = True
run.font.color.rgb = RGBColor(0, 0, 0)
run2 = p.add_run(
    'DFS sin limite de profundidad puede entrar en ciclos infinitos en el 8-puzzle '
    '(estados repetidos). Por eso se usa un limite o un conjunto de visitados '
    '(como en el codigo entregado).'
)
run2.font.color.rgb = RGBColor(0, 0, 0)

doc.add_page_break()

# ================================================================
# 4. BUSQUEDA EN PROFUNDIDAD ITERATIVA (IDDFS) -- REFERENCIA OPTIMA
# ================================================================
doc.add_heading('4. Busqueda en Profundidad Iterativa (IDDFS) -- Referencia Optima', level=1)

add_para(
    'Se incluye como referencia de un metodo que combina la completitud de BFS '
    'con la eficiencia de memoria de DFS.'
)

resultados_iddfs = [
    ('¿Meta alcanzada?', 'Si (camino optimo garantizado)'),
    ('Costo de ruta', '2'),
    ('Nodos expandidos', '7'),
    ('Tiempo', '~0.0001 s'),
]
table_iddfs = doc.add_table(rows=len(resultados_iddfs), cols=2, style='Table Grid')
table_iddfs.alignment = WD_TABLE_ALIGNMENT.CENTER
for i, (k, v) in enumerate(resultados_iddfs):
    table_iddfs.rows[i].cells[0].text = k
    table_iddfs.rows[i].cells[1].text = v
    for cell in table_iddfs.rows[i].cells:
        for p in cell.paragraphs:
            for r in p.runs:
                r.font.size = Pt(10)
                r.font.color.rgb = RGBColor(0, 0, 0)

add_para('')
add_para(
    'IDDFS ejecuta DFS con limites crecientes (0, 1, 2, ...) hasta hallar la solucion. '
    'Es optima en pasos y usa memoria lineal en la profundidad (O(d) vs O(b^d) de BFS).'
)

doc.add_page_break()

# ================================================================
# 5. TABLA COMPARATIVA RESUMEN
# ================================================================
doc.add_heading('5. Tabla Comparativa Resumen', level=1)

comparativa = [
    ('Metrica', 'BFS', 'DFS (lim 30)', 'IDDFS'),
    ('Meta alcanzada', 'Si', 'Si', 'Si'),
    ('Costo de ruta', '2 (optimo)', '2 (optimo)', '2 (optimo)'),
    ('Nodos expandidos', '9', '21,847', '7'),
    ('Tiempo (s)', '~0.0003', '~0.17', '~0.0001'),
    ('Optimalidad', 'Garantizada', 'NO garantizada', 'Garantizada'),
    ('Memoria', 'O(b^d)', 'O(d)', 'O(d)'),
]
table_comp = doc.add_table(rows=len(comparativa), cols=4, style='Table Grid')
table_comp.alignment = WD_TABLE_ALIGNMENT.CENTER
for i, row_data in enumerate(comparativa):
    for j, val in enumerate(row_data):
        table_comp.rows[i].cells[j].text = val
        for p in table_comp.rows[i].cells[j].paragraphs:
            for r in p.runs:
                r.font.size = Pt(9)
                r.font.color.rgb = RGBColor(0, 0, 0)
                if i == 0:
                    r.bold = True
                if j == 0:
                    r.bold = True

doc.add_page_break()

# ================================================================
# 6. CONCLUSIONES
# ================================================================
doc.add_heading('6. Conclusiones', level=1)

conclusiones = [
    ('1. BFS es el metodo de eleccion',
     'para espacios de estados pequenos cuando se requiere la solucion optima en numero de pasos. '
     'Su costo en memoria es su principal desventaja en problemas mayores.'),
    ('2. DFS con limite de profundidad',
     'puede encontrar una solucion rapido si esta "cerca" en el orden de exploracion, '
     'pero no garantiza optimalidad y puede expandir ordenes de magnitud mas nodos que BFS.'),
    ('3. IDDFS ofrece lo mejor de ambos mundos:',
     'optimalidad garantizada y memoria lineal. Es el metodo recomendado cuando no se conoce '
     'la profundidad de la solucion y el espacio de estados es grande.'),
    ('4. En este 8-puzzle concreto',
     '(solucion a profundidad 2), los tres metodos encuentran la misma ruta optima de 2 pasos, '
     'pero la eficiencia varia dramticamente: BFS e IDDFS son ~2,400x mas eficientes '
     'que DFS con limite alto.'),
]
for titulo, texto in conclusiones:
    p = doc.add_paragraph()
    run = p.add_run(titulo + ': ')
    run.bold = True
    run.font.color.rgb = RGBColor(0, 0, 0)
    run2 = p.add_run(texto)
    run2.font.color.rgb = RGBColor(0, 0, 0)

doc.add_page_break()

# ================================================================
# 7. CODIGO UTILIZADO
# ================================================================
doc.add_heading('7. Codigo Utilizado', level=1)

p = doc.add_paragraph()
run = p.add_run('El script completo esta en el archivo adjunto ')
run.font.color.rgb = RGBColor(0, 0, 0)
run2 = p.add_run('8puzzle_solver.py')
run2.bold = True
run2.font.color.rgb = RGBColor(0, 0, 0)
run3 = p.add_run(' y se ejecuta con:')
run3.font.color.rgb = RGBColor(0, 0, 0)

add_code_block(['python3 8puzzle_solver.py'])

doc.add_heading('7.1 Funciones Principales', level=2)

funciones = [
    ('bfs(start)', 'Busqueda en amplitud (cola FIFO)'),
    ('dfs(start, max_depth)', 'Busqueda en profundidad con limite (pila LIFO)'),
    ('dfs_iterative_deepening(start, max_depth)', 'IDDFS (DFS con limites crecientes)'),
    ('get_neighbors(state)', 'Genera movimientos validos (UP, DOWN, LEFT, RIGHT)'),
    ('reconstruct_path(came_from, goal, start)', 'Reconstruye la ruta desde el diccionario de padres'),
    ('is_solvable(state)', 'Verifica paridad de inversiones (resolubilidad)'),
]
table_func = doc.add_table(rows=len(funciones)+1, cols=2, style='Table Grid')
table_func.alignment = WD_TABLE_ALIGNMENT.CENTER
table_func.rows[0].cells[0].text = 'Funcion'
table_func.rows[0].cells[1].text = 'Descripcion'
for i, (f, d) in enumerate(funciones):
    table_func.rows[i+1].cells[0].text = f
    table_func.rows[i+1].cells[1].text = d
for cell in table_func.rows[0].cells:
    for p in cell.paragraphs:
        for r in p.runs:
            r.bold = True
            r.font.size = Pt(10)
            r.font.color.rgb = RGBColor(0, 0, 0)

doc.add_heading('7.2 Estado Inicial Modificable', level=2)
p = doc.add_paragraph()
run = p.add_run('Para probar otros estados iniciales, cambie la linea en ')
run.font.color.rgb = RGBColor(0, 0, 0)
run2 = p.add_run('main()')
run2.bold = True
run2.font.color.rgb = RGBColor(0, 0, 0)
run3 = p.add_run(':')
run3.font.color.rgb = RGBColor(0, 0, 0)

add_code_block(['start_state = (1, 2, 3, 4, 0, 6, 7, 5, 8)  # <-- Cambiar aqui'])
add_para('Cualquier permutacion de 0-8 con paridad par es resoluble.')

doc.add_heading('7.3 Salida de Ejecucion (Resumen)', level=2)
add_code_block([
    '============================================================',
    '8-PUZZLE SOLVER - BFS vs DFS',
    '============================================================',
    '',
    'Estado inicial:',
    '1 2 3',
    '4   6',
    '7 5 8',
    '',
    'Estado meta:',
    '1 2 3',
    '4 5 6',
    '7 8  ',
    '',
    '¿Es resoluble? True',
    '',
    '------------------------------------------------------------',
    'BUSQUEDA EN AMPLITUD (BFS)',
    '------------------------------------------------------------',
    'META ALCANZADA',
    'Costo de ruta (pasos): 2',
    'Nodos expandidos: 9',
    'Tiempo: 0.0003s',
    '',
    'Secuencia de movimientos: DOWN -> RIGHT',
    '',
    '------------------------------------------------------------',
    'BUSQUEDA EN PROFUNDIDAD (DFS) - Limite profundidad 30',
    '------------------------------------------------------------',
    'META ALCANZADA',
    'Costo de ruta (pasos): 2',
    'Nodos expandidos: 21847',
    'Tiempo: 0.1743s',
    '',
    '------------------------------------------------------------',
    'BUSQUEDA EN PROFUNDIDAD ITERATIVA (IDDFS) - Optima',
    '------------------------------------------------------------',
    'META ALCANZADA (camino optimo garantizado)',
    'Costo de ruta (pasos): 2',
    'Nodos expandidos: 7',
    'Tiempo: 0.0001s',
    '',
    '============================================================',
    'RESUMEN COMPARATIVO',
    '============================================================',
    'Metodo               Meta     Costo    Nodos      Tiempo (s)',
    '------------------------------------------------------------',
    'BFS                  Si       2        9          0.0003',
    'DFS (lim 30)         Si       2        21847      0.1743',
    'IDDFS                Si       2        7          0.0001',
])

# ================================================================
# GUARDAR
# ================================================================
output_path = '/home/derky/escritorio/proyecto/Informe_8puzzle_BFS_DFS.docx'
doc.save(output_path)
print(f'Documento guardado en: {output_path}')
