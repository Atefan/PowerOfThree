#property copyright "Stefan Georgiev"
#property link      "https://www.mql5.com"
#property version   "1.00"



class Permissions
{
private: 
   enum TRADE_RESTRICTIONS
      {
         NO_RESTRICTIONS = 0,
         TERMINAL_RESTRICTION = 1, // user's restriction for all programs
         PROGRAM_RESTRICTION = 2,  // user's restriction for a specific program
         SYMBOL_RESTRICTION = 4,   // the symbol is not traded according to the specification
         SESSION_RESTRICTION = 8,  // the market is closed according to the session schedule
         ACCOUNT_RESTRICTION = 16, // investor password or broker restriction
         EXPERTS_RESTRICTION = 32, // broker restricted algorithmic trading
         ORDERTYPE_RESTRICTION = 64, // broker restricted algorithmic trading
         ORDERFILLING_RESTRICTION = 128, // broker restricted algorithmic trading
      };
public:
   static bool isTradeEnabled(const string symbol = NULL, const datetime now = 0, const ENUM_SYMBOL_TRADE_MODE mode = SYMBOL_TRADE_MODE_FULL)
   {
      return Pass(TerminalInfoInteger(TERMINAL_TRADE_ALLOWED), TERMINAL_RESTRICTION) &&
               Pass(MQLInfoInteger(MQL_TRADE_ALLOWED), PROGRAM_RESTRICTION) && 
               isTradeOnSymbolEnabled(symbol == NULL ? _Symbol : symbol, now, mode) && 
               Pass(AccountInfoInteger(ACCOUNT_TRADE_ALLOWED), ACCOUNT_RESTRICTION) &&
               Pass(AccountInfoInteger(ACCOUNT_TRADE_EXPERT), EXPERTS_RESTRICTION);
   }

   static string explainBitMask()
   {
      PrintFormat("In explainBitMask - %d", lastFailReasonBitMask);
      string result = "";
      for(int i = 0; i < 9; ++i)
      {
         if(((1 << i) & lastFailReasonBitMask) != 0)
         {
            result += EnumToString((TRADE_RESTRICTIONS)(1 << i));
         }
      }
      return result;
   }
   
   static uint getFailReasonBitMask()
   {
      return lastFailReasonBitMask;
   }

private: 


   static uint lastFailReasonBitMask;

  
   static ENUM_DAY_OF_WEEK TimeDayOfWeek(datetime time)
   {  
      MqlDateTime t;
      TimeToStruct(time, t);
      
      return (ENUM_DAY_OF_WEEK)t.day_of_week;
   }
   
   static bool Pass(const bool value, const uint bitflag)
   {
      if(value == false)
         lastFailReasonBitMask |= bitflag;
      return value;
   }

   static bool isTradeOnSymbolEnabled(string symbol, const datetime now = 0, const ENUM_SYMBOL_TRADE_MODE mode = SYMBOL_TRADE_MODE_FULL)
   {
      // checking sessions
      bool found = now == 0;
      if(!found)
      {
         const static ulong day = 60 * 60 * 24;
         const ulong time = (ulong)now % day;
         datetime from, to;
         int i = 0;
         
         ENUM_DAY_OF_WEEK d = TimeDayOfWeek(now);
         PrintFormat("Day = %s ", EnumToString(d));
         
         while(!found && SymbolInfoSessionTrade(symbol, d, i++, from, to))
         {
            found = time >= (ulong)from && time < (ulong)to;
         }
      }
      // checking the trading mode for the symbol
      return Pass(found, SESSION_RESTRICTION) &&
             Pass(SymbolInfoInteger(symbol, SYMBOL_TRADE_MODE) == (ENUM_SYMBOL_TRADE_MODE)mode , SYMBOL_RESTRICTION);
   }
};



uint Permissions::lastFailReasonBitMask = 0;