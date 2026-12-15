# ClaimAR — Sistema de animaciones, Motion Design y experiencia de carga

Para ClaimAR debemos establecer un **Motion Design System**, de la misma manera que tenemos un sistema de diseño para colores, tipografía, componentes y espaciado.

La finalidad no es que la aplicación tenga muchas animaciones, sino que cada movimiento transmita información, facilite la navegación, comunique el estado del sistema y genere una percepción de calidad profesional.

Debemos conseguir una experiencia moderna, fluida y coherente, sin comprometer la batería, la memoria, el procesamiento de imágenes ni el funcionamiento en dispositivos de gama baja.

La propuesta está orientada a nuestro stack de Flutter, Dart, Material 3 y Kotlin para integraciones nativas cuando estén justificadas.

---

## 1. Filosofía visual y de movimiento

ClaimAR debe transmitir seguridad, confianza, precisión tecnológica y profesionalismo. No debe parecer un videojuego ni una aplicación experimental.

| Principio | Aplicación |
| --- | --- |
| Functional Motion | Cada animación debe tener una finalidad. |
| Microinteractions | Respuestas visuales pequeñas ante acciones del usuario. |
| Perceived Performance | Mejorar la percepción de velocidad. |
| Spatial Continuity | Mantener continuidad entre pantallas y elementos. |
| Progressive Disclosure | Mostrar información progresivamente. |
| Responsive Feedback | Confirmar inmediatamente las interacciones. |
| Reduced Motion | Respetar preferencias de accesibilidad. |
| Performance First | Priorizar rendimiento sobre decoración. |
| Motion Consistency | Utilizar duraciones y curvas centralizadas. |
| Battery Awareness | Evitar animaciones permanentes innecesarias. |

> Una aplicación profesional no necesita animar todo. Necesita animar correctamente aquello que cambia.

---

## 2. Tecnologías de animación recomendadas

Flutter ya proporciona herramientas suficientemente potentes para implementar la mayor parte del sistema sin instalar dependencias adicionales.

| Tecnología | Utilidad | Recomendación |
| --- | --- | --- |
| `AnimatedContainer` | Cambios de tamaño, color y forma. | Utilizar |
| `AnimatedSwitcher` | Transiciones entre estados. | Utilizar |
| `AnimatedOpacity` | Aparición y desaparición. | Utilizar con moderación |
| `TweenAnimationBuilder` | Progreso y valores animados. | Utilizar |
| `AnimationController` | Animaciones coordinadas y controladas. | Utilizar cuando sea necesario |
| `SlideTransition` | Desplazamientos suaves. | Utilizar |
| `FadeTransition` | Transiciones de visibilidad. | Utilizar |
| `ScaleTransition` | Confirmaciones y cambios de escala. | Utilizar |
| `Hero` | Continuidad visual entre pantallas. | Utilizar selectivamente |
| `CustomPainter` | Indicadores, guías y gráficos personalizados. | Utilizar |
| `SliverAppBar` | Encabezados dinámicos. | Según necesidad |
| `flutter_animate` | Simplificar animaciones declarativas. | Opcional |
| `animations` | Patrones de transición de Material. | Opcional |
| Lottie | Animaciones vectoriales prediseñadas. | Uso limitado |
| Rive | Animaciones vectoriales interactivas. | Uso especializado |
| Shaders | Efectos gráficos avanzados. | Evitar inicialmente |

**Recomendación:** utilizar primero las herramientas nativas de Flutter. Lottie, Rive y otras dependencias deben incorporarse únicamente cuando exista una necesidad que justifique su costo de mantenimiento y ejecución.

---

## 3. Catálogo de estilos de animación

Estos son los principales patrones que podemos utilizar en ClaimAR.

| Patrón | Dónde utilizarlo | Duración orientativa |
| --- | --- | --- |
| Fade In / Out | Contenido y mensajes | 150–200 ms |
| Slide In / Out | Navegación y paneles | 200–300 ms |
| Fade Through | Cambio entre secciones principales | 200–300 ms |
| Shared Axis | Formularios de varios pasos | 250–300 ms |
| Shared Element | Fotografías y detalles | 250–350 ms |
| Container Transform | Tarjeta hacia detalle | 300–350 ms |
| Scale | Botones y confirmaciones | 100–180 ms |
| Staggered Animation | Entrada de pocos elementos | 30–50 ms de separación |
| Crossfade | Cambio de estado de componentes | 150–250 ms |
| Expand / Collapse | Acordeones y secciones | 200–250 ms |
| Progress Animation | Indicadores de avance | 150–250 ms por actualización |
| Skeleton Loading | Carga inicial de contenido | Hasta disponer de datos |
| Shimmer | Skeleton dinámico | Ciclo de 1.200–1.800 ms |
| Morphing | Transformación entre iconos | 200–300 ms |
| Spring Motion | Interacciones físicas puntuales | 200–350 ms |
| Haptic Feedback | Captura y confirmación | Inmediata |

Estas duraciones son valores iniciales recomendados, no tiempos obligatorios para todas las situaciones.

---

## 4. Sistema centralizado de animaciones

Así como centralizamos colores y tipografía, debemos centralizar los parámetros de movimiento.

```
apps/mobile/lib/design_system/
├── theme/
├── tokens/
├── components/
├── layouts/
├── accessibility/
└── motion/
    ├── app_motion.dart
    ├── motion_curves.dart
    ├── motion_preferences.dart
    ├── page_transitions.dart
    └── widgets/
        ├── app_skeleton.dart
        ├── app_loading.dart
        ├── animated_status.dart
        ├── animated_feedback.dart
        └── animated_progress.dart
```

Esta estructura corresponde a la arquitectura objetivo. Mientras se realiza la migración, puede integrarse dentro del frontend existente.

### Motion Tokens

| Token | Duración | Uso |
| --- | --- | --- |
| `instant` | 0 ms | Movimiento reducido |
| `micro` | 80 ms | Respuesta táctil |
| `fast` | 120 ms | Botones e iconos |
| `normal` | 200 ms | Componentes |
| `medium` | 250 ms | Cambios de estado |
| `slow` | 350 ms | Transiciones de pantalla |
| `emphasis` | 450 ms | Confirmaciones especiales |
| `shimmer` | 1.500 ms | Ciclo de skeleton animado |

Ejemplo de implementación:

```dart
import 'package:flutter/material.dart';

abstract final class AppMotion {
  static const instant = Duration.zero;
  static const micro = Duration(milliseconds: 80);
  static const fast = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 350);
  static const emphasis = Duration(milliseconds: 450);

  static const shimmer = Duration(milliseconds: 1500);

  static const standard = Curves.easeInOutCubic;
  static const entrance = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;
  static const emphasized = Curves.easeOutQuart;

  static Duration resolve(
    BuildContext context,
    Duration duration,
  ) {
    return MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : duration;
  }
}
```

No deberíamos tener cientos de duraciones diferentes repartidas entre las pantallas.

---

## 5. Curvas de movimiento

Las curvas determinan cómo acelera y desacelera una animación. Son tan importantes como la duración.

Curvas contempladas: **Lineal**, **Estándar**, **Entrada**, **Salida** y **Spring**.

- **Ease In Out:** aceleración y desaceleración suaves. Adecuada para cambios generales de componentes.

> Las curvas elásticas deben ser excepcionales. En una aplicación de seguros, un movimiento excesivamente juguetón puede reducir la percepción de seriedad.

---

## 6. Pantallas de carga profesionales

No debemos utilizar un único indicador circular para todas las operaciones. Cada proceso requiere una representación diferente.

| Tipo de carga | Componente adecuado |
| --- | --- |
| Inicio de aplicación | Splash Screen nativa |
| Primera carga de pantalla | Skeleton Screen |
| Actualización de información | Indicador lineal discreto |
| Envío de formulario | Loading dentro del botón |
| Subida de fotografías | Progreso determinado |
| Análisis de inteligencia artificial | Estado de procesamiento |
| Carga de fotografía | Placeholder con transición |
| Paginación | Indicador al final de la lista |
| Sincronización offline | Indicador persistente no bloqueante |
| Descarga de documento | Barra de progreso |
| Carga de modelo 3D | Placeholder estático y progreso |
| Operación de duración desconocida | Indicador indeterminado |

### 6.1. Splash Screen

La pantalla de inicio debe ser minimalista, utilizar el logotipo existente y respetar el tema del sistema (claro y oscuro).

Contenido conceptual: **ClaimAR** — *Inspección vehicular inteligente* — "Iniciando aplicación".

> Propuesta conceptual. El símbolo mostrado es ilustrativo; se debe utilizar el logotipo oficial existente de ClaimAR.

**Implementación:** utilizar la SplashScreen API de Android y, si resulta conveniente, `flutter_native_splash`.

La pantalla debe permanecer únicamente durante la inicialización necesaria: configuración, recuperación de sesión, apertura de almacenamiento local y resolución de la ruta inicial.

No debe esperar a que se descarguen todas las pólizas, fotografías, notificaciones o modelos de IA.

**Evitar:** videos de introducción, logotipos 3D, animaciones obligatorias de cinco segundos, sonidos de bienvenida y retrasos artificiales.

### 6.2. Skeleton Screens

Es uno de los patrones más útiles para una aplicación moderna. En lugar de mostrar una pantalla vacía con un círculo girando, se muestra la estructura aproximada del contenido que está por aparecer.

Ejemplo (pantalla "Mis reclamos"): tarjetas con número de reclamo, tipo de daño, fecha y estado (p. ej. `CL-000128 · Colisión vehicular · 15 de diciembre · En revisión`).

**Tipos de skeleton que debemos implementar**

| Componente | Pantallas |
| --- | --- |
| `SkeletonCard` | Reclamos y pólizas |
| `SkeletonList` | Notificaciones y bandeja del perito |
| `SkeletonText` | Información textual |
| `SkeletonImage` | Evidencias fotográficas |
| `SkeletonDetail` | Detalle del siniestro |
| `SkeletonChart` | Analítica futura |
| `SkeletonProfile` | Perfil del usuario |

El skeleton debe mantener aproximadamente las mismas dimensiones que el contenido definitivo para evitar saltos visuales cuando termine la carga.

### 6.3. Shimmer Loading

El shimmer agrega un desplazamiento luminoso sobre el skeleton.

**Reglas de optimización**

- Utilizar un controlador compartido para una región de skeletons.
- No crear un controlador independiente por cada tarjeta.
- Detener la animación cuando desaparezca la pantalla.
- No utilizar shimmer en contenido que ya está disponible localmente.
- Utilizar skeleton estático cuando esté activado el movimiento reducido.
- Limitar la cantidad de placeholders a los elementos visibles.

Para ClaimAR se utilizaría shimmer moderadamente, con colores derivados del tema y sin destellos intensos.
---

## 7. Pantalla de procesamiento de inteligencia artificial

Esta debe ser una de las experiencias más representativas de ClaimAR. Sin embargo, el análisis de IA no debe mantener bloqueado al asegurado mientras el servidor trabaja.

**Contenido conceptual**

- Título: *Evaluación del siniestro* — **Analizando tu vehículo**
- Texto: "Estamos procesando las evidencias para generar una evaluación preliminar."
- Etapas: Evidencias recibidas → Validación de fotografías → **Detección de daños** (en procesamiento) → Evaluación de severidad → Resultado preliminar
- Aviso: "Puedes salir de esta pantalla. Te notificaremos cuando el resultado esté disponible."
- Acción: *Volver a mis reclamos*

**Animaciones que podemos utilizar**

| Animación | Implementación |
| --- | --- |
| Línea de escaneo | CustomPainter o transformación simple |
| Aparición de zonas detectadas | Fade In |
| Cambio de etapa | AnimatedSwitcher |
| Iconos de confirmación | Scale + Fade |
| Indicador de actividad | Pulso suave y limitado |
| Aparición del resultado | Fade Through |
| Máscaras de segmentación | Superposición con opacidad controlada |

La representación del vehículo puede realizarse con una ilustración vectorial ligera. No es necesario cargar el modelo GLB para una pantalla de espera.

> **Advertencia importante:** las etapas mostradas deben corresponder al estado real comunicado por el backend. No debemos simular que se detectaron daños, inventar porcentajes de procesamiento o mostrar resultados generados aleatoriamente. Si no conocemos el progreso exacto, utilizaremos un indicador indeterminado.

---

## 8. Pantalla de subida de fotografías

En este caso sí podemos mostrar progreso determinado, calculado a partir de los bytes enviados y las confirmaciones del servidor.

Lista de evidencias del flujo (siete): Frontal, Posterior, Lateral izquierdo, Lateral derecho, Detalle del daño 1, Detalle del daño 2, VIN o placa.

En la implementación real debemos diferenciar los siguientes estados:

| Estado | Significado |
| --- | --- |
| Pendiente | Fotografía almacenada localmente. |
| Enviando | Transferencia en progreso. |
| Verificando | Servidor validando el archivo. |
| Confirmada | Evidencia almacenada correctamente. |
| Reintentando | Error temporal de comunicación. |
| Error | Requiere intervención o nuevo intento. |

> Llegar al 100 % de transferencia no significa necesariamente que el archivo ya esté validado y almacenado definitivamente.

---

## 9. Loading dentro de botones

Cuando el usuario presiona una acción como iniciar sesión, guardar o enviar, no es necesario cubrir toda la pantalla.

Estados del botón: **Normal → Cargando → Éxito** (p. ej. "Reclamo guardado").

- El botón debe conservar sus dimensiones durante la transición.
- Debe impedir envíos duplicados mientras la operación está en curso.
- Puede implementarse mediante `AnimatedSwitcher` y un `CircularProgressIndicator` pequeño.
- La prevención de duplicados en la interfaz debe complementarse con idempotencia en el backend.

---

## 10. Estados vacíos, errores y recuperación

Las pantallas vacías también forman parte de una experiencia profesional.

| Estado | Mensaje | Acción |
| --- | --- | --- |
| Sin reclamos | Tus siniestros registrados aparecerán aquí. | Registrar reclamo |
| Sin conexión | Puedes continuar trabajando sin internet. | Reintentar conexión |
| Error de carga | No pudimos cargar. Intenta nuevamente en unos momentos. | Reintentar |
| Todo al día | No tienes notificaciones pendientes. | Volver al inicio |

Utilizar iconografía vectorial ligera y animaciones de entrada de una sola ejecución. No es necesario que una ilustración de error, desconexión o ausencia de datos permanezca animada indefinidamente.

---

## 11. Animaciones específicas para cada pantalla de ClaimAR

Matriz de implementación para las funcionalidades existentes y futuras.

| Pantalla | Animaciones recomendadas |
| --- | --- |
| Splash Screen | Aparición breve del logotipo. |
| Login | Fade In, respuesta de botones y validación contextual. |
| Principal asegurado | Entrada suave de tarjetas principales. |
| Principal perito | Aparición de indicadores y tareas pendientes. |
| Mis pólizas | Skeleton, expansión de tarjetas y transición a detalle. |
| Mis reclamos | Skeleton, filtros animados y cambios de estado. |
| Registro de reclamo | Shared Axis entre pasos y progreso lineal. |
| Cámara guiada | Guías visuales, enfoque y confirmación de captura. |
| Escaneo vehicular | Superposición de líneas y zonas detectadas. |
| Galería de evidencias | Hero, zoom y gestos naturales. |
| Detalle del siniestro | Container Transform y secciones expandibles. |
| Resultado preliminar IA | Aparición progresiva de resultados disponibles. |
| Bandeja del perito | Skeleton y transición lista-detalle. |
| Revisión del reclamo | Expansión de secciones y selección de severidad. |
| Notificaciones | Fade, eliminación visual y cambios de lectura. |
| Sincronización | Barras de progreso y cambios de estado. |
| Perfil | Transiciones discretas de componentes. |
| Configuración | Switches y expansión de preferencias. |
| Cambio de idioma | Actualización coherente sin animaciones globales costosas. |
| Cambio de tema | Transición breve de colores cuando sea viable. |
| Realidad aumentada | Superposiciones espaciales y seguimiento nativo. |
| Dashboard futuro | Gráficos animados una sola vez. |

---

## 12. Animaciones en el registro de siniestros

El registro debe utilizar un patrón de navegación progresiva (por ejemplo, paso 4/4 "Revisar información", con botones *Anterior* y *Siguiente*).

- Para avanzar, el contenido puede desplazarse ligeramente hacia la izquierda mientras aparece el siguiente paso. Para retroceder, se invierte la dirección.
- El encabezado, los controles de navegación y la barra de progreso deben permanecer estables.
- No debemos reconstruir todo el formulario ni perder los datos ingresados durante las transiciones.

---

## 13. Animaciones de cámara y captura fotográfica

La cámara es uno de los componentes más sensibles al rendimiento de ClaimAR.

Ejemplo de overlay: "Vista frontal · 1/7", "Iluminación adecuada", "Alinea el vehículo dentro de la guía."

### Microinteracciones de captura

| Evento | Respuesta visual | Duración |
| --- | --- | --- |
| Cámara disponible | Fade In de guías | 150 ms |
| Vehículo alineado | Cambio de color de contorno | 150 ms |
| Enfoque | Indicador localizado | 200 ms |
| Captura | Confirmación visual discreta | 80–120 ms |
| Foto válida | Icono de confirmación | 200 ms |
| Foto borrosa | Advertencia contextual | 150 ms |
| Cambio de ángulo | Transición de guía | 250 ms |
| Siete fotos completadas | Confirmación final | 300 ms |

### Optimización obligatoria

La animación de las guías no debe provocar la reconstrucción del preview completo de la cámara.

Debemos separar las capas de renderizado, utilizar `RepaintBoundary` cuando las mediciones lo justifiquen, limitar la frecuencia del análisis de frames y evitar ejecutar inferencia sobre todas las imágenes del flujo de video sin necesidad.

Durante la captura, se priorizarán cámara, enfoque, procesamiento y almacenamiento sobre cualquier animación decorativa.
---

## 14. Visualización de fotografías

Cuando el usuario seleccione una evidencia, podemos utilizar una transición `Hero` entre la miniatura y la fotografía ampliada (vista de galería → vista ampliada con zoom).

- La miniatura debe cargarse primero y la imagen de mayor resolución posteriormente, sin mantener simultáneamente todas las fotografías originales decodificadas en memoria.
- Podemos utilizar `InteractiveViewer` para zoom y desplazamiento.
- Las imágenes sensibles no deben almacenarse en cachés persistentes sin cifrado ni enviarse a servicios externos para generar efectos visuales.

---

## 15. Animaciones de resultados de inteligencia artificial

Cuando el resultado esté disponible, debemos mostrarlo con claridad y sin dramatización.

Ejemplo de contenido:

- **Resultado preliminar:** Daño moderado — *Pendiente de revisión humana*
- **Severidad estimada:** Leve / **Moderado** / Grave
- **Partes identificadas:** Parachoques delantero, Guardafango izquierdo
- Aviso: "Este resultado es orientativo y no constituye una decisión definitiva sobre cobertura o indemnización."

Las animaciones permitidas incluyen aparición de las partes detectadas, transición del indicador de severidad, despliegue de explicaciones y superposición de máscaras.

No utilizaría confeti, efectos de celebración, alarmas dramáticas, pantallas rojas parpadeantes o animaciones que hagan parecer infalible el resultado del modelo.

---

## 16. Notificaciones y microinteracciones

Las microinteracciones son pequeños detalles que diferencian una interfaz básica de una interfaz cuidada.

| Interacción | Efecto recomendado |
| --- | --- |
| Presionar botón | Ripple de Material o respuesta de escala ligera. |
| Seleccionar tarjeta | Cambio de borde y color. |
| Activar configuración | Transición nativa del switch. |
| Marcar notificación como leída | Cambio de color y peso tipográfico. |
| Actualizar contador | AnimatedSwitcher. |
| Expandir información | AnimatedSize. |
| Cambiar filtro | Desplazamiento del indicador de selección. |
| Guardar borrador | Icono de confirmación discreto. |
| Eliminar elemento | Fade y colapso del espacio. |
| Copiar información | Confirmación breve. |
| Abrir diálogo | Fade y escala ligera. |
| Abrir Bottom Sheet | Deslizamiento vertical. |
| Validar campo | Aparición del mensaje sin saltos bruscos. |
| Recuperar conexión | Transición de banner de estado. |

Evitar animaciones de sacudida en campos incorrectos. Un borde, un icono y un mensaje comprensible son generalmente suficientes.

---

## 17. Retroalimentación háptica

La vibración también forma parte de la experiencia de interacción.

| Evento | Respuesta |
| --- | --- |
| Selección de opción | `HapticFeedback.selectionClick()` |
| Captura de fotografía | `HapticFeedback.lightImpact()` |
| Confirmación importante | `HapticFeedback.mediumImpact()` |
| Cambio de paso | Opcional, ligera |
| Error de validación | Preferentemente visual |
| Desplazamiento | Ninguna |
| Procesamiento IA | Ninguna |
| Progreso de subida | Ninguna |

La retroalimentación debe respetar las preferencias del usuario y las capacidades del dispositivo. No debemos utilizar vibración constante, sonidos innecesarios ni alertas invasivas.

---

## 18. Lottie, Rive, animaciones nativas y 3D

No todas las tecnologías de animación tienen el mismo costo ni cumplen la misma función.

- **Lottie:** adecuado para ilustraciones vectoriales prediseñadas, confirmaciones, estados vacíos y animaciones breves de bienvenida. *Riesgo:* archivos JSON complejos, máscaras y numerosas capas pueden incrementar el procesamiento.
- **Rive:** adecuado para componentes interactivos con máquinas de estados y animaciones que responden al usuario. *Riesgo:* dependencia adicional, recursos especializados y mayor mantenimiento.
- **Flutter nativo:** ideal para transiciones, botones, navegación, skeletons, indicadores y cambios de estado. Será nuestra opción principal.
- **Modelos 3D GLB:** adecuados para visualización vehicular interactiva, selección de partes y futura realidad aumentada. *Riesgo:* consumo de GPU, memoria, texturas y batería.

### Selección para ClaimAR

| Tecnología | Decisión propuesta |
| --- | --- |
| Animaciones nativas Flutter | Base del sistema |
| CustomPainter | Cámara, gráficos y guías |
| Material Motion | Navegación especializada |
| Lottie | Opcional para animaciones puntuales |
| Rive | Solo si existe una interacción que lo justifique |
| GLB | Visualización vehicular y AR |
| GIF animados | Evitar en la interfaz principal |
| Videos de fondo | Evitar |
| Partículas | Evitar |
| Shaders complejos | Evitar inicialmente |
---

## 19. Tendencias visuales modernas aplicables

Podemos adoptar tendencias de diseño contemporáneas sin sacrificar usabilidad.

- **Bento Grid:** tarjetas modulares para paneles de información.
- **Dark Mode:** superficies oscuras y jerarquía visual consistente.
- **Bottom Sheets:** acciones contextuales sin abandonar la pantalla.
- **Status Timeline:** seguimiento comprensible del ciclo del reclamo.
- **Minimalismo funcional:** tipografía, espaciado y acciones claras.
- **Glassmorphism:** uso excepcional; preferir superficies opacas.

No utilizaría Glassmorphism de forma generalizada debido al costo de los desenfoques, los problemas de contraste y la dificultad de mantener una experiencia consistente sobre fotografías.

Tampoco utilizaría Neumorphism como sistema principal, porque puede dificultar la identificación de botones y controles.

---

## 20. Rendimiento, optimización y consumo energético

Esta es la parte más importante de la implementación.

### 20.1. Presupuesto de renderizado

| Pantalla | Intervalo disponible por frame |
| --- | --- |
| 60 Hz | 16,67 ms |
| 90 Hz | 11,11 ms |
| 120 Hz | 8,33 ms |
| Animaciones decorativas | 0 activas en pantallas no visibles |

Estos intervalos corresponden a la frecuencia de actualización. Flutter debe mantener los tiempos de construcción y rasterización dentro del presupuesto correspondiente. No debemos forzar 120 FPS en todos los dispositivos.

### 20.2. Costo relativo de los efectos

Comparación cualitativa de costo gráfico:

