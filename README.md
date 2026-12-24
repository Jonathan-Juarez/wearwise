<p align="center">
  <img src="assets/wearwise_icon.png" width="96" alt="Wearwise" />
</p>

<h1 align="center">Wearwise</h1>

<p align="center">
  Aplicación móvil local para organizar tu ropa diaria, llevar el conteo real de usos por prenda y controlar tus entregas de lavandería sin depender de internet ni servidores externos.
</p>

## Descarga (Android)

Descarga el archivo adecuado desde la [última versión publicada en GitHub Releases](https://github.com/Jonathan-Juarez/wearwise/releases/latest):

| Archivo | Dispositivo recomendado |
| :--- | :--- |
| `app-arm64-v8a-release.apk` | **Android moderno (64 bits)** — recomendado para la mayoría |
| `app-armeabi-v7a-release.apk` | **Android antiguo (32 bits)** |
| `app-x86_64-release.apk` | **Emuladores o tablets x86** |

> Si instalas por primera vez fuera de Play Store, Android te pedirá habilitar *Instalar apps desconocidas* para tu navegador o gestor de archivos.

## Capturas de pantalla

| Día | Semana | Prendas | Ajustes |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/dia.jpg" width="200" alt="Día" /> | <img src="docs/screenshots/semana.jpg" width="200" alt="Semana" /> | <img src="docs/screenshots/prendas.jpg" width="200" alt="Prendas" /> | <img src="docs/screenshots/ajustes.jpg" width="200" alt="Ajustes" /> |

## Qué hace

### Día
* Muestra tu atuendo del día colgado en una barra de ropero animada, con navegación rápida entre días.
* Permite marcar o desmarcar prendas como usadas el día de hoy dentro del periodo activo.
* Propone alternativas con prendas limpias disponibles sin chocar con los próximos días del plan.
* Muestra el pronóstico del clima (hasta 7 días) por ubicación GPS y sugiere capas cuando refresca.
* Incluye la canasta de lavandería basada en tus usos reales, con peso opcional (kg) y cálculo automático del gasto.

### Semana
* Organiza tus atuendos en ciclos dinámicos (`Semana 1`, `Semana 2`, …), permitiendo agregar o quitar semanas según lo necesites.
* Permite crear, editar y eliminar momentos del día (`Mañana`, `Todo el día`, `Tarde`, `Noche`, `Dormir`).

### Prendas
* Agrupa tu guardarropa por categoría y lo ordena internamente por tipo de prenda.
* Permite agregar, editar, inactivar (sin borrar) o eliminar prendas con vista previa del ícono.
* Admite foto real cuadrada (`1:1`) opcional comprimida en **WebP**, con análisis local para sugerir color, patrón y tipo (siempre editable antes de guardar).
* Incluye **Estadísticas de uso** con usos totales, gasto acumulado de lavandería y prendas más o menos usadas.

### Notificaciones y recordatorios
* Tres recordatorios automáticos programados en la hora local del dispositivo:
  * **Aviso atuendo diario:** todos los días a la hora configurada con el atuendo principal y el clima cuando está disponible.
  * **Aviso lavandería:** los días configurados de entrega (por defecto miércoles y domingo) a la hora elegida con las prendas a entregar.
  * **Respaldo local:** cada 14 días a las 10:00 AM a partir del primer uso con datos reales o del último respaldo exportado.

### Ajustes y respaldos
* Gestión de múltiples periodos independientes con sus fechas, rutina semanal, días de lavandería, ciudad para clima y costo por kilo.
* Cambio de tema (`Sistema` / `Claro` / `Oscuro`) con transición circular y opción de **Efecto vidrio** (modo ligero desactivado por defecto para mayor fluidez), ambos con persistencia local.
* Navegación adaptativa (barra inferior con deslizamiento horizontal entre secciones sin recargar en móvil, y barra lateral colapsable en pantalla ancha).
* Exportación e importación de respaldo completo en archivo `.zip` (base de datos y fotos).
* Reinicio de contadores en dos pasos sin borrar tus prendas ni tu plan.
