//+--------------------------------------------------------------------------------+
//|                                           Price Break Alert.mq4                |
//|                                    Copyright 2025, Meghana Holemadlu Murthy    |
//|                                                                                |
//+--------------------------------------------------------------------------------+
#property copyright "Copyright 2025, Meghana Holemadlu Murthy"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "When price closes above/below the user entered price, this indicator sends a notification"

#property strict
#property indicator_chart_window
#property indicator_buffers 0

enum AlertDirection
{
	Alert_CloseAbove = 0,
	Alert_CloseBelow = 1
};

input double			AlertPrice = 0.0;                 // Price level to watch
input AlertDirection	Direction = Alert_CloseAbove;     // When to notify
input bool				DrawLine = true;                  // Draw a horizontal line at the price
input color				LineColor = clrOrange;
input ENUM_LINE_STYLE	LineStyle = STYLE_DASH;
input int				LineWidth = 1;
input bool				AlsoAlertOnPC = true;             // Also use on-screen Alert (fallback if push is not configured)

string g_lineName;
datetime g_lastBarTime = 0;

int OnInit()
{
	if(AlertPrice <= 0.0)
	{
		Print("Price Alert: Please set a valid AlertPrice (> 0).");
		return(INIT_PARAMETERS_INCORRECT);
	}

	g_lineName = "PriceAlertLine_" + Symbol() + "_" + IntegerToString(Period()) + "_" + IntegerToString((int)MathRound(AlertPrice * 100000));

	if(DrawLine)
	{
		if(ObjectFind(0, g_lineName) == -1)
			ObjectCreate(0, g_lineName, OBJ_HLINE, 0, 0, AlertPrice);

		ObjectSetDouble(0, g_lineName, OBJPROP_PRICE, AlertPrice);
		ObjectSetInteger(0, g_lineName, OBJPROP_COLOR, LineColor);
		ObjectSetInteger(0, g_lineName, OBJPROP_STYLE, LineStyle);
		ObjectSetInteger(0, g_lineName, OBJPROP_WIDTH, LineWidth);
	}

	return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
	// Keep the line on chart by default. Delete if you prefer:
	// if(DrawLine) ObjectDelete(0, g_lineName);
}

string TimeframeToString(int p)
{
	switch(p)
	{
		case PERIOD_M1:  return "M1";
		case PERIOD_M5:  return "M5";
		case PERIOD_M15: return "M15";
		case PERIOD_M30: return "M30";
		case PERIOD_H1:  return "H1";
		case PERIOD_H4:  return "H4";
		case PERIOD_D1:  return "D1";
		case PERIOD_W1:  return "W1";
		case PERIOD_MN1: return "MN1";
		default:         return IntegerToString(p);
	}
}

int SignRelative(double value, double ref)
{
	if(value > ref) return 1;
	if(value < ref) return -1;
	return 0;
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
	if(rates_total < 3)
		return(0);

	// Trigger only once per newly closed bar
	if(g_lastBarTime != time[0])
	{
		// Bar at index 1 just closed; compare it and the previous closed bar (index 2)
		int sidePrev = SignRelative(close[2], AlertPrice);
		int sideCurr = SignRelative(close[1], AlertPrice);

		bool crossedUp = (sidePrev <= 0 && sideCurr > 0);   // moved to above at close
		bool crossedDn = (sidePrev >= 0 && sideCurr < 0);   // moved to below at close

		if((Direction == Alert_CloseAbove && crossedUp) ||
		   (Direction == Alert_CloseBelow && crossedDn))
		{
			string msg = Symbol() + " " + TimeframeToString(Period()) + ": candle " +
				(Direction == Alert_CloseAbove ? "closed ABOVE " : "closed BELOW ") +
				DoubleToString(AlertPrice, _Digits) +
				" (close=" + DoubleToString(close[1], _Digits) + ", " +
				TimeToString(time[1], TIME_DATE|TIME_MINUTES) + ")";

			bool sent = SendNotification(msg);
			if(AlsoAlertOnPC || !sent)
				Alert(msg);
		}

		g_lastBarTime = time[0];
	}
	return(rates_total);
}