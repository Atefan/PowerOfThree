namespace TU
{
   bool Equal(double a, double b, double eps = 1e-10)
   {
      return (MathAbs(a - b) <= eps);
   }

   string StringOf(double v, int digits = 5)
   {
      return DoubleToString(v, digits);
   }

   double GetCurrentPrice(ENUM_ORDER_TYPE type, const string symbol)
   {
      double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
      double ask = SymbolInfoDouble(symbol, SYMBOL_ASK);

      if(type == ORDER_TYPE_BUY)
         return ask;

      if(type == ORDER_TYPE_SELL)
         return bid;

      return (bid + ask) * 0.5;
   }

   struct TradeDirection
   {
      bool isBuy;

      TradeDirection(ENUM_ORDER_TYPE t)
      {
         isBuy = (t == ORDER_TYPE_BUY);
      }

      bool worse(double sl, double price)
      {
         if(isBuy) return sl < price;
         else      return sl > price;
      }

      bool better(double tp, double price)
      {
         if(isBuy) return tp > price;
         else      return tp < price;
      }
   };

   struct SymbolMetrics
   {
      string name;
      double point;
      double ticksize;
      double minvol, maxvol, volstep;
      int    digits;

      SymbolMetrics(const string s)
      {
         name = s;
         point    = SymbolInfoDouble(s, SYMBOL_POINT);
         digits   = (int)SymbolInfoInteger(s, SYMBOL_DIGITS);
         ticksize = SymbolInfoDouble(s, SYMBOL_TRADE_TICK_SIZE);
         minvol   = SymbolInfoDouble(s, SYMBOL_VOLUME_MIN);
         maxvol   = SymbolInfoDouble(s, SYMBOL_VOLUME_MAX);
         volstep  = SymbolInfoDouble(s, SYMBOL_VOLUME_STEP);
      }

      double price(double p)
      {
         return NormalizeDouble(p, digits);
      }

      double volume(double v)
      {
         if(v <= 0) return minvol;

         double steps = MathRound(v / volstep);
         double val = steps * volstep;

         if(val < minvol) val = minvol;
         if(val > maxvol) val = maxvol;

         return NormalizeDouble(val, 8);
      }
   };
}
