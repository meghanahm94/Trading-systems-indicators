//+------------------------------------------------------------------+
//| Based on the public 3-level ZigZag "Semafor" indicator (FXi3).   |
//| Modified and extended by Meghana Holemadlu Murthy, 2025.          |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
// 3 Semafor (VF PEAK Formation Logic Preserved, Triangles Removed)
//+------------------------------------------------------------------+
#property indicator_chart_window
#property indicator_buffers 6
#property indicator_color1  clrDodgerBlue
#property indicator_color2  clrRed
#property indicator_color3  clrGreen
#property indicator_color4  clrHotPink
#property indicator_color5  clrYellow
#property indicator_color6  clrYellow

//---- input parameters
input bool ShowSemaforsH = true; 
input bool ShowSemaforsN = true; 
input bool ShowSemaforsF = true; 

input int Period1 = 12; 
input int Period2 = 34;
input int Period3 = 234;

input int Width1 = 5;
input int Width2 = 5;
input int Width3 = 5;

input int BarsCount = 10000;

// Alerts (only semafor based)
input bool ShowAlert = false;

int Dev=1; 
int Stp=1;

int Symbol_1_Kod=158;
int Symbol_2_Kod=159;
int Symbol_3_Kod=82;

//---- buffers 
double FP_BuferUp[], FP_BuferDn[];
double NP_BuferUp[], NP_BuferDn[];
double HP_BuferUp[], HP_BuferDn[];

string symbol;
int Type1, Type2, Type3, key;

//+------------------------------------------------------------------+
int init()
{
   symbol = Symbol();
   key = 0;

   Type1 = ShowSemaforsH ? DRAW_ARROW : DRAW_NONE;
   Type2 = ShowSemaforsN ? DRAW_ARROW : DRAW_NONE;
   Type3 = ShowSemaforsF ? DRAW_ARROW : DRAW_NONE;

   SetIndexBuffer(0,HP_BuferUp);
   SetIndexStyle(0,Type1,EMPTY,Width3);
   SetIndexArrow(0,Symbol_3_Kod);
   SetIndexEmptyValue(0,0);
   SetIndexLabel(0,"SlowUp");

   SetIndexBuffer(1,HP_BuferDn);
   SetIndexStyle(1,Type1,EMPTY,Width3);
   SetIndexArrow(1,Symbol_3_Kod);
   SetIndexEmptyValue(1,0);
   SetIndexLabel(1,"SlowDn");

   SetIndexBuffer(2,NP_BuferUp);
   SetIndexStyle(2,Type2,EMPTY,Width2);
   SetIndexArrow(2,Symbol_2_Kod);
   SetIndexEmptyValue(2,0);
   SetIndexLabel(2,"MiddleUp");

   SetIndexBuffer(3,NP_BuferDn);
   SetIndexStyle(3,Type2,EMPTY,Width2);
   SetIndexArrow(3,Symbol_2_Kod);
   SetIndexEmptyValue(3,0);
   SetIndexLabel(3,"MiddleDn");

   SetIndexBuffer(4,FP_BuferUp);
   SetIndexStyle(4,Type3,EMPTY,Width1);
   SetIndexArrow(4,Symbol_1_Kod);
   SetIndexEmptyValue(4,0);
   SetIndexLabel(4,"FastUp");

   SetIndexBuffer(5,FP_BuferDn);
   SetIndexStyle(5,Type3,EMPTY,Width1);
   SetIndexArrow(5,Symbol_1_Kod);
   SetIndexEmptyValue(5,0);
   SetIndexLabel(5,"FastDn");

   return(0);
}

//+------------------------------------------------------------------+
int deinit()
{
   Comment("");
   return(0);
}

