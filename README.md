# Numix - Professional Math Suite

## Descripción
Numix es una suite matemática profesional y aplicación móvil desarrollada en Flutter para cálculos comerciales (calculadora estándar, descuentos sucesivos y precios de venta con markup/margen), operando bajo aritmética decimal exacta y una arquitectura escalable.

## Estado del Proyecto
- **Versión**: 1.0.0+1
- **Application ID / Bundle ID**: `com.numix.app`
- **Stack**: Flutter `3.47.9` / Dart `^3.9.0` / `provider` / `shared_preferences` / `intl` / `flutter_localizations` (`es_CO`, `es`) / `math_expressions`
- **Motor Matemático**: `ExactDecimal` (`BigInt`) + `NumberSanitizer` + `CommercialNumberInputFormatter` + `CurrencyFormatter` (`es_CO`) + `math_expressions`
- **Arquitectura**: Domain-Driven Feature-First (`lib/features/` + `lib/core/`)

## Arquitectura y Estructura (Feature-First)

* **`lib/core/`**: Utilidades compartidas sin dependencias hacia `lib/features/`:
  * `config/feature_flags.dart`: Bandera `FeatureFlags.enableBetaModules` (por defecto `false`).
  * `providers/theme_provider.dart`: Gestión persistente de `ThemeMode` (`system`, `light`, `dark`) con migración de clave legada y rollback ante fallos de escritura.
  * `themes/app_theme.dart`: Tema Material 3 (`lightTheme` / `darkTheme`) con tokens de marca (`#0E7490`, `#083344`, `#22D3EE`).
  * `utils/`: `ExactDecimal`, `NumberSanitizer`, `CommercialNumberInputFormatter`, `CurrencyFormatter` (caché acotada `es_CO`), `Debouncer`.
  * `widgets/`: `CalculatorResultCard`, `CalculatorResultRow`, `CalculatorErrorCard`, `CurrencyInputField`, `FeaturePlaceholderScaffold`.
* **`lib/features/`**: Dominios aislados:
  * **Activos:** `calculator/`, `discount_calculator/`, `sales_price_calculator/`, `settings/`, `home/` (y `welcome/` conservado por compatibilidad sin espera artificial de arranque).
  * **Próximos módulos (roadmap, detrás de `FeatureFlags.enableBetaModules`):** `product_inventory/`, `sales_history/`.
* **`integration_test/`**: Smoke test end-to-end (`integration_test/app_test.dart`).

### UI Design System
* Material 3 con contraste estricto (`onPrimaryContainer` / `onErrorContainer`), cifras tabulares (`FontFeature.tabularFigures()`) y layouts adaptativos (móvil vertical, móvil horizontal compacto con `SafeArea` y tablet de 2 paneles/columnas).

## Lógica y Reglas de Estado
* **Widgets "tontos"**: La lógica financiera y validaciones viven en los providers.
* **Precisión comercial**: Redondeo exacto *half-up*, cuadre contable `savedAmount + subtotal == originalPrice`, tope comercial explícito y soporte para pegado COP/US (`$ 1.250.000,50`, `1,250,000.50`).
* **Rendimiento**: `Selector`/`Consumer` acotados, `CurrencyFormatter` con caché FIFO (`32`) y `Debouncer` de 350 ms.

## Ecosistema de IA
Consulta `AGENTS.md` para directrices operativas, agentes (`ui-ux-agent`, `qa-integration-agent`, `devops-agent`, `tech-writer-agent`, `play-store-architect-agent`) y skills activas (`clean-architecture-skill`, `provider-state-skill`, `design-system-skill`, `testing-qa-skill`, `math-precision-skill`, `git-ops-skill`, `devsecops-workflow-skill`).

## Instalación y Verificación
1. Instala Flutter `3.47.9` (Dart `^3.9.0`).
2. Ejecuta `flutter pub get`.
3. Ejecuta `flutter run` para iniciar la app.
4. Validación completa:
   * `dart format --output=none --set-exit-if-changed lib test integration_test`
   * `flutter analyze --fatal-infos --fatal-warnings`
   * `flutter test --coverage`
   * `flutter build apk --debug`
5. Smoke test E2E (requiere dispositivo/emulador conectado): `flutter test integration_test/app_test.dart`.
