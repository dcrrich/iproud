# Integration register

| Integration | Initial role | Status | Gate before production |
|---|---|---|---|
| Deriv API | Candidate public ticks, symbols and historical market data | Research candidate; not connected | Confirm endpoint behavior, symbols, rate limits, terms and permitted display |
| MetaTrader 5 / Weltrade | Future read-only account/history connector | Not connected | Running MT5 terminal/connector, user authorization, read-only permissions, secure deployment |
| Supabase | Authentication and PostgreSQL | Selected architecture; not provisioned | Create project, configure RLS, secrets and backups |
| AI model API | Coach explanations and journal review | Provider not selected | Cost limits, privacy review, server-side key, prompt/tool safety |
| Economic calendar | Scheduled events | Provider not selected | Commercial redistribution license, coverage, timezone, cost |
| Email/push | Alerts outside app | Deferred | Consent, unsubscribe, delivery monitoring and rate limits |

## Integration rules
1. External provider output is untrusted data; validate and normalize it.
2. Never expose API secrets in the browser bundle or Git repository.
3. Every displayed market value needs a source and timestamp.
4. Do not present demo or cached values as live.
5. Provider terms and redistribution rights must be checked before public launch.