//+------------------------------------------------------------------+
int start()
{
   if (Period1>0) CountZZ(FP_BuferUp,FP_BuferDn,Period1,Dev,Stp);
   if (Period2>0) CountZZ(NP_BuferUp,NP_BuferDn,Period2,Dev,Stp);
   if (Period3>0) CountZZ(HP_BuferUp,HP_BuferDn,Period3,Dev,Stp);

   // Alerts (same as original semafor alerts)
   if (ShowAlert && key!=Time[0])
   {
      if( HP_BuferUp[0] != 0 )   Alert("Lower Semafor on "+ symbol);
      if( HP_BuferDn[0] != 0 )   Alert("Upper Semafor on "+ symbol);

      if(Period2>=34)
      {
         if( NP_BuferUp[0] != 0 && HP_BuferUp[0] == 0)   Alert("Middle Bottom on "+ symbol);
         if( NP_BuferDn[0] != 0 && HP_BuferDn[0] == 0)   Alert("Middle Top on "+ symbol);
      }
   }

   key = Time[0];

   return(0);
}

//+------------------------------------------------------------------+
int CountZZ( double& ExtMapBuffer[], double& ExtMapBuffer2[], int ExtDepth, int ExtDeviation, int ExtBackstep )
{
   int    shift, back,lasthighpos,lastlowpos, limit;
   double val,res;
   double curlow,curhigh,lasthigh,lastlow;

   limit=Bars-ExtDepth;
   if(limit>BarsCount) limit=BarsCount;   

   for(shift=limit; shift>=0; shift--)
   {
      val=Low[Lowest(NULL,0,MODE_LOW,ExtDepth,shift)];
      if(val==lastlow) val=0;
      else 
      { 
         lastlow=val; 
         if((Low[shift]-val)>(ExtDeviation*Point)) val=0;
         else
         {
            for(back=1; back<=ExtBackstep; back++)
            {
               res=ExtMapBuffer[shift+back];
               if((res!=0)&&(res>val)) ExtMapBuffer[shift+back]=0; 
            }
         }
      } 
      ExtMapBuffer[shift]=val;

      val=High[Highest(NULL,0,MODE_HIGH,ExtDepth,shift)];
      if(val==lasthigh) val=0;
      else 
      {
         lasthigh=val;
         if((val-High[shift])>(ExtDeviation*Point)) val=0;
         else
         {
            for(back=1; back<=ExtBackstep; back++)
            {
               res=ExtMapBuffer2[shift+back];
               if((res!=0)&&(res<val)) ExtMapBuffer2[shift+back]=0; 
            } 
         }
      }
      ExtMapBuffer2[shift]=val;
   }

   lasthigh=-1; lasthighpos=-1;
   lastlow=-1;  lastlowpos=-1;

   for(shift=limit; shift>=0; shift--)
   {
      curlow=ExtMapBuffer[shift];
      curhigh=ExtMapBuffer2[shift];
      if((curlow==0)&&(curhigh==0)) continue;

      if(curhigh!=0)
      {
         if(lasthigh>0) 
         {
            if(lasthigh<curhigh) ExtMapBuffer2[lasthighpos]=0;
            else ExtMapBuffer2[shift]=0;
         }
         if(lasthigh<curhigh || lasthigh<0)
         {
            lasthigh=curhigh;
            lasthighpos=shift;
         }
         lastlow=-1;
      }

      if(curlow!=0)
      {
         if(lastlow>0)
         {
            if(lastlow>curlow) ExtMapBuffer[lastlowpos]=0;
            else ExtMapBuffer[shift]=0;
         }
         if((curlow<lastlow)||(lastlow<0))
         {
            lastlow=curlow;
            lastlowpos=shift;
         } 
         lasthigh=-1;
      }
   }

   for(shift=limit; shift>=0; shift--)
   {
      if(shift>=limit) ExtMapBuffer[shift]=0;
      else
      {
         res=ExtMapBuffer2[shift];
         if(res!=0) ExtMapBuffer2[shift]=res;
      }
   }
   return(0);
}
//+------------------------------------------------------------------+
