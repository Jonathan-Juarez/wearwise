# Wearwise

App personal para organizar qué ropa usar cada día, llevar el conteo real de usos por prenda y controlar las entregas de lavandería. Funciona **sin cuentas, sin servidor y sin necesidad de internet**.

---

## Objetivo

Ayudarte a decidir rápido qué ponerte, evitar quedarte sin prendas limpias en mitad de la semana y mantener visibilidad de tus usos y gastos de lavandería desde un solo lugar, con tus datos guardados únicamente en tu dispositivo.

---

## Qué puedes hacer hoy

- **Armario del día (`Día`):**
  - Muestra las prendas del día colgadas en una barra de ropero animada, con transición lateral al deslizar entre días.
  - Permite marcar y desmarcar prendas como usadas (solo el día de hoy dentro del periodo activo).
  - Propone **sugerencias alternativas** con prendas limpias disponibles, evitando choques con tu plan próximo y reemplazando el atuendo del día sin duplicar usos.
  - Muestra el **clima real por GPS** (temperatura actual y pronóstico de los próximos 7 días) con recomendación de capa cuando hace frío o fresco.
  - Incluye la **canasta de lavandería** basada en tus usos reales, con registro opcional de peso (kg) y cálculo automático del gasto.

- **Plan semanal (`Semana`):**
  - Organiza tus atuendos en ciclos dinámicos (`Semana 1`, `Semana 2`, …), permitiendo agregar o quitar semanas según lo necesites.
  - Permite agregar, editar y eliminar momentos del día (`Mañana`, `Todo el día`, `Tarde`, `Noche`, `Dormir`) eligiendo prendas agrupadas por tipo.

- **Inventario (`Prendas`):**
  - Agrupa tus prendas por categoría y las ordena internamente por tipo.
  - Permite crear, editar, **inactivar** (sin borrar) o eliminar prendas, con vista previa grande del ícono vectorial.
  - Soporta **foto real cuadrada (`1:1`)** opcional con recorte en pantalla y análisis local para sugerir color, patrón y, cuando la foto muestra la prenda completa sobre fondo liso, el tipo.
  - Incluye **Estadísticas de uso** (usos totales, gasto acumulado de lavandería y prenda más/menos usada cuando ya existen registros).

- **Periodos y ajustes (`Ajustes`):**
  - Múltiples periodos independientes (ej. universidad, prácticas), cada uno con sus propias fechas, rutina semanal, días de lavandería, ubicación para clima y costo por kilo.
  - **Notificaciones locales** diarias y de lavandería con rango de fechas y horas independiente, sin Firebase.
  - **Resumen sin internet:** exporta un archivo HTML con todas tus semanas y reglas para guardarlo o compartirlo.
  - Tema `Sistema`, `Claro` u `Oscuro` con transición de revelación circular y splash nativo claro/oscuro.
  - Reinicio de contadores con confirmación en dos pasos (conserva tus prendas y tu plan).

---

## Limitaciones actuales

- **Inicio vacío:** la app arranca sin prendas ni rutinas precargadas para que cada usuario registre su propio guardarropa.
- **Sin sincronización en la nube:** todo se guarda localmente en SQLite (Drift); si desinstalas la app o cambias de teléfono, no hay respaldo automático en cuenta.
- **Pronóstico de clima de hasta 7 días:** el clima se consulta vía Open-Meteo solo para hoy y los próximos 7 días reales; si no hay internet o ubicación, la app funciona normal sin mostrar clima.
- **Detección visual local heurística:** el análisis de fotos corre 100% en el dispositivo con algoritmos de color y gradientes (sin modelo de IA entrenado en la nube); funciona mejor con luz pareja y fondo liso contrastante, y siempre permite ajustar el resultado manualmente.
- **Alarmas en Android:** en teléfonos con ahorro de batería agresivo, es necesario permitir inicio automático / segundo plano sin restricciones para que las notificaciones lleguen con la app cerrada. Forzar detención en Ajustes del sistema cancela las alarmas locales hasta volver a abrir la app.

---

## Cómo ejecutarla

```bash
flutter pub get
flutter run
```

### Pruebas y análisis

```bash
flutter analyze
flutter test
```

Si modificas las tablas de Drift (`lib/core/database/app_database.dart`):

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Tecnologías

Flutter (Material 3), Riverpod, Drift (SQLite), `flutter_local_notifications`, `timezone`, `geolocator`, `image_picker`, `image_cropper`, `hugeicons`, `share_plus` y `flutter_native_splash`.
