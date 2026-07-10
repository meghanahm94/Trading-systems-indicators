//+-------------------------------------------------------------------------------------------------------+
//|                                                GetWeeklyAndYesterdayClose.mq4                         |
//|                                      Copyright 2025, Meghana Holemadlu Murthy                         |
//|                      Collect D1(yesterday) & W1(last completed) closes to CSV                         |
//+-------------------------------------------------------------------------------------------------------+
#property copyright "Copyright 2025, Meghana Holemadlu Murthy"
#property link      "https://www.mql5.com"
#property version   "1.01"
#property description "Collect last completed Yesterday(D1) & Weekly(W1) close into a CSV file."

#property strict

input string SymbolsList = "XAUUSDp,AUDCHFp,AUDCADp,AUDJPYp,AUDUSDp,CADCHFp,CADJPYp,CHFJPYp,EURAUDp,EURCADp,EURCHFp,EURJPYp,EURNZDp,EURUSDp,GBPAUDp,GBPCADp,GBPCHFp,GBPJPYp,GBPNZDp,GBPUSDp,NZDCADp,NZDCHFp,NZDJPYp,NZDUSDp,USDCADp,USDCHFp,USDJPYp";

input bool   IncludeHeader   = true;
input int    MaxWaitMs       = 8000;   // how long to wait per TF to load history
input int    PollEveryMs     = 200;    // how often to check for new bars

int OnInit(){ return(INIT_SUCCEEDED); }
void OnDeinit(const int reason){}

void OnStart()
{
   string filename = "CloseReport_" + TimeToString(TimeCurrent(), TIME_DATE | TIME_MINUTES);
   StringReplace(filename, ":", "-");
   filename += ".csv";

   int fh = FileOpen(filename, FILE_CSV | FILE_WRITE | FILE_ANSI, ',');
   if (fh == INVALID_HANDLE)
   {
      Print("ERROR: Could not open file: ", GetLastError());
      return;
   }

   if (IncludeHeader)
      FileWrite(fh, "Symbol","WeekStartingDate","YesterdayDate","WeeklyClose","YesterdayClose","Note");

   string symArr[];
   int cnt = StringSplit(SymbolsList, ',', symArr);
   if (cnt <= 0) { Print("No symbols parsed."); FileClose(fh); return; }

   for (int i=0; i<cnt; i++)
   {
      string sym = symArr[i];
      sym = StringTrimLeft(sym);
      sym = StringTrimRight(sym);
      if (sym == "") continue;

      // Ensure symbol is available
      if (!SymbolSelect(sym, true))
      {
         string noteSel = "SymbolSelect failed";
         Print("WARN: ", sym, " -> ", noteSel);
         FileWrite(fh, sym,"N/A","N/A","N/A","N/A", noteSel);
         continue;
      }

      // Force & wait for history
      bool haveD1 = EnsureHistory(sym, PERIOD_D1, 2, MaxWaitMs, PollEveryMs);
      bool haveW1 = EnsureHistory(sym, PERIOD_W1, 2, MaxWaitMs, PollEveryMs);

      int digits = (int)MarketInfo(sym, MODE_DIGITS);

      double yClose = EMPTY_VALUE;
      datetime yTime = 0;
      if (haveD1 && iBars(sym, PERIOD_D1) > 1)
      {
         yClose = iClose(sym, PERIOD_D1, 1);
         yTime  = iTime(sym,  PERIOD_D1, 1);
      }

      double wClose = EMPTY_VALUE;
      datetime wTime = 0;
      if (haveW1 && iBars(sym, PERIOD_W1) > 1)
      {
         wClose = iClose(sym, PERIOD_W1, 1);
         wTime  = iTime(sym,  PERIOD_W1, 1);
      }

      string yCloseStr = (yClose != EMPTY_VALUE) ? DoubleToString(yClose, digits) : "N/A";
      string yDateStr  = (yTime  > 0)            ? TimeToString(yTime, TIME_DATE) : "N/A";
      string wCloseStr = (wClose != EMPTY_VALUE) ? DoubleToString(wClose, digits) : "N/A";
      string wDateStr  = (wTime  > 0)            ? TimeToString(wTime, TIME_DATE) : "N/A";

      string note = "";
      if (yClose == EMPTY_VALUE) note = note + (note=="" ? "" : "; ") + "No D1 history";
      if (wClose == EMPTY_VALUE) note = note + (note=="" ? "" : "; ") + "No W1 history";

      // ✅ Desired order:
      // Symbol, WeekStartingDate, YesterdayDate, WeeklyClose, YesterdayClose, Note
      FileWrite(fh, sym, wDateStr, yDateStr, wCloseStr, yCloseStr, (note=="" ? "OK" : note));
   }

   FileClose(fh);
   Print("✅ Done. CSV saved to MQL4\\Files\\", filename);
}

//--- Helper: wait for enough history to load
bool EnsureHistory(string sym, int tf, int minBars, int maxWaitMs, int pollMs)
{
   double touch = iClose(sym, tf, 0);  // trigger request
   int waited = 0;
   while (iBars(sym, tf) < minBars && waited < maxWaitMs)
   {
      RefreshRates();
      Sleep(pollMs);
      waited += pollMs;
   }
   return (iBars(sym, tf) >= minBars);
}