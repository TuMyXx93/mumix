# Math Precision Skill

**Focus**: Strict number formatting, floating-point error prevention, and robust parsing.

## Rules
1. **Safe Parsing & Regional Tolerance**: ALWAYS use `NumberSanitizer.tryParse(value)` when reading from user inputs. Tolerates both dot (`.`) and comma (`,`) decimal separators to prevent crashes and UI blocks on Latin American/Spanish keyboards. NEVER use `double.parse()` directly.
2. **Floating-Point Handling**: Standard `double` arithmetic can yield `0.30000000000000004`. Apply `NumberSanitizer.roundCommercial(value)` for intermediate/final calculations and display using `CurrencyFormatter.format(value, symbol: symbol)` for O(1) cached formatting.
3. **Advanced Formulas**: 
   - *Markup*: `Cost + (Cost * % / 100)`
   - *Gross Margin*: `Cost / (1 - (% / 100))`
   - *Cascading Discounts*: Apply percentages sequentially to the *current/subtotal* price, not additively to the original price.
4. **Validation Rules**: Prevent negative numbers for prices/costs. Prevent margins or percentage discounts >= 100% when mathematically invalid.

