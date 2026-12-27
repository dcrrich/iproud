# iProud Trading — technical architecture

## 1. Product and release boundary
iProud Trading is a member workspace with nine departments: Market Intelligence, Risk Management, Trade Planning, Trading Journal, Signal Centre, AI Trading Coach, Economic Calendar, Performance Centre and Trading Network.

**Release 1 is analysis and alerts only.** It will not send, modify or close broker orders. No broker trading token or execution permission is required. Automated execution is a separate future project and must not be enabled by a feature flag alone.

## 2. Recommended low-cost architecture
- **Web client:** React/TypeScript in a later production milestone; this first starter is dependency-free HTML/CSS/JavaScript so it can be reviewed and deployed cheaply.
- **Static hosting:** Cloudflare Pages or another static host. Use a separate repository `iproud-trading`; do not mix this project with `dcrrich/iproud` (the iProud BuildIt project).
- **Identity and database:** Supabase Auth + PostgreSQL + Row Level Security (RLS). Keep member records server-side.
- **Server functions:** Supabase Edge Functions or a small server API for secrets, AI calls, provider normalization and alert delivery.
- **Market data:** Deriv public market-data WebSocket adapter as the first candidate; add providers only after confirming symbol coverage, data delay and redistribution rights.
- **MT5/Weltrade:** MT5 desktop terminal plus a controlled connector/agent for account-specific read-only data. Python's MetaTrader5 package communicates with a running terminal; it is not a direct browser-to-MT5 connection. Start with manual journal entry and public market data instead.
- **AI:** Call an external model from a server function. Do not expose API keys in browser code. AI explains and coaches; it must not invent prices, contract specifications or position sizes.
- **Economic calendar:** Provider selection is pending. Confirm commercial display/redistribution terms, event coverage, timestamps and costs before implementation.
- **Alerts:** In-app alerts first. Email/push can be added after consent, delivery and abuse controls are implemented.

## 3. Logical architecture
```text
Member browser
  ├─ Dashboard and nine department UI modules
  ├─ Local input validation and chart presentation
  └─ HTTPS requests (authenticated)
       |
       v
Application API / Edge Functions
  ├─ Authentication and authorization
  ├─ Market-data adapter interface
  │    ├─ Deriv public WebSocket adapter (candidate)
  │    └─ Future licensed provider adapters
  ├─ Deterministic analysis/risk engine
  ├─ Rules-based signal scanner and alert queue
  ├─ AI coach gateway (server-side secret)
  └─ Calendar provider adapter
       |
       v
PostgreSQL (Supabase)
  ├─ profiles / preferences
  ├─ trade_plans / journal_entries
  ├─ watchlists / alert_rules / alerts
  ├─ performance snapshots
  └─ network listings / disclosures
```

## 4. Nine department implementation plan
1. **Market Intelligence:** normalized OHLC/tick data, timeframe aggregation, indicator calculations and data-quality labels. Show provider, timestamp, live/delayed/historical status.
2. **Risk Management:** deterministic formulas for risk amount, position size and risk/reward. Before production, add broker-specific tick size/value, contract size, lot step/min/max, account currency, conversion, spread, commission and slippage.
3. **Trade Planning:** setup, direction, entry, invalidation, target, timeframe, thesis, risk budget and checklist. A plan never submits an order.
4. **Trading Journal:** manual entry first; optional CSV import later; broker history sync only through an explicit read-only authorization.
5. **Signal Centre:** user-configured rule conditions, scanner, alert queue and alert audit trail. Every alert must state rule, instrument, timeframe, timestamp, data source and invalidation. No guaranteed signals.
6. **AI Trading Coach:** server-side AI gateway with scoped access to a member's own journal/plans. Use structured tool outputs for calculations; the model explains and teaches, not executes.
7. **Economic Calendar:** provider adapter with event, currency, impact, scheduled time, actual/forecast/previous. Convert to member timezone and label source. Do not redistribute until licensed.
8. **Performance Centre:** derive metrics from journal records: net P/L, win rate, average R, profit factor, expectancy and drawdown. Clearly label incomplete/manual datasets.
9. **Trading Network:** moderated directory for educators, products, communities and services. Disclose affiliate commissions, sponsorships and paid placements.

## 5. Data and service boundaries
Use adapter interfaces so the app does not depend on one provider's response format:
- `MarketDataProvider.getSymbols()`
- `MarketDataProvider.subscribeTicks(symbol, callback)`
- `MarketDataProvider.getCandles(symbol, timeframe, range)`
- `CalendarProvider.getEvents(range, currencies)`
- `AlertDelivery.send(member, alert)` (future)
- `AIProvider.respond(context, question)` (server only)

Normalize all timestamps to UTC internally; format for the member's selected timezone. Store provider, retrieval time, source timestamp, quality and delay metadata alongside market data.

## 6. Risk and security controls
- No order-placement endpoints in Release 1.
- No broker passwords stored by iProud Trading.
- Use read-only access scopes where broker APIs support them.
- Keep API keys and service-role keys server-side in managed secrets.
- Enable RLS on every member-owned table; test cross-member access.
- Validate all inputs on the server, rate-limit expensive endpoints and log security events without recording secrets.
- Obtain consent before importing personal trading history.
- Separate demo, delayed, historical and live data visibly.
- Do not claim profitability or guaranteed results.
- Backtest with realistic spread, commission, slippage and out-of-sample data before promoting any signal rules.

## 7. Deployment stages
**Stage A — Foundation:** dashboard, navigation, risk calculator, plans and journal prototype (this package).
**Stage B — Member system:** Supabase project, authentication, RLS, persistent plans/journal and user settings.
**Stage C — Market data:** Deriv public data adapter, symbol mapping, caching and source/status labels.
**Stage D — Analysis and alerts:** indicator library, configurable rules, alert history and in-app delivery.
**Stage E — Calendar and performance:** licensed calendar provider and journal-derived statistics.
**Stage F — AI coach and network:** server-side AI gateway, moderation and disclosures.
**Stage G — Future automation review:** separate threat model, broker permissions, demo-only test period, kill switch, explicit opt-in and independent compliance review before any execution feature is considered.

## 8. Decisions still required before connecting providers
- Exact instruments and markets to support first (forex, metals, indices, synthetic indices, crypto, etc.).
- Which data is allowed to be live versus delayed.
- Economic-calendar provider and commercial display rights.
- Alert channels (in-app first; email/push later).
- Membership pricing and which premium limits/features apply.
