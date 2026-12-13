# Auditoría Técnica de Recursos, Textos y Escalabilidad (GTA S7)

## 🎯 ¿Para qué te sirve?

Uno de los primeros encargos en un equipo móvil es revisar un proyecto antes de que entre al equipo o antes de publicarlo. Casi nunca se revisa solo el código: se revisa dónde están los textos, cómo se declaran las imágenes, qué pesa la app y qué fuente usa. 

La pregunta que hace el cliente es simple: **«¿Cuánto cuesta cambiar esto?»**. Si cambiar el logotipo exige tocar cuatro archivos, o la app solo puede existir en español porque los textos están dentro de los widgets, eso es **deuda técnica**. Esta tarea les enseña a medirla en su propio proyecto, a decidir qué arreglar primero y a repartirse el trabajo, de modo que el proyecto integrador avance esta misma semana.

---

## 📋 Instrucciones

### 1. Distribución del trabajo
Repártanse la revisión. Cada integrante revisa sus pantallas y sus recursos, y el grupo junta todo en un solo informe. **Indiquen al inicio quién revisó qué pantallas.**

### 2. Lista de verificación (Checklist)
Apliquen la siguiente lista a todo el proyecto. Marquen cada ítem como **Cumple**, **No cumple** o **No aplica**:

1. `pubspec.yaml` declara cada carpeta de *assets* que se usa, incluidas las subcarpetas.
2. No hay rutas de *assets* escritas en las pantallas; están en una clase de constantes (busquen `'assets/` en `lib/`).
3. Las imágenes PNG de interfaz tienen variantes `2.0x` y `3.0x`, o son vectores.
4. Ninguna fotografía empaquetada es más grande de lo que necesita (por ejemplo, más de $1\,080\text{ px}$ de ancho).
5. Los recursos con transparencia (el logotipo) se ven bien tanto en modo claro como en modo oscuro.
6. No hay *assets* declarados que no se usen.
7. La fuente de la app está empaquetada, con un archivo declarado por cada peso (`weight`) que usa el tema.
8. La fuente se aplica desde el tema (`ThemeData`), no en cada `Text`.
9. Los textos visibles (incluidos `tooltip` y `semanticLabel`) están en un archivo `.arb`. Cuenten cuántos textos *hardcodeados* hay en los widgets, por pantalla.
10. Los textos con números usan plurales; las fechas y montos usan el formato del idioma.
11. `MaterialApp` tiene los delegados de localización y los idiomas soportados, con el español primero.
12. El ícono de la app no es el ícono por defecto de Flutter.

### 3. Tabla de hallazgos
Para cada ítem marcado como **«No cumple»**, escriban en una tabla:
* **Ítem**
* **Evidencia** (captura del teléfono, línea de código con su archivo o salida de un comando)
* **Causa**
* **Corrección concreta** (qué archivo se cambia y cómo)
* **Prioridad**
* **Responsable** que la hará

**Criterios de prioridad:**
* 🔴 **Alta:** Rompe algo visible o impide escalar (ej. logotipo invisible en modo oscuro, textos dentro de los widgets).
* 🟡 **Media:** Degrada la calidad o el tamaño (ej. fotos pesadas, faltan variantes de resolución).
* 🟢 **Baja:** Orden y mantenimiento (ej. rutas sin centralizar, un *asset* sin uso).

### 4. Análisis de tamaño de la aplicación
Midan el tamaño de la app ejecutando en consola (no en modo de depuración):
```bash
flutter build apk --analyze-size
```
Copien el resumen generado, señalen cuánto pesan los *assets* y propongan una mejora concreta.

### 5. Indicador de escalabilidad
Calculen cuántos archivos habría que tocar para cambiar:
* **(a)** El logotipo
* **(b)** La tipografía
* **(c)** El texto del botón principal

Escriban el número de archivos **hoy** y el número **después** de aplicar las correcciones.

### 6. Publicación en el repositorio
Publiquen el plan en el repositorio del proyecto: creen un archivo `docs/plan_recursos.md` o abran un *issue* por cada hallazgo de prioridad alta, asignado a su responsable. **Pongan el enlace en el informe.**

### 7. Planificación para la sesión práctica
Marquen en el plan qué corrección de prioridad alta hará cada integrante el jueves en la **GPE S7**, sobre su propia pantalla.

> **⚠️ Importante:** No se acepta una lista marcada sin evidencia ni evidencia de un proyecto que no es el del grupo. Si un ítem ya se cumple, díganlo y muestren por qué: también es un resultado.

---

## 📦 Formato de entrega

* **Archivo:** Un solo PDF por grupo con el nombre `GTA_S7_Grupo_N.pdf`.
* **Contenido obligatorio:**
  1. Quién revisó qué pantallas.
  2. La lista completa (checklist).
  3. La tabla de hallazgos con responsables.
  4. El resumen de `--analyze-size`.
  5. El indicador de escalabilidad (antes y después).
  6. El enlace al plan en el repositorio.
* **Envío:** Lo sube un integrante en esta tarea y queda entregado para todo el grupo. Si lo entregan después de la fecha, Canvas lo marca como atrasado.

---

## 🤖 Sobre el uso de IA

Pueden usar IA para entender un mensaje de error, una opción de `pubspec.yaml` o la salida de `--analyze-size`. 

**Tengan cuidado con dos respuestas frecuentes que están desactualizadas:**
1. El import de `package:flutter_gen`, que Flutter retiró.
2. Declarar fuentes sin `weight`.

Lo que se evalúa es lo que solo el grupo puede producir: las capturas de sus teléfonos, las líneas de su repositorio, sus mediciones y la explicación del jueves. 

> Si usaron IA, agreguen al final una **«Nota de los autores»** de unas $150$ palabras explicando: qué usaron, qué cambiaron y por qué.

---

## 📚 Recursos de referencia

* **Adding assets and images:** Cómo se declaran carpetas y variantes de densidad.
* **Use a custom font:** Cómo se declaran las fuentes y sus pesos.
* **Internationalizing Flutter apps:** Archivos ARB, plurales, fechas e idiomas soportados.
* **Measuring your app's size:** Cómo usar `--analyze-size`.
* **Retiro del paquete `flutter_gen`:** Por qué falla ese import.