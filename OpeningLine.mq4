//+------------------------------------------------------------------+
//|                                                  OpeningLine.mq4 |
//|                          Copyright 2025, Meghana Holemadlu Murthy |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Meghana Holemadlu Murthy"
#property link      ""
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots 0

input int   InpHour    = 7;             // Hour (0-23)
input color LineColor  = clrWhite;      // Line Color
input ENUM_LINE_STYLE LineStyle = STYLE_DASH; // Line Style
input int   LineWidth  = 1;             // Line Width

string objName = "__OpeningLine";

//+------------------------------------------------------------------+
int OnInit()
{
   if(InpHour < 0 || InpHour > 23)
   {
      Print("Error: InpHour must be between 0 and 23");
      return INIT_PARAMETERS_INCORRECT;
   }
   return INIT_SUCCEEDED;
}
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   ObjectDelete(0, objName);
}
//+------------------------------------------------------------------+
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
   if(rates_total < 2) return 0;

   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   dt.hour = 0;
   dt.min  = 0;
   dt.sec  = 0;
   datetime todayStart = StructToTime(dt);
   datetime startTime  = todayStart + InpHour * 3600;

   if(TimeCurrent() >= startTime)
   {
      for(int i = 0; i < rates_total; i++)
      {
         if(time[i] == startTime)
         {
            if(ObjectFind(0, objName) < 0)
               ObjectCreate(0, objName, OBJ_TREND, 0, startTime, open[i], startTime + 86400, open[i]);

            ObjectSetDouble(0, objName, OBJPROP_PRICE1, open[i]);
            ObjectSetDouble(0, objName, OBJPROP_PRICE2, open[i]);
            ObjectSetInteger(0, objName, OBJPROP_TIME1, startTime);
            ObjectSetInteger(0, objName, OBJPROP_TIME2, startTime + 86400);
            ObjectSetInteger(0, objName, OBJPROP_RAY_RIGHT, true);
            ObjectSetInteger(0, objName, OBJPROP_COLOR, LineColor);
            ObjectSetInteger(0, objName, OBJPROP_STYLE, LineStyle);
            ObjectSetInteger(0, objName, OBJPROP_WIDTH, LineWidth);
            break;
         }
      }
   }
   else
   {
      ObjectDelete(0, objName);
   }

   return(rates_total);
}
//+------------------------------------------------------------------+
