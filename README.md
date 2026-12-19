# Numix - Professional Math Suite

## Descripción
Numix es una suite matemática profesional y aplicación móvil desarrollada en Flutter. Proporciona un conjunto de herramientas esenciales para la gestión comercial, incluyendo calculadoras de precios, gestión de descuentos y sistema de inventario, operando bajo reglas estrictas de precisión matemática y una arquitectura escalable.

## Estado del Proyecto
- **Versión**: 1.0.0+1
- **Application ID**: `com.numix.app`
- **Arquitectura**: Domain-Driven Feature-First (DDD)
- **Gestión de Estado**: `provider`
- **Motor Matemático**: `math_expressions` + `NumberSanitizer` + `CurrencyFormatter`

## 🏗️ Arquitectura y Estructura (Feature-First)

Este proyecto se adhiere estrictamente a un diseño Domain-Driven adaptado para Flutter. El directorio `lib/` está estructurado así:

*   **`core/`**: Contiene utilidades de toda la aplicación, temas, constantes y formateadores (especialmente `CurrencyFormatter` con caché de alto rendimiento y `NumberSanitizer` para precisión decimal y tolerancia a separador regional coma/punto).
*   **`features/`**: Contiene los dominios de la aplicación:
    *   `calculator/`: Calculadora estándar con sanitización de tokens, manejo defensivo de errores y retroalimentación háptica.
    *   `discount_calculator/`: Cálculo de descuentos porcentuales, sucesivos y fijos con sincronización de moneda e impuestos.
    *   `sales_price_calculator/`: Cálculo de precios de venta mediante markup o margen sobre venta.
    *   `settings/`: Preferencias globales (símbolo de moneda, IVA por defecto, modo oscuro).
    *   `home/`: Panel principal y navegación adaptativa.
    *   `welcome/`: Pantalla de bienvenida con animación y transición de inicio.
    *   `product_inventory/`: Módulo placeholder en evolución para inventario.
    *   `sales_history/`: Módulo placeholder en evolución para historial comercial.

### UI Design System

La consistencia visual se gobierna desde tema global y reglas de diseño reutilizable:

*   Tema centralizado en `lib/core/themes/` (Material 3 light/dark).
*   Tokens visuales vía `Theme.of(context).colorScheme` y `textTheme`.
*   Sin colores hardcodeados para componentes de uso general.

## 🧠 Lógica y Reglas de Estado

*   **Widgets "Tontos"**: La interfaz gráfica solo muestra datos y dispara eventos. Toda la lógica matemática, parseo de strings y reglas de negocio residen dentro de los Providers o Servicios.
*   **Seguridad Matemática y L10N**: Los cálculos están respaldados por `NumberSanitizer` (tolerancia a `,` y `.`) y `math_expressions`. Se aplica redondeo comercial defensivo para prevenir derivas de punto flotante binario IEEE-754.
*   **Rendimiento**: Se exige el uso de `CurrencyFormatter` para evitar instanciaciones repetitivas de `NumberFormat`, y debouncers de 350ms en campos de texto para mantener 60/120 fps fluidos en dispositivos de bajos recursos.

## 🤖 Ecosistema de IA

Este repositorio se mantiene en colaboración con un ecosistema de Agentes de IA. Consulta `AGENTS.md` para ver las directrices operativas estrictas, los subagentes (`ui-ux-agent`, `qa-integration-agent`, `devops-agent`, `tech-writer-agent`, `play-store-architect-agent`) y las skills activas (`clean-architecture-skill`, `provider-state-skill`, `design-system-skill`, `math-precision-skill`, `devsecops-workflow-skill`, `git-ops-skill`) que imponen calidad de código, coherencia visual, integridad arquitectónica y flujo de versionado.

## Instalación y Desarrollo
1. Asegúrate de tener Flutter instalado (`sdk: flutter` con Flutter 3.27+ / Dart 3.7+).
2. Clona el repositorio y ejecuta `flutter pub get` para instalar dependencias.
3. Ejecuta `flutter run` para iniciar la aplicación.
4. Ejecuta `flutter test` para ejecutar el ciclo de pruebas unitarias y de widgets.

---
Desarrollado con ❤️ utilizando Flutter bajo el ecosistema de Agentes Numix.
