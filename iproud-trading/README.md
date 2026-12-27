# iProud Trading — development starter

This is the first working application foundation for iProud Trading. It is a mobile-friendly browser app with a black-and-gold interface, nine-department navigation, a risk-size estimate calculator, trade-plan storage and a manual trading journal.

## Run it
1. Extract this folder.
2. Open `index.html` in a modern browser. For best results, use a simple local web server or deploy the folder as a static site.
3. The starter stores demo plans and journal entries in that browser's local storage. Clearing browser data removes them.

No broker login, live prices, AI API key, signal service, or trade execution is connected in this starter.

## Important
- The risk calculator depends on the pip/point value entered by the user. Confirm the exact instrument specification with the broker.
- The market, signal, AI, calendar, performance and network departments are clearly marked as not connected.
- Never place broker passwords or secret API keys in front-end JavaScript.
- This is software infrastructure, not a signal service or investment recommendation.

## Next development milestone
Create a separate GitHub repository named `iproud-trading`, then deploy this static foundation. The next milestone is Supabase authentication/database and replacing browser-only storage with member-owned records. See `docs/ARCHITECTURE.md` and `supabase/migrations/001_initial_schema.sql`.
