# MetaTrader Indicators & Alert Tools

A selection of the custom indicators and scripts I've written for MetaTrader 4 since 2025, for my own trading and for clients. Each one turns a manual chart routine into a rule the platform applies automatically: marking key price levels, spotting swing points, or sending a phone notification when a condition is met.

This is a sample. My other indicators and Expert Advisors were built for clients and are not public.

## Price levels and structure

| File | What it does |
|---|---|
| `HTF_HighLow_MWD.mq4` | Draws the highs and lows of the last N months, weeks and days on any lower-timeframe chart, with labels, so higher-timeframe levels stay visible while trading intraday |
| `IPDA_20-40-60_HighLow.mq4` | Marks the highest high and lowest low of the last 20, 40 and 60 trading days, the reference ranges used in ICT (Inner Circle Trader) analysis |
| `OpeningLine.mq4` | Draws a line at the opening price of a chosen hour each day, such as a session open |
| `VF_Peaks_NoTriangle.mq4` | Marks swing highs and lows at three sensitivities (fast, medium, slow) to show peak formations without chart clutter |
| `Semafor_123_Triangles.mq4` | The three-level swing-point indicator extended with 1-2-3 pattern triangles, projection rays and alerts |

## Alerts

| File | What it does |
|---|---|
| `EMA_CrossOver_Alerts.mq4` | Alerts once per crossover of two moving averages and marks the crossover on the chart |
| `EMA_Close_Notifier.mq4` | Sends a mobile notification when a candle closes above or below the 13-period EMA |
| `PriceBreakAlert.mq4` | Sends a notification when price closes beyond a level the user enters |

## Scripts

| File | What it does |
|---|---|
| `GetWeeklyAndYdayClose.mq4` | Exports the last completed daily and weekly close for each symbol to a CSV file for analysis in Python or Excel |
| `DrawVerticalTimingLines.mq4` | Draws vertical lines at up to 12 specified times on a chosen date, for studying price behaviour around fixed times |

## Credit

`Semafor_123_Triangles.mq4` and `VF_Peaks_NoTriangle.mq4` build on the public three-level ZigZag "Semafor" indicator (FXi3). I rewrote and extended it: one version adds triangle patterns, rays and alerts, and the other strips it down to the peak logic. I have also converted it to MQL5 for MetaTrader 5. All other files are my own work.

## Using them

Copy a file into MetaTrader 4's `MQL4/Indicators` folder (or `MQL4/Scripts` for the two scripts), compile it in MetaEditor, and attach it to a chart. These are analysis tools, not trading advice.

---
Meghana Holemadlu Murthy · [LinkedIn](https://www.linkedin.com/in/meghanahm/)
