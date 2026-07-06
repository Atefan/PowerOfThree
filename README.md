# PowerOfThree

An automated MetaTrader 5 Expert Advisor implementing a session-based breakout strategy (in the spirit of the "Power of Three" / opening-range concept used in ICT-style trading): it analyzes an early trading session's price range, infers a directional bias from where price moved relative to that range, and places a single risk-sized trade per day with an automatic stop-loss and take-profit.

## Strategy

1. **Session range (00:00-05:00 NY time by default, configurable):** on the 5-minute timeframe, the EA reads the high, low, and opening price of this window.
2. **Bias:** compares how far price traveled from the session open toward the low versus toward the high. If the move toward the low was larger, it treats the bias as bullish (expecting a reversal upward); otherwise bearish.
3. **Entry (09:30 NY by default, configurable):** if no position is currently open, it opens a market order in the biased direction.
4. **Position sizing:** lot size is calculated from a target risk percentage of account balance and a fixed stop-loss distance in points, automatically stepping the risk percentage down if the required margin would exceed the account balance.
5. **Exit (12:30 NY by default, configurable):** any open position is closed automatically.

All session times, stop-loss/take-profit distances, and risk percentage are exposed as EA inputs, configurable per-symbol from the MetaTrader 5 strategy properties panel.

## Files

| File | Purpose |
|---|---|
| `PowerOfThree.mq5` | Main Expert Advisor - entry/exit logic and the OnInit/OnTick/OnTradeTransaction event handlers |
| `Permissions.mqh` | Checks whether trading is currently allowed (terminal, program, symbol session, account, and broker restrictions) |
| `datetime_ops.mqh` | Time-window helpers - session time construction, NY-time conversion, tolerant time comparison |
| `OrderCalculator.mqh` | Risk-based lot sizing, margin/exposure calculation, and stop-loss/take-profit price calculation |
| `Helpers.mqh` | Shared utility functions used across the author's Expert Advisors |

## Requirements

- MetaTrader 5
- Compile `PowerOfThree.mq5` in MetaEditor (F7) to generate the `.ex5` file needed to attach it to a chart. Compiled binaries aren't checked into this repo - build from source.

## Disclaimer

This is a personal/educational project demonstrating algorithmic trading concepts (session analysis, risk-based position sizing, automated order management around a rules-based strategy) - it is not financial advice, and it has not been extensively backtested or validated for live trading. Anyone using it should backtest thoroughly and run on a demo account first.
