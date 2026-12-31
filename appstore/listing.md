# SoapOnce: Soap & Candle Log — App Store Connect listing pack (PREPARED, not submitted)

Copy mirrors the Google Play listing record for the same app (source:
`/home/hatch/workspace/google-play-apps/soaponce/release/listing/listing-text.md`),
with store wording adapted for the App Store. Pricing per Jim's 2026-12-27
ruling: **$1.99 PAID-UPFRONT, NO IAP** — every feature is included in the
purchase price; there is no free tier and no paywall on iOS. The shipped
binary is the UNLOCKED build: all features open, no purchase or restore
flow anywhere in the app. (The Android free + $4.99 `pro_unlock` model
does NOT carry to iOS.)

## Identity
- **Name:** `SoapOnce: Soap & Candle Log` (27 — exact Play title parity)
- **Subtitle:** `Batch log & lye calculator` (27)
- **Bundle ID:** com.mergifystudios.soaponce
- **SKU:** soaponce-ios
- **Categories:** Lifestyle (primary), Utilities (secondary) — Play: Lifestyle
- **Price:** **$1.99 paid-upfront.** No In-App Purchases, no subscriptions — every feature is included in the purchase price and nothing is locked.
- **Age rating:** expected 4+ (questionnaire at submission; no objectionable content). Play target audience was 18+ (lye handling context; not directed at children) — declare consistently at submission.

## Promotional text (170 chars)
The batch log for soap and candle makers: lye math from published SAP values, fragrance-load math, and a cure countdown — all offline, all included, one price.

## Description
You made a beautiful batch three months ago — and now you can't quite remember the fragrance load, the water percentage, or whether it was ready to use. SoapOnce keeps the batch, exactly as you made it, with the calculators beside the log.

A BATCH LOG FOR BOTH CRAFTS
Log every soap and candle batch: the oils or wax and their amounts, the fragrance percentage, the lye or wax amounts you actually used, the pour date, your notes — and the cure length. Soap defaults to a 28-day cure, candles to 14, and SoapOnce works out the ready date for you.

A REAL LYE CALCULATOR
Pick your oils, weigh them in grams, set your superfat and water — the calculator returns pure lye, superfatted lye, water and fragrance from standard published SAP (NaOH) values for 12 common oils and butters. The numbers you used sit one tap from the log entry they belong to.

CURE COUNTDOWN
The Cure view lists every batch counting down to its ready date and flips it to READY on the day. Nothing gets used — or sold — before its time.

PRIVATE BY DESIGN
SoapOnce has no internet permission at all: no account, no ads, no analytics. Your recipes physically cannot leave your phone through the app. The only way anything leaves is an export you tap yourself.

EVERYTHING IS INCLUDED — $1.99, ONE TIME (no subscription, ever)
• Unlimited batches in the log
• Soap lye calculator (SAP values, superfat, water)
• Candle fragrance-load calculator (exact fragrance grams for any wax weight and load)
• Cure-date view with ready countdown
• Full batch detail: oils/wax, fragrance %, pour/cure dates, notes
• CSV export of the full batch log
• Backup & restore — your log, in a plain file you own

One payment. No subscription. Yours for good.

LYE SAFETY: sodium hydroxide is caustic. Wear gloves and eye protection, work ventilated, and always add lye to water — never water to lye. SoapOnce does the arithmetic; it does not replace current safety guidance, and it makes no medical, cosmetic or regulatory claims about anything you make.

Built by Mergify Studios. One person, one price, no games.

## Keywords (100 chars)
soap log,candle log,lye calculator,soap making,fragrance load,cure tracker,batch log,soap recipe

## URLs
- **Privacy Policy URL:** https://mergifystudios.com/soaponce/privacy.html
- **Support URL:** https://mergifystudios.com/ (fleet site; app page where published)

## App Privacy label
Data Not Collected — verified against the filed Android vc1 core: the
Android build carries NO INTERNET permission (BILLING only, which does
not ship on iOS), the core contains zero http(s)/fetch/XHR references,
and all state lives in localStorage on-device. Recipes and batch notes
are user-typed free text in their own on-device log — never transmitted.
Exports (CSV, backup JSON) leave only by the user's own share-sheet
action. Declare "Data Not Collected" at submission.

## App Review Information
- **Sign-in required:** No.
- **Notes:** see the app's BUILD-RECORD-IOS.md for the bridge surface and
  the iOS cuts applied to the core (promo-code entry removed on iOS per
  the fleet ruling; the app is $1.99 paid-upfront with NO in-app
  purchases — every feature is included and nothing is paywalled).
  Honesty discipline: the app is a manual batch log and calculators
  only — it does the arithmetic, makes no medical, cosmetic or
  regulatory claims, and its lye-safety guidance ships verbatim.
