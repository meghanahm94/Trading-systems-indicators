//+-----------------------------------------------------------------------------+
//|                                           EMA Crossover Alert.mq4 		     |
//|                                  Copyright 2025, Meghana Holemadlu Murthy   |
//|                                             https://www.mql5.com   		     |
//+-----------------------------------------------------------------------------+
#property copyright "Copyright 2025, Meghana Holemadlu Murthy"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "When 2 Moving Averages crossover, this indicator will alert once per crossover and marks the crossover point with down or up arrow."

#property strict
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_color1 Lime
#property indicator_color2 Red

input int    FastMAPeriod      = 5;
input int    SlowMAPeriod      = 13;
input int    FastMAType        = MODE_EMA;
input int    SlowMAType        = MODE_EMA;
input int    AppliedPrice      = PRICE_CLOSE;

input bool   SignalOnBarClose  = true;
input bool   EnablePopupAlert  = false;
input bool   EnableSoundAlert  = false;
input bool   EnablePushAlert   = true;
input bool   EnableEmailAlert  = false;

input int    ArrowCodeBuy      = 233;
input int    ArrowCodeSell     = 234;
input color  ArrowColorBuy     = Lime;
input color  ArrowColorSell    = Red;
input int    ArrowSize         = 2;

// Fixed vertical distance in pixels from the candle's high/low
input int    ArrowOffsetPixels = 25;

input int    MaxBarsToProcess  = 3000;

double BuySignalBuffer[];
double SellSignalBuffer[];

datetime lastBuyAlertBarTime = 0;
datetime lastSellAlertBarTime = 0;

int OnInit()
{
   SetIndexBuffer(0, BuySignalBuffer);
   SetIndexStyle(0, DRAW_ARROW, STYLE_SOLID, ArrowSize, ArrowColorBuy);
   SetIndexArrow(0, ArrowCodeBuy);
   SetIndexLabel(0, "Buy Cross");
   SetIndexEmptyValue(0, EMPTY_VALUE);

   SetIndexBuffer(1, SellSignalBuffer);
   SetIndexStyle(1, DRAW_ARROW, STYLE_SOLID, ArrowSize, ArrowColorSell);
   SetIndexArrow(1, ArrowCodeSell);
   SetIndexLabel(1, "Sell Cross");
   SetIndexEmptyValue(1, EMPTY_VALUE);

   IndicatorShortName(StringFormat("EMA CrossOver (%d/%d)", FastMAPeriod, SlowMAPeriod));
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   int barsToCalc = MathMin(rates_total, MaxBarsToProcess);
   if (barsToCalc < MathMax(FastMAPeriod, SlowMAPeriod) + 2) return(prev_calculated);

   // Compute price-per-pixel for the main chart window (0)
   long chartHeightPx = ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   double priceMin    = WindowPriceMin(0);
   double priceMax    = WindowPriceMax(0);

   double pricePerPixel = 0.0;
   if (chartHeightPx > 0 && priceMax > priceMin)
      pricePerPixel = (priceMax - priceMin) / (double)chartHeightPx;

   double offsetPrice = ArrowOffsetPixels * pricePerPixel;

   // Clear all arrows first
   for (int i = 0; i < barsToCalc; i++)
   {
      BuySignalBuffer[i]  = EMPTY_VALUE;
      SellSignalBuffer[i] = EMPTY_VALUE;
   }

   // Calculate EMAs and detect crosses
   for (int i = barsToCalc - 1; i >= 1; i--)
   {
      double fast     = iMA(NULL, 0, FastMAPeriod, 0, FastMAType, AppliedPrice, i);
      double slow     = iMA(NULL, 0, SlowMAPeriod, 0, SlowMAType, AppliedPrice, i);
      double fastPrev = iMA(NULL, 0, FastMAPeriod, 0, FastMAType, AppliedPrice, i + 1);
      double slowPrev = iMA(NULL, 0, SlowMAPeriod, 0, SlowMAType, AppliedPrice, i + 1);

      bool crossUp   = (fast > slow) && (fastPrev <= slowPrev);
      bool crossDown = (fast < slow) && (fastPrev >= slowPrev);

      if (crossUp && offsetPrice > 0.0)
         BuySignalBuffer[i]  = low[i]  - offsetPrice;
      else if (crossUp)
         BuySignalBuffer[i]  = low[i]; // fallback if offset can't be computed

      if (crossDown && offsetPrice > 0.0)
         SellSignalBuffer[i] = high[i] + offsetPrice;
      else if (crossDown)
         SellSignalBuffer[i] = high[i]; // fallback if offset can't be computed
   }

   // Alerts (only on completed bars)
   if (barsToCalc >= 2)
   {
      double fast     = iMA(NULL, 0, FastMAPeriod, 0, FastMAType, AppliedPrice, 1);
      double slow     = iMA(NULL, 0, SlowMAPeriod, 0, SlowMAType, AppliedPrice, 1);
      double fastPrev = iMA(NULL, 0, FastMAPeriod, 0, FastMAType, AppliedPrice, 2);
      double slowPrev = iMA(NULL, 0, SlowMAPeriod, 0, SlowMAType, AppliedPrice, 2);

      bool crossUpNow   = (fast > slow) && (fastPrev <= slowPrev);
      bool crossDownNow = (fast < slow) && (fastPrev >= slowPrev);

      if (crossUpNow && time[1] != lastBuyAlertBarTime)
      {
         SendAllAlerts("BUY", FastMAPeriod, SlowMAPeriod);
         lastBuyAlertBarTime = time[1];
      }
      if (crossDownNow && time[1] != lastSellAlertBarTime)
      {
         SendAllAlerts("SELL", FastMAPeriod, SlowMAPeriod);
         lastSellAlertBarTime = time[1];
      }
   }

   return(rates_total);
}

void SendAllAlerts(string direction, int fastP, int slowP)
{
   string msg = StringFormat("[%s %s] EMA Cross %s (%d/%d)",
                             Symbol(),
                             EnumToString((ENUM_TIMEFRAMES)Period()),
                             direction,
                             fastP, slowP);

   if (EnablePopupAlert) Alert(msg);
   if (EnableSoundAlert) PlaySound("alert.wav");
   if (EnablePushAlert)  SendNotification(msg);
   if (EnableEmailAlert) SendMail("MT4 EMA Cross", msg);
}

void OnDeinit(const int reason) {}