# Google Play release gate

Candidate package: com.jalevras1.dragonlunaryvell (confirm unused and not already registered before first upload).
Target API 36; release candidate version 0.9.0+36. Keep the existing application ID if an existing Play listing has already reserved a different ID.

CI produces an **unsigned validation AAB**, never a debug-signed release. The owner creates or supplies a private upload key, copies android/key.properties.example to android/key.properties locally, fills the values, and runs flutter build appbundle --release. Never commit the private key or passwords. Validate the signed bundle with bundletool and jarsigner, verify 16 KB alignment and test via Play internal testing. Confirm actual download size, device support, and crash/ANR reports.

Before launch: test all 25 campaign waves, six dragons, arcade progression, touch movement, native audio, device interruptions, low-memory devices and restore/purchase scenarios if billing is enabled. Developer tools must be disabled in the public bundle.

Play Console: create a game listing, enroll in Play App Signing, provide privacy policy URL and developer support contact, declare ads, data safety, target audience, content rating and billing accurately, upload real phone screenshots plus 512x512 icon and 1024x500 feature graphic. Complete any mandatory closed testing and production access requirements. Do not claim production approval before Google confirms it.

Monetization direction: free full campaign and arcade, all six dragons free, optional fixed-price cosmetic items only. No forced ads, subscriptions, randomized paid rewards, or paid competitive advantage. Optional bounded rewarded ads are permitted; see monetization.md. Update the privacy policy and data safety disclosures for the ads SDK before publishing. Products must be created and activated in Play Console and verified with license testers before enabling checkout. Prices must be obtained from Play, not hard-coded at purchase time.
