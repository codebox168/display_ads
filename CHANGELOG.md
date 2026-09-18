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
