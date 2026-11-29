//+------------------------------------------------------------------+
//|                                          CryonXEAMT5RiskGuard.mqh |
//|        Open Execution & Prop-Firm Drawdown Guard for CryonX EA MT5 |
//|                          Reference Research: https://unex45.com/ |
//+------------------------------------------------------------------+
#property copyright "MIT License - Open Quant Execution Utilities"
#property link      "https://unex45.com/en/mql5/184-cryonx-ea-mt5-source-code/"
#property version   "1.3"
#property strict

class CCryonXEAMT5Guard
{
private:
   string            m_symbol;
   int               m_max_spread_points;
   double            m_max_daily_dd_pct;
   int               m_session_start_hour;
   int               m_session_end_hour;
   double            m_day_start_equity;
   int               m_anchor_day_of_year;

public:
                     CCryonXEAMT5Guard(const string symbol = "XAUUSD",
                                const int max_spread_pts = 25,
                                const double max_daily_dd_pct = 3.5,
                                const int start_hour = 1,
                                const int end_hour = 23)
     : m_symbol(symbol),
       m_max_spread_points(max_spread_pts),
       m_max_daily_dd_pct(max_daily_dd_pct),
       m_session_start_hour(start_hour),
       m_session_end_hour(end_hour),
       m_day_start_equity(0.0),
       m_anchor_day_of_year(-1)
   {
   }

   void RefreshDailyAnchor()
   {
      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);
      if(dt.day_of_year != m_anchor_day_of_year || m_day_start_equity <= 0.0)
      {
         m_anchor_day_of_year = dt.day_of_year;
         m_day_start_equity   = MathMax(AccountInfoDouble(ACCOUNT_BALANCE), AccountInfoDouble(ACCOUNT_EQUITY));
      }
   }

   bool IsSpreadAcceptable() const
   {
      long current_spread = SymbolInfoInteger(m_symbol, SYMBOL_SPREAD);
      return (current_spread >= 0 && current_spread <= m_max_spread_points);
   }

   bool IsWithinTradingWindow() const
   {
      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);
      if(m_session_start_hour <= m_session_end_hour)
         return (dt.hour >= m_session_start_hour && dt.hour < m_session_end_hour);
      return (dt.hour >= m_session_start_hour || dt.hour < m_session_end_hour);
   }

   bool IsDailyDrawdownSafe()
   {
      RefreshDailyAnchor();
      if(m_day_start_equity <= 0.0)
         return true;
      double eq = AccountInfoDouble(ACCOUNT_EQUITY);
      double dd_pct = ((m_day_start_equity - eq) / m_day_start_equity) * 100.0;
      return (dd_pct < m_max_daily_dd_pct);
   }

   // Recommended pre-entry gate for XAUUSD (M15) before OrderSend
   bool CanOpenNewPosition()
   {
      return (IsSpreadAcceptable() && IsWithinTradingWindow() && IsDailyDrawdownSafe());
   }
};
//+------------------------------------------------------------------+
