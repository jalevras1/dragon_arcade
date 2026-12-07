# Moonlight Atelier and optional relic rewards

All dragons, story chapters, and arcade access remain free. No compulsory ads, paid combat boosts, subscriptions or loot boxes.

## Rewarded ad implementation
Android only, explicit opt-in from the pause screen, outside boss fights or story. Watch a complete rewarded video to earn five seconds of Wind Dance (ordinary pickup: seven seconds). At least three minutes of active play, wave 3 or later, three-minute active-play cooldown, at most three per flight. Never stack with active haste. Failed, skipped, unavailable or unconsented ads grant nothing. No permanent or cash rewards. Test inventory only with DL_TEST_ADS=true; live requires real AdMob app ID and rewarded unit, configured consent messages, app-ads.txt, review and verified account. Do not click your own production ads. Privacy options must be accessible; confirm UMP behavior on device. Advertising and SDK data disclosures must be finalized before public release.

## Proposed paid cosmetic catalog (US suggested prices, actual localized Play price)
- moontrail_silver: $0.99, silver star-dust flight trail.
- moontrail_aurora: $0.99, teal and violet aurora trail.
- aura_eclipse: $1.49, subtle dark-gold eclipse aura, no hitbox change.
- atelier_founder: $2.99, three exclusive matching cosmetics as a supporter bundle.
One-time nonconsumable purchases; no duplicates or statistical advantage. Store design: dark navy celestial panels, metallic-gold borders, preview on the currently selected dragon; toggle equipped/owned, restore purchases, real Play price. Use lightweight procedural effects so existing sprites and animations are not replaced. Art requirements: moonstone, aurora and eclipse crest thumbnails, 256px transparent PNG if needed; real preview matches equipped effect. Payment, entitlement verification, restore, refund handling, purchase acknowledgment and licensing tests are outstanding. Do not expose a buy button until those work end-to-end.

Developer builds now contain a procedural visual catalog preview using the selected dragon's existing sprite. It is explicitly not a live store; preview art is not yet equipped in gameplay. The Founders Collection composition and exclusive effects require final design and fulfillment before checkout.
