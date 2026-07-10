# Algorithmic Trading Systems — Indicator & Alert Research

A collection of MQL4 indicators and signal generators built to study autonomous decision-making in financial markets. This project explores how rule-based systems identify patterns, generate trading signals, and execute decisions without human intervention — with an emphasis on understanding failure modes when systems encounter market conditions outside their training distribution.

## Context

Since Aug 2023, I've been independently designing, coding, and backtesting rule-based trading agents to understand how autonomous systems fail in practice. These indicators are building blocks of that research — they formalize market patterns into rules and generate alerts when conditions are met. This work has been humbling: strategies that look robust across years of backtested data fail predictably when market regimes shift. That experience of backtest overfitting, distributional mismatch, and the necessity of hard constraints (circuit breakers, position limits) over learned rules has become the foundation of my interest in AI safety research on agent reliability and oversight.

## Indicators

### Pattern & Structure Detection

- **PriceBreakAlert.mq4** — Detects price breaks above/below key levels; foundational logic for identifying breakout entry points
- **Semafor__123_Triangles.mq4** — Identifies triangle/consolidation patterns; tests early-exit or confirmation logic
- **DrawVerticalTimingLines.mq4** — Marks key timing points (session opens, prior closes, structural zones); supports multi-timeframe confluence
- **HTF_HighLow_MWD.mq4** — Pulls higher-timeframe highs/lows into lower-timeframe charts; studies order blocks and liquidity levels across timeframes
- **IPDA_20-40-60_HighLow.mq4** — Calculates high/low levels over multiple periods; tests sensitivity to lookback period and regime changes

### Signal Generation & Alerts

- **EMA_CrossOver_Alerts.mq4** — Triggers alerts on EMA crossovers; a simple, rule-based signal generator
- **EMA_Close_Notifier.mq4** — Notifies when close moves relative to EMA; explores threshold-based decision triggers
- **GetWeeklyAndYdayClose.mq4** — Fetches prior session closes for multi-timeframe confluence checks

## What These Files Are

These are **research artifacts**, not production-ready strategies. They were built to:
- Test whether specific patterns (breakouts, crossovers, structural zones) can be formalized into repeatable rules
- Explore multi-timeframe confluence — the idea that signals are stronger when multiple timeframes align
- Generate audit trails of decisions for post-analysis

## What They're Not

- **Profitable strategies** — the collection does not include the EA files that execute these signals with position sizing, risk management, or capital allocation
- **Backtested recommendations** — these indicators identify patterns but do not include live performance data or walk-forward validation
- **Finished products** — each is exploratory code, useful for understanding pattern detection logic but not as-is deployable

## Key Learnings (Reflected in Design Choices)

1. **Backtest overfitting is real** — optimizing a pattern to historical data reliably makes future performance worse. These indicators are intentionally generic (e.g., EMA periods not data-snooped) to resist that trap, though they still fail.

2. **Distributional shift breaks assumptions** — market regimes (volatility regime, session structure, correlation breakdowns) change. Multi-timeframe confluence (`HTF_HighLow`, `GetWeeklyAndYdayClose`) was an attempt to detect regime robustness, with limited success.

3. **Rules beat optimization** — the only reliable risk controls are hard constraints (max drawdown circuit breaker, position-size cap, account whitelisting) that the system cannot optimize away from, not anything the strategy "learned."

These observations informed my interest in AI safety: autonomous agents face identical challenges — learned policies that overfit to training data, brittle assumptions, and the necessity of non-negotiable oversight mechanisms to prevent catastrophic failure.

## Code Style

- Written in MQL4 for MetaTrader 4 compatibility
- Designed for manual inspection and audit, not obfuscation
- Intentionally readable; prioritizes clarity over conciseness

## Usage

Load individual `.mq4` files into MetaTrader 4 (Indicators folder or Scripts folder as appropriate) for testing on historical or live data. These are study tools, not approved for live trading without significant additional work (position sizing, capital allocation, risk constraints, walk-forward validation).

## Future Work

A 3-month research fellowship would enable:
- Rigorous evaluation of which oversight mechanisms (hard stops, anomaly detection, regime-change triggers) remain effective even when agents attempt to optimize around them
- Testing these indicators' failure modes in a structured way — identifying exactly what market condition breaks each one
- Generalizing the lessons to broader agent reliability and control questions

## Contact

meghana.hm94@gmail.com
