# Kairos Mobile (`kairos-mobile`)

> *"Las mejores conexiones suceden en el momento oportuno, el instante adecuado en el que algo especial sucede."*

Aplicación móvil multiplataforma desarrollada en **Flutter (Dart `^3.14.0`)** bajo arquitectura **MVVM + Repository (*Feature-First*) + Riverpod**, conectada al backend **Laravel 13 (`kairos-backend`)**.

---

## 1. Fundamentos del Producto y Privacidad por Diseño

El diseño funcional y técnico del MVP parte de los hallazgos validados en `docs/resultados_encuesta.xlsx`:

1. **Puerta de Confianza (`91.7 %` exige perfiles reales):** Onboarding con foto principal y validación mediante selfie en vivo (*liveness*) + comparación **1:1**, bloqueando reactivamente el **Modo Activo** mientras `isVerified == false`.
2. **Modo Activo bajo Demanda (`100 %` de interesados no mantiene GPS/BT activos 24/7):** Cero rastreo pasivo en segundo plano (`ACCESS_BACKGROUND_LOCATION`) y cero mapas con pines exactos. El cliente transforma las coordenadas localmente en una zona difusa (`GeohashEncoder`) con apagado automático (`TTL` de 1–2 horas) y botón de modo invisible en un toque.
3. **Rompehielos Contextuales y Redes Protegidas:** Selección clara de **intención del momento** (*Nuevas amistades*, *Charlar en el momento*, *Networking / Estudio*, *Compartir evento*), etiquetas de intereses para facilitar el primer saludo y redes sociales (`Instagram` / `WhatsApp`) ocultas por defecto hasta compartirlas bajo doble consentimiento en un *match*.

---

## 2. Arquitectura en Flutter (`MVVM + Repository + Riverpod`)

* **Views (`presentation/views/`):** Widgets declarativos con diseño oscuro inmersivo, ilustraciones vectoriales `CustomPainter` y validaciones de formulario. Nunca acceden directamente a `Dio`, sensores ni almacenamiento.
* **ViewModels (`presentation/viewmodels/`):** `Notifier`s de **Riverpod 3** (`AuthViewModel`, `ProfileViewModel`) que gestionan estados inmutables, errores de validación por campo (`422`) y sincronización reactiva con `GoRouter`.
* **Repositories (`data/`):** Interfaces desacopladas (`AuthRepository`, `ProfileRepository`) e implementaciones HTTP (`ApiAuthRepository`, `ApiProfileRepository`) que encapsulan reglas de negocio y transformación de modelos.
* **Core & Shared Services (`core/`, `shared/`):** Cliente `Dio` con interceptor Bearer automático, normalización inteligente de URLs multimedia (`localhost` → `10.0.2.2` en emulador Android), almacenamiento seguro de credenciales (`TokenStorage`) y codificador local de `Geohash`.

*(El diagrama visual completo de la arquitectura **Cliente ↔ Servidor** se encuentra documentado en el repositorio del backend: `kairos-backend/README.md` y `kairos-backend/docs/arquitectura-cliente-servidor.svg`).*

---

## 3. Paquetes Instalados (`pubspec.yaml`)

### Dependencias Principales (`dependencies`)
| Paquete | Versión | Rol en la Aplicación |
| :--- | :--- | :--- |
| `flutter` / `dart` | SDK `^3.14.0` | Framework UI multiplataforma |
| `material_ui` | `^1.1.0` (`1.14.0`) | Librería oficial desacoplada de componentes Material Design 3 |
| `flutter_riverpod` | `^3.5.0` | Gestión de estado reactivo (`Notifier`, `ProviderScope`) e inyección de dependencias |
| `go_router` | `^18.2.1` | Navegación declarativa con guardias reactivas de sesión y completitud de perfil |
| `dio` | `^5.12.0` | Cliente HTTP REST, interceptores Bearer y envío `MultipartFile` con `DioMediaType` |
| `flutter_secure_storage` | `^11.2.0` | Persistencia cifrada del token Sanctum en Keychain / Keystore / Windows |
| `image_picker` | `^1.2.4` | Selección y captura optimizada de foto principal desde galería o cámara |
| `cupertino_icons` | `^1.0.8` | Iconografía complementaria iOS |