| Efecto | Costo |
| --- | --- |
| Transformación y desplazamiento | Bajo |
| Cambio de color | Bajo |
| Escala simple | Bajo |
| Fade en componentes pequeños | Bajo |
| Skeleton estático | Bajo |
| Shimmer compartido | Moderado |
| Animación de dimensiones | Variable |
| Lottie complejo | Variable |
| Sombras dinámicas múltiples | Elevado |
| Blur de pantalla completa | Elevado |
| Renderizado 3D permanente | Elevado |

*Escala ilustrativa, no resultados de benchmarks. El costo real depende del dispositivo, tamaño de las capas y complejidad de la implementación.*

### 20.3. Reglas técnicas de optimización

| Técnica | Utilidad |
| --- | --- |
| `const` widgets | Reducir reconstrucciones innecesarias. |
| `AnimatedBuilder.child` | Reutilizar subárboles estáticos. |
| `RepaintBoundary` | Aislar repintados cuando resulte beneficioso. |
| `TickerMode` | Desactivar tickers en secciones no activas. |
| `dispose()` | Liberar AnimationControllers. |
| App Lifecycle | Pausar efectos cuando la app pasa a segundo plano. |
| `ListView.builder` | Construir elementos de manera perezosa. |
| `SliverList` | Optimizar listas y scroll. |
| `cacheWidth` / `cacheHeight` | Reducir tamaño de decodificación de imágenes. |
| Isolates | Descargar trabajo Dart intensivo del hilo de UI. |
| Riverpod `select` o equivalente | Reducir reconstrucciones por cambios de estado. |
| CustomPainter `shouldRepaint` | Evitar repintados innecesarios. |
| Debounce y throttling | Limitar actualizaciones demasiado frecuentes. |
| Impeller | Aprovechar el renderizador de Flutter en plataformas compatibles. |

Impeller es parte del motor de renderizado de Flutter. No necesitamos crear un motor gráfico propio ni incorporar una biblioteca adicional para utilizarlo donde esté soportado.

### 20.4. Consumo de memoria de imágenes

Una fotografía JPEG comprimida puede ocupar poco espacio en almacenamiento, pero mucho más cuando se decodifica.

Fórmula de estimación: `ancho × alto × 4 bytes` (RGBA).

Ejemplo: siete fotografías de 4.000 × 3.000 píxeles pueden representar aproximadamente 320 MiB de memoria de píxeles si se mantienen decodificadas simultáneamente. Por eso es fundamental utilizar miniaturas para las listas y cargar los originales únicamente cuando se necesiten.

---

## 21. Modos de rendimiento adaptativo

Podemos diseñar un sistema que ajuste los efectos visuales según las preferencias de accesibilidad, el estado energético y las necesidades de la pantalla.

| Característica | Normal | Ahorro | Movimiento reducido |
| --- | --- | --- | --- |
| Transiciones | Completas | Breves | Instantáneas o mínimas |
| Skeleton | Shimmer moderado | Estático | Estático |
| Lottie | Puntual | Desactivado | Estático |
| Rive decorativo | Según necesidad | Desactivado | Desactivado |
| Blur | Limitado | Desactivado | Preferentemente desactivado |
| Animaciones repetitivas | Limitadas | Desactivadas | Desactivadas |
| 3D interactivo | Disponible | Bajo demanda | Según necesidad |
| Cámara | Funcional | Funcional | Funcional |
| Sincronización | Normal | Según política energética | Normal |

Podemos comenzar respetando `MediaQuery.disableAnimationsOf(context)`, el ciclo de vida de la aplicación y las señales de ahorro energético disponibles mediante integración nativa cuando se justifique.

---

## 22. Estrategia de percepción de velocidad

| Tiempo de operación | Comportamiento propuesto |
| --- | --- |
| 0–100 ms | Respuesta inmediata, sin loader. |
| 100–300 ms | Retroalimentación discreta. |
| 300–1.000 ms | Indicador contextual si resulta necesario. |
| 1–3 segundos | Skeleton o indicador de carga visible. |
| 3–10 segundos | Mensaje que explique la operación. |
| Más de 10 segundos | Progreso real o procesamiento no bloqueante. |
| Operaciones prolongadas | Permitir salir y recibir notificación. |

### Patrones que debemos aplicar

- **Stale While Revalidate:** mostrar los datos locales disponibles mientras se consulta una actualización remota.
- **Optimistic UI:** reflejar inmediatamente acciones reversibles de bajo riesgo, como marcar una notificación como leída, con recuperación si el servidor rechaza la operación.
- **Progressive Loading:** mostrar primero la información esencial y cargar después fotografías, detalles y contenido secundario.
- **Lazy Loading:** cargar recursos únicamente cuando sean necesarios.
- **Prefetching controlado:** anticipar información que probablemente se utilizará, siempre respetando privacidad, consumo de datos y batería.

> No debemos utilizar Optimistic UI para confirmar cobertura, decisiones del perito o almacenamiento definitivo de evidencias sin confirmación del servidor.

---

## 23. Accesibilidad del movimiento

| Requisito | Aplicación |
| --- | --- |
| Reduced Motion | Respetar preferencias del sistema. |
| WCAG 2.2 | Utilizar como referencia de accesibilidad. |
| Destellos | Evitar parpadeos y efectos estroboscópicos. |
| Movimiento automático | Evitar ciclos decorativos prolongados. |
| TalkBack | Comunicar estados de carga y resultados relevantes. |
| Contraste | Mantener legibilidad durante las transiciones. |
| Escalado de texto | No romper animaciones con fuentes grandes. |
| Interacción | No exigir esperar una animación para continuar. |
| Orientación | Mantener coherencia en horizontal y tabletas. |
| Estados | No depender únicamente del color o movimiento. |

---

## 24. Herramientas de evaluación y pruebas

| Herramienta | Finalidad |
| --- | --- |
| Flutter DevTools | Rendimiento, memoria y reconstrucciones. |
| Flutter Performance Overlay | Tiempos de UI y rasterización. |
| Android Studio Profiler | CPU, memoria y actividad energética. |
| Perfetto | Trazas detalladas del sistema. |
| Android GPU Inspector | Análisis gráfico cuando sea necesario. |
| Flutter Widget Tests | Estados y comportamiento. |
| Golden Tests | Consistencia visual. |
| Integration Tests | Fluidez y flujos completos. |
| Dispositivos físicos | Validación real de cámara y consumo. |

Las pruebas de rendimiento deben realizarse en modo **profile** o **release**, no únicamente en debug.

---

## 25. Animaciones y efectos que debemos evitar

| Efecto | Motivo |
| --- | --- |
| Parallax permanente | Procesamiento y distracción. |
| Fondos de partículas | Consumo sin utilidad funcional. |
| Videos de fondo | Batería, memoria y tamaño de recursos. |
| GIF de alta resolución | Decodificación y consumo. |
| Gradientes animados permanentes | Repintado continuo. |
| Blur de pantalla completa | Costo de composición gráfica. |
| Sombras animadas complejas | Mayor costo de rasterización. |
| Modelos 3D en todas las pantallas | Uso innecesario de GPU. |
| Rebotes exagerados | Pérdida de coherencia profesional. |
| Confeti | Inadecuado para el contexto de un siniestro. |
| Animación de todas las tarjetas al hacer scroll | Distracción y procesamiento repetido. |
| Splash Screen con tiempo fijo | Retraso artificial. |
| Barras de progreso inventadas | Información engañosa. |
| Loader global para cada solicitud HTTP | Bloqueo innecesario. |
| Animaciones que impiden interactuar | Mala experiencia de usuario. |

---

## 26. Componentes reutilizables que debemos desarrollar

| Componente | Responsabilidad |
| --- | --- |
| `AppMotion` | Duraciones y configuración centralizada. |
| `AppPageTransition` | Navegación consistente. |
| `AppSkeleton` | Placeholder reutilizable. |
| `AppShimmer` | Efecto compartido de carga. |
| `AppLoadingIndicator` | Indicador indeterminado. |
| `AppProgressBar` | Progreso determinado. |
| `AppLoadingButton` | Botones con estado de procesamiento. |
| `AppAsyncContent` | Loading, data, empty y error. |
| `AppEmptyState` | Pantallas sin contenido. |
| `AppErrorState` | Errores recuperables. |
| `AppOfflineBanner` | Estado de conectividad. |
| `AppSyncIndicator` | Sincronización persistente. |
| `AppAnimatedStatus` | Transición de estados del reclamo. |
| `AppSuccessFeedback` | Confirmación visual. |
| `AppStepIndicator` | Formularios progresivos. |
| `AppEvidenceThumbnail` | Miniaturas y carga de imágenes. |
| `AppProcessingView` | Procesamiento de IA. |
| `AppCameraOverlay` | Guías de captura. |
| `AppHaptics` | Retroalimentación háptica centralizada. |
| `AppMotionPreferences` | Accesibilidad y ahorro energético. |

No es obligatorio crear los veinte componentes desde el primer día. Deben incorporarse a medida que aparezcan necesidades reales de reutilización.

---

## 27. Roadmap de implementación

**Progreso: 0/25 tareas (0 %)**

### P0 — Fundamentos
- [ ] Centralizar Motion Tokens
- [ ] Implementar preferencias de movimiento reducido
- [ ] Auditar animaciones existentes
- [ ] Configurar Splash Screen nativa
- [ ] Crear estados de carga, error y ausencia de datos

### P1 — Experiencia funcional
- [ ] Implementar Skeleton Screens
- [ ] Crear botones con loading
- [ ] Implementar transiciones de navegación
- [ ] Implementar progreso real de evidencias
- [ ] Crear indicador de sincronización
- [ ] Implementar estados de procesamiento IA

### P2 — Experiencia avanzada
- [ ] Implementar Hero para evidencias
- [ ] Mejorar microinteracciones de cámara
- [ ] Incorporar retroalimentación háptica
- [ ] Implementar transiciones de formularios
- [ ] Optimizar carga progresiva de fotografías

### P3 — Optimización
- [ ] Medir tiempos de frames
- [ ] Medir memoria durante captura
- [ ] Evaluar consumo energético
- [ ] Probar dispositivos de gama baja
- [ ] Validar accesibilidad y temas

### P4 — Evolución opcional
- [ ] Evaluar Lottie
- [ ] Evaluar Rive
- [ ] Evaluar animaciones 3D
- [ ] Integrar movimiento en ARCore

---

## 28. Directrices para incorporar en `.cerebro`

Estas instrucciones deben quedar registradas para que cualquier agente de programación respete el sistema de movimiento de ClaimAR.

### MOTION DESIGN, ANIMACIONES Y ESTADOS DE CARGA

#### Principios obligatorios
- Toda animación debe tener una finalidad funcional.
- Priorizar rendimiento, accesibilidad, privacidad y consumo energético.
- Utilizar las capacidades nativas de Flutter antes de incorporar dependencias externas.
- Centralizar duraciones, curvas y preferencias mediante Motion Tokens.
- Mantener coherencia con Material 3, el Design System y la identidad visual de ClaimAR.
- Respetar el movimiento reducido y las preferencias del sistema operativo.
- No utilizar animaciones decorativas permanentes sin justificación.

#### Estados de carga
- Utilizar skeletons para la carga inicial de contenido estructurado.
- Utilizar indicadores contextuales para operaciones pequeñas.
- Utilizar progreso determinado cuando existan datos reales de avance.
- No inventar porcentajes, etapas ni tiempos de procesamiento.
- Mantener disponible el contenido local mientras se actualizan datos remotos.
- Permitir abandonar operaciones prolongadas cuando sea seguro.
- Diferenciar loading, success, empty, error, offline y processing.

#### Optimización
- Evitar reconstrucciones y repintados innecesarios.
- Liberar AnimationControllers y recursos gráficos.
- Detener animaciones de pantallas no visibles y aplicaciones en segundo plano.
- No utilizar blur, shaders, partículas o modelos 3D sin justificación y medición.
- Evitar decodificar fotografías originales para miniaturas.
- No interferir con la captura, cifrado, almacenamiento o sincronización de evidencias.
- Evaluar dependencias externas según mantenimiento, licencia, tamaño, memoria y rendimiento.

#### Seguridad y experiencia
- No confirmar operaciones críticas antes de recibir confirmación real.
- No presentar resultados preliminares de IA como decisiones definitivas.
- No utilizar imágenes sensibles en servicios externos de animación.
- No perder formularios, evidencias o estados durante las transiciones.
- Mantener revisión humana obligatoria.
- Respetar internacionalización, modo oscuro, escalado de texto y diseño adaptable.

#### Verificación
Antes de finalizar cambios visuales:
1. Revisar los componentes existentes y evitar duplicaciones.
2. Verificar funcionamiento en temas claro y oscuro.
3. Verificar español e inglés.
4. Comprobar movimiento reducido.
5. Evaluar tiempos de frames en modo profile.
6. Comprobar memoria, batería y ciclo de vida.
7. Ejecutar pruebas relevantes.
8. Documentar decisiones, resultados y limitaciones.

> No afirmar que una animación está optimizada sin mediciones que lo respalden.

---

## 29. Documentación recomendada dentro del repositorio

```
claimar/
├── .cerebro
├── AGENTS.md
├── CLAIMAR_ARCHITECTURE.md
└── docs/
    ├── architecture/
    └── design/
        ├── DESIGN_SYSTEM.md
        ├── MOTION_DESIGN.md
        ├── LOADING_STATES.md
        ├── ACCESSIBILITY.md
        └── PERFORMANCE_BUDGET.md
```

---

## 30. Recomendación definitiva para ClaimAR

| Área | Selección |
| --- | --- |
| Motion Design | Flutter nativo |
| Estilo | Material 3 personalizado |
| Identidad | Azul institucional `#0F2C59` e Inter |
| Pantalla inicial | Splash Screen nativa |
| Carga de contenido | Skeleton + shimmer moderado |
| Navegación | Fade Through, Shared Axis y Hero |
| Cámara | CustomPainter y microinteracciones |
| Procesamiento IA | Etapas reales no bloqueantes |
| Sincronización | Progreso determinado y persistente |
| Confirmaciones | Scale, Fade y retroalimentación háptica |
| Animaciones externas | Lottie o Rive únicamente si se justifican |
| Visualización 3D | Bajo demanda |
| Accesibilidad | Reduced Motion |
| Optimización | Flutter DevTools y pruebas físicas |

**La experiencia de ClaimAR debe sentirse tecnológica, moderna y precisa, pero también rápida, sobria y confiable.**

---

> Las propuestas visuales son conceptuales. No se han inspeccionado las animaciones implementadas en código, comprobado versiones instaladas ni realizado benchmarks en dispositivos físicos. Las duraciones y tecnologías opcionales quedan pendientes de validación antes de incorporarlas.
