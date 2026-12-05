## 0.0.1

- TODO: Describe initial release.

## 0.0.2

- TODO: Update Dependencies.

## 0.0.3

- TODO: remove unuse Dependencies.

## 0.0.5

- TODO: Provide code documentation

## 1.0.0

- TODO: Release stable version 1.0.0

## 1.0.1

- TODO: modified readme

## 1.0.4

### Changed

- Updated dependency google_mobile_ads to version v6.0.0.

### Added

- Added an optional onUserEarnedReward callback for Rewarded Ads.

## 1.0.5

### Changed

- Updated dependency google_mobile_ads to version ">=9.0.0 <10.0.0".

## 1.0.6

### Fixed

- Interstitial ads no longer call `beforeStart` when no ad is loaded, so the start callback can no longer leak without an ad on screen.
- Added an optional `afterEnd` callback for interstitial ads, invoked exactly once when the ad is dismissed, fails to show, or `show()` throws, so every started request is released.

### Added

- First unit test suite for the interstitial start/end pairing contract (`test/google_ads_service_test.dart`).

## 1.0.7

### Changed

- The package no longer imports `package:flutter/material.dart`. Only `VoidCallback`, `Widget` and `SizedBox` were used, so it now imports `package:flutter/widgets.dart` instead.
- No public API change and no consumer action required. This clears the `deprecated_member_use` warning raised by Flutter 3.47+ and keeps the Flutter SDK constraint at `>=1.17.0`; the package deliberately does not depend on `material_ui`.
- Added explicit `void` return types to `loadAppOpenAds`, `loadInterstitialAds` and `loadRewardedAds` in `GoogleAdsService`.
- The example app now uses `package:material_ui`, and its widget test no longer exercises the stale counter template.

