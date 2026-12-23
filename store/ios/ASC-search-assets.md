# App Store search creative: uploaded assets, waiting to be placed

The seven search creatives in `fastlane/screenshots/<locale>/designed/search-3840x2560.png`
are uploaded to the app's App Store Connect asset library. They are **not placed**
on the product page yet.

- App: `com.roidnet.invoice`, App Store Connect app id `6839984804`
- Version at the time of upload: 1.0, state `WAITING_FOR_REVIEW`
- Asset library: `6839984804`, asset spec `d2ffa3b7-6c55-5cdf-8512-229d92791333`

| locale | appAssetLibraryImage id |
|---|---|
| ar-SA | `ed400019-7b1e-82a4-803e-a48c6177b338` |
| de-DE | `2ec00019-7b1e-82a4-8036-23edd0cb9775` |
| en-US | `a3800019-7b1e-82a4-8016-b47404f9a414` |
| es-ES | `41400019-7b1e-82a4-8027-f3ebecaebdc8` |
| fr-FR | `4c400019-7b1e-82a4-800d-8df72628a85b` |
| pt-BR | `e9800019-7b1e-82a4-800d-7945cfaf90d5` |
| tr | `6bc00019-7b1e-82a4-8026-66c29af7b85a` |

## Why they are not placed

Apple refuses the placement while the version is in review. Verbatim, on all
seven locales:

    Creating a placement is not permitted in AppStoreVersion's current state
    (STATE_ERROR.INVALID_STATE, state: waitingForReview)

The placement type is `APP_STORE_SEARCH_RESULTS_ASSET`. It can be created once
a version is out of review, or on a version in `PREPARE_FOR_SUBMISSION`.

## Placing them

One call per locale:

    POST /v1/appAssetLibraryPlacements
    {"data": {"type": "appAssetLibraryPlacements",
              "attributes": {"placementType": "APP_STORE_SEARCH_RESULTS_ASSET"},
              "relationships": {
                "image": {"data": {"type": "appAssetLibraryImages", "id": "<id above>"}},
                "appStoreVersionLocalization": {"data": {
                  "type": "appStoreVersionLocalizations", "id": "<localization id>"}}}}}

Read the version id and its localization ids live before placing:
`GET /v1/apps/6839984804/appStoreVersions`, then
`GET /v1/appStoreVersions/<id>/appStoreVersionLocalizations`. They belong to
one version and are not stored here on purpose.
