fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## iOS

### ios prd

```sh
[bundle exec] fastlane ios prd
```

publish to testflight beta

### ios export_prod_ipa

```sh
[bundle exec] fastlane ios export_prod_ipa
```

Export an IPA pointing to prod env

### ios dogfood

```sh
[bundle exec] fastlane ios dogfood
```

Publish a Dogfood app, pointing to production by default.

  Required environment variables (all relative to FASTLANE_USER):
  - FASTLANE_USER: App Store Connect email (App Manager+ permissions)
  - INDIVIDUAL_API_KEY_CONTENT_BASE64: API key belonging to the fastlane user
    (base64)
  - INDIVIDUAL_API_KEY_ID: API key ID
  - FASTLANE_APPLE_APPLICATION_SPECIFIC_PASSWORD: App-specific password

  Optional environment variables:
  - DOGFOOD_CHANGELOG: Custom 'What to Test' notes shown to internal testers.
    If unset, falls back to recent falcon/libwallet commit subjects.

  CI environment variables (set by infra team, rotated annually on certificate
  expiration):
  - distribution_notifications_mobileprovision_base64
  - distribution_mobileprovision_base64
  - apple_distribution_muun_cert_base64
  - apple_distribution_muun_cert_password

### ios upload_crashlytics

```sh
[bundle exec] fastlane ios upload_crashlytics
```

Upload symbols to crashlytics

### ios refresh_dsyms

```sh
[bundle exec] fastlane ios refresh_dsyms
```



----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
