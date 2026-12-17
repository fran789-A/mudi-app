# MUDI App — Creación de Tickets y Cotizaciones en PDF

Aplicación multiplataforma (**Android** y **Windows**) desarrollada en **Flutter** para la creación rápida de tickets y cotizaciones en PDF con la identidad de marca de **MUDI**, pensada para trabajar sin conexión (*offline-first*) y sincronizar datos entre dispositivos.

---

## Alcance por Versiones

### Versión 1 (MVP)
Enfocada en el flujo completo de cotización, gestión e identidad de marca:

1. **Generador Rápido de Ticket / Cotización**
   - Captura ágil de datos del cliente, fecha de emisión y vigencia.
   - Partidas dinámicas (concepto/descripción, cantidad, precio unitario, descuento por partida o general).
   - Cálculo automático en tiempo real de subtotal, impuestos (IVA configurable) y total.
   - Folio consecutivo automático (ej. `MUDI-2026-0001`).
   - Vista previa en vivo del documento y exportación a **PDF** en un clic (guardar, imprimir o compartir).

2. **Gestión de Tickets e Historial**
   - Listado de tickets con búsqueda por folio o cliente.
   - Filtros por estado: `Borrador`, `Cotizado`, `Aprobado`, `En proceso`, `Cerrado`.
   - Acción rápida de **Duplicar** para reutilizar cotizaciones previas.

3. **Configuración de Marca MUDI**
   - Carga y actualización de logotipo.
   - Datos fiscales/comerciales de la empresa, contacto y cuentas bancarias.
   - Color corporativo principal y términos y condiciones predeterminados para el PDF.

### Versiones Posteriores (V2+)
- **Sincronización en la nube** bidireccional entre Android y Windows mediante **Supabase** (PostgreSQL + Storage).
- **Catálogo de productos/servicios** para autocompletar partidas en segundos.
- **Libreta de clientes** con historial de cotizaciones asociadas.
- Reportes básicos y estadísticas de cotizaciones aprobadas.

---

## Arquitectura Propuesta

El proyecto seguirá una arquitectura modular (*feature-first*) con enfoque **Offline-First**:

- **Framework:** Flutter (Android + Windows).
- **Base de datos local:** SQLite vía `drift` (soporte nativo en Android y Windows para operar sin internet).
- **Generación de PDF:** `pdf` + `printing` (renderizado idéntico en móvil y escritorio).
- **Backend y Sincronización en la nube:** **Supabase** (PostgreSQL + Storage) mediante repositorios desacoplados (`sync_status`, `updated_at`, UUIDs) para que la capa local funcione desde el día 1 y la sincronización se conecte sin reescribir la lógica de negocio.
- **Prevención de pausa en Supabase (Keep-Alive cada 6 días):** Para evitar que el proyecto en el plan gratuito de Supabase se pause tras 7 días sin actividad, el sistema registrará la fecha de la última petición; si han transcurrido **6 días** sin ninguna petición, ese mismo día ejecutará automáticamente una petición ligera de verificación (*health-check* / lectura mínima) en segundo plano (respaldado opcionalmente por un job programado en GitHub Actions en caso de que ningún dispositivo se haya abierto en ese periodo).

### Estructura Inicial Planificada

```text
lib/
├── core/
│   ├── database/        # Esquema local (Drift/SQLite)
│   ├── pdf/             # Plantilla PDF corporativa MUDI
│   ├── sync/            # Adaptador de sincronización (Nube)
│   └── theme/           # Estilos y tema Material 3 (responsive)
└── features/
    ├── tickets/         # Creación, edición, cálculo e historial de tickets
    └── brand_settings/  # Configuración de marca, logo y condiciones
```

---

## Modelo de Datos Base (V1)

- **`brand_settings`**: nombre comercial, razón social, RFC, teléfono, correo, dirección, ruta/URL del logo, datos bancarios, color de acento, porcentaje de IVA por defecto, términos y condiciones.
- **`tickets`**: `id` (UUID), `folio`, `status`, `client_name`, `client_phone`, `client_email`, `issue_date`, `valid_until`, `subtotal`, `discount_total`, `tax_rate`, `tax_total`, `total`, `notes`, `created_at`, `updated_at`, `sync_status`.
- **`ticket_items`**: `id` (UUID), `ticket_id`, `description`, `quantity`, `unit_price`, `discount`, `line_total`, `sort_order`.