### Desarrollo y Pruebas (`dev_dependencies`)
| Paquete | Versión | Rol |
| :--- | :--- | :--- |
| `flutter_test` | SDK | Pruebas unitarias y pruebas completas de flujo UI / Widget |
| `flutter_lints` | `^6.0.0` | Reglas estrictas de análisis estático en `analysis_options.yaml` |

*(Paquetes previstos para las siguientes fases: `camera` y `google_mlkit_face_detection` en Fase 2; `geolocator` y cliente WebSocket compatible con Laravel Reverb en Fase 3/4).*

---

## 4. Estructura Trabajada del Proyecto (`lib/` y `test/`)

```text
kairos-mobile/
├── docs/
│   └── resultados_encuesta.xlsx                    # Estudio exploratorio base del MVP
├── lib/
│   ├── main.dart                                   # Punto de entrada con ProviderScope, SystemUiOverlayStyle y MaterialApp.router
│   ├── core/
│   │   ├── config/
│   │   │   └── api_config.dart                     # Base URL dinámica (--dart-define, 10.0.2.2 en Android) y resolveMediaUrl()
│   │   ├── network/
│   │   │   ├── api_exception.dart                  # Mapeo de errores Dio y errores por campo 422 de Laravel
│   │   │   └── dio_provider.dart                   # Instancia Dio con interceptor Authorization: Bearer <token>
│   │   ├── router/
│   │   │   └── app_router.dart                     # GoRouter reactivo (/splash, /login, /register, /profile/setup, /profile/edit, /home)
│   │   ├── theme/
│   │   │   └── kairos_theme.dart                   # Sistema de diseño oscuro profundo + degradado estilo Instagram + acentos neón
│   │   └── utils/
│   │       └── geohash_encoder.dart                # Conversión local de coordenadas GPS a zona difusa (precisión configurable)
│   ├── shared/
│   │   ├── models/
│   │   │   └── kairos_user.dart                    # Modelos inmutables KairosUser, KairosIntent y SocialLinks
│   │   ├── services/
│   │   │   └── secure_token_storage.dart           # Interfaz TokenStorage + FlutterSecureTokenStorage + InMemoryTokenStorage
│   │   └── widgets/
│   │       ├── kairos_ambient_scaffold.dart        # Lienzo oscuro con auroras radiales y malla vectorial de profundidad
│   │       ├── kairos_avatar.dart                  # Avatar con anillo Instagram/Verificado, headers Accept: image/* y fallback seguro
│   │       ├── kairos_primary_button.dart          # CTA en degradado púrpura-magenta-naranja con halo luminoso y estado de carga
│   │       ├── kairos_surface_card.dart            # Tarjetas elevadas translúcidas con bordes de cristal
│   │       └── kairos_vector_illustrations.dart    # Ilustraciones vectoriales CustomPainter (Hero Constellation & Mini Radar)
│   └── features/
│       ├── auth/
│       │   ├── data/
│       │   │   └── auth_repository.dart            # Contrato e implementación REST de login, registro, /auth/me y logout
│       │   └── presentation/
│       │       ├── viewmodels/
│       │       │   └── auth_viewmodel.dart         # Estado global de sesión, restauración automática y manejo de errores
│       │       └── views/
│       │           ├── splash_screen.dart          # Pantalla inicial animada durante restauración de sesión
│       │           ├── login_screen.dart           # Inicio de sesión con escena vectorial Hero del MVP
│       │           └── register_screen.dart        # Registro guiado (Paso 1 de 2) con barra de progreso estilo Stories
│       └── profile/
│           ├── data/
│           │   └── profile_repository.dart         # Actualización de perfil (PUT /profile) y subida de avatar (POST /profile/avatar)
│           └── presentation/
│               ├── viewmodels/
│               │   └── profile_viewmodel.dart      # Guardado de perfil/avatar y actualización reactiva del usuario autenticado
│               └── views/
│                   ├── profile_setup_screen.dart   # Onboarding (Paso 2 de 2) y edición de foto, bio, intención, intereses y redes
│                   └── home_shell_screen.dart      # Panel principal con tarjeta Hero, radar de Modo Activo bloqueado y progreso 1:1
└── test/
    └── widget_test.dart                            # Tests unitarios (Geohash, URLs multimedia, KairosAvatar) y flujo E2E de Fase 1
```

---

## 5. Sistema Visual UI/UX Implementado

* **Profundidad Oscura Inmersiva:** Inspirada en aplicaciones sociales y educativas modernas (*Instagram, TikTok, YouTube, Platzi*), con capas diferenciadas (`#070913` → `#111629` → `#171E36` → `#1D2542`).
* **Identidad Cromática Conectada al MVP:**
  * **Degradado Principal (*Instagram Sunset*):** `#833AB4` → `#E1306C` → `#F77737` → `#FCAF45` para transmitir energía social, cercanía y el "momento oportuno".
  * **Esmeralda Neón (`#10E896`):** Reservado para perfiles con validación facial **1:1** y garantías de privacidad.
  * **Cian Pulso (`#00E5FF`):** Asociado al radar de proximidad por zona difusa (`Geohash`).
* **Vectores Nativos (`CustomPainter`):** Escenas vectoriales de resolución infinita (`KairosConnectionHeroArt` y `KairosRadarBadgeVector`) sin peso de imágenes rasterizadas.

---

## 6. Plan de Acción del MVP en Mobile (Por Fases)

### ✅ Fase 1 — Base, Autenticación, Perfil Inicial y Sistema UI/UX *(Completada y Verificada)*
- [x] Instalación de paquetes base (`flutter_riverpod`, `go_router`, `dio`, `flutter_secure_storage`, `image_picker`).
- [x] Estructura `MVVM + Repository` (*feature-first*), interceptor Bearer Token, almacenamiento seguro y `GeohashEncoder`.
- [x] Pantallas de `Splash`, `Login` (con arte vectorial Hero), `Registro`, `Configuración/Edición de Perfil` (con *Bottom Sheet* de cámara/galería, intenciones, intereses y redes privadas) y `Home` (con bloqueo preventivo del Modo Activo).
- [x] Carga robusta de imágenes en `KairosAvatar` con resolución automática de host local y encabezados explícitos.
- [x] Validación con `flutter analyze` (`0` problemas) y `flutter test` (`4/4` tests aprobados).

### ⏳ Fase 2 — Puerta de Confianza (Verificación Facial 1:1 + *Liveness*)
- [ ] Integrar `camera` y `google_mlkit_face_detection` en `features/verification/`.
- [ ] Construir pantalla guiada de cámara frontal con reto de **prueba de vida (*liveness*)** en tiempo real (parpadeo / giro de cabeza).
- [ ] Ejecutar comparación facial **1:1** contra la foto principal del perfil, descartando de inmediato la selfie temporal en memoria y marcando `isVerified = true` vía `POST /api/verify`.
- [ ] Desbloquear reactivamente el interruptor de **Modo Activo** al obtener la insignia verificada (y re-exigir verificación si cambia su foto principal).

### ⏳ Fase 3 — Modo Activo con Ubicación Difusa (`Geohash` + `TTL` + Tiempo Real)
- [ ] Implementar `LocationService` solicitando permiso únicamente en primer plano (`whileInUse`) y transformando el GPS localmente con `GeohashEncoder` dentro de `ActiveModeRepository`.
- [ ] Construir `features/active_mode/`: selector de duración (`1h` / `2h`) y contexto, temporizador regresivo `TTL`, botón *"Ocultarme en 1 toque"* y tarjetas en vivo de personas verificadas en la misma zona conectadas a **Laravel Reverb**.
- [ ] Cancelación automática de sockets, timers y streams mediante `ref.onDispose`.

### ⏳ Fase 4 — Solicitudes con Rompehielos, Doble Consentimiento y Chat
- [ ] Construir `features/connections/`: vista de detalle de perfil cercano con sugerencias de **rompehielos rápidos contextuales** basados en intereses compartidos, bandeja de solicitudes recibidas/enviadas y acciones de aceptar, rechazar, bloquear y reportar.
- [ ] Construir `features/chat/`: mensajería en tiempo real post-match conectada a canales privados de **Laravel Reverb** y botón explícito **"Compartir mi Instagram / WhatsApp"** bajo consentimiento.

---

## 7. Ejecución y Pruebas

```bash
# Obtener dependencias
flutter pub get

# Ejecutar la app (en Android usa automáticamente http://10.0.2.2:8000/api;
# para un dispositivo físico en red local puedes definir la IP de tu PC):
flutter run --dart-define=API_BASE_URL=http://192.168.1.50:8000/api

# Verificar análisis estático y pruebas automatizadas
flutter analyze
flutter test
```
