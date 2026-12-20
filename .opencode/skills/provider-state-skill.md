# Provider State & Persistence Skill

**Focus**: Performance, UI jank prevention, and predictable state persistence.

## Rules
1. **Rebuild Optimization**: NEVER use `context.watch()` or `Provider.of(context)` at the root `build` method of a large screen unless necessary. Use `Selector<T, R>` or `Consumer<T>` to wrap *only* the specific widgets that need to react to state changes.
2. **Event Dispatching**: Use `context.read<T>()` strictly for dispatching events from buttons/callbacks (e.g., `onPressed: () => context.read<Provider>().calculate()`).
3. **No `setState` for Logic**: Business logic, math variables, and view state must be managed inside the `ChangeNotifier`. Avoid `setState` in `StatefulWidget`s unless dealing with strictly UI-only ephemeral state (like an animation controller or local field validation error display).
4. **Persistence (`shared_preferences`)**:
   - Persistent user inputs and preferences (discounts, sales price, settings, `ThemeMode`) are saved via `SharedPreferences` inside their respective providers using `static const String` keys.
   - `CalculatorProvider` is intentionally session-only (no `SharedPreferences` persistence).
   - On screen re-entry (`initState` + `addPostFrameCallback` guarded by `mounted`), restore values from the provider seamlessly.
