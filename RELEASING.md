# Releasing to TestFlight

The [CI workflow](.github/workflows/ci.yml) tests every pull request. When one is merged into `main`, the
[TestFlight workflow](.github/workflows/testflight.yml) builds, signs and uploads the app, without running the tests
again. Commits pushed directly to `main` are neither tested nor sent. To send `main` on demand, use *Run workflow* on
the Actions page, or `gh workflow run testflight.yml`.

The build number comes from the number of the workflow run. The version is `MARKETING_VERSION` in
[project.yml](Otoscope/project.yml): increase it once a version is on the App Store.

## Setup, once

### 1. Create the app

In [App Store Connect](https://appstoreconnect.apple.com/apps), choose *+ › New App*, then iOS and your bundle ID.
Building the app once on a device registers the bundle ID.

### 2. Create an API key

In [Users and Access › Integrations](https://appstoreconnect.apple.com/access/integrations/api), create a **team key**
with the **Admin** role, which Apple requires to sign in the cloud. Download the `.p8` file: Apple only offers it once.

An Admin key gives control over the whole account. Keep it out of the repository, and revoke it from the same page if it leaks.

### 3. Configure GitHub

Create an environment named `testflight`, restrict it to the `main` branch, then fill it:

```bash
gh variable set APP_BUNDLE_IDENTIFIER --env testflight
gh secret set APPLE_TEAM_ID --env testflight
gh secret set APP_STORE_CONNECT_KEY_ID --env testflight
gh secret set APP_STORE_CONNECT_ISSUER_ID --env testflight
gh secret set APP_STORE_CONNECT_KEY --env testflight < ~/Downloads/AuthKey_XXXXXXXXXX.p8
```

### 4. Invite testers

In the *TestFlight* tab of the app, create an internal group with automatic distribution: its members get every build
as soon as Apple has processed it. External testers need a review by Apple first.
