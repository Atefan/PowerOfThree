//+------------------------------------------------------------------+
//|                                                 datetime_ops.mq5 |
//|                                                  Stefan Georgiev |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Stefan Georgiev"
#property link      "https://www.mql5.com"
#property version   "1.00"


namespace DT
{

   datetime timeFromNY(datetime t)
   {
      return t + 60 * 60 * 7;
   }
   
   datetime getDatetime(uint8_t hour, uint8_t min, uint8_t sec = 0, int year = 0, uint8_t month = 0, uint8_t day = 0)
   {
      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);
   
      dt.year  = year  != 0 ? year  : dt.year;
      dt.mon   = month != 0 ? month : dt.mon;
      dt.day   = day   != 0 ? day   : dt.day;
      dt.hour  = hour;
      dt.min   = min;
      dt.sec   = sec;
   
      return StructToTime(dt);
   }
   bool Equal(datetime left, datetime var, int DeviationInSecs)
   {
      MqlDateTime Left, Var;
      TimeToStruct(left, Left);
      TimeToStruct(var, Var);
      
      int v = Var.hour * 60 * 60 + Var.min * 60 + Var.sec ;
      int l = Left.hour * 60 * 60 + Left.min * 60 + Left.sec;
      
      return  l <= v && v <= l + DeviationInSecs;      
      // 100 <= 101 AND 101 <= 105 
   }
   
   int MyTimeHour(datetime t)
   {
       return (int)((t % 86400) / 3600); // Seconds in a day = 86400, seconds per hour = 3600
   }
   
   int MyTimeMinute(datetime t)
   {
       return (int)((t % 3600) / 60); // Seconds in an hour = 3600, seconds per minute = 60
   }
   
   int MyTimeSecond(datetime t)
   {
       return (int)(t % 60); // Remaining seconds
   }
};
