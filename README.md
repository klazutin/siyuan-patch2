# siyuan-patch2

Personal patched builds of [SiYuan](https://github.com/siyuan-note/siyuan). Current base: **v3.9.1**.

Based on [demoshang/siyuan-patch](https://github.com/demoshang/siyuan-patch), whose history is kept here.
This repo holds only the patches and the build workflows; SiYuan's source is downloaded at build time.

## What the patches change

`patches/siyuan.patch` (Docker, desktop and Android):

- Uses a local mock account, so S3 and WebDAV sync work without a SiYuan account
- Turns off the account refresh, update checks and automatic update downloads
- Hides the VIP badge and title in the top bar
- Changes defaults: sync to S3, create a document on sync conflicts, minimize to tray on close

`patches/siyuan-android.patch` (Android only): signs the app with our own key and fixes the
launcher shortcuts for the `org.b3log.siyuan.debug` package name.

## Making a release

Run the **release** workflow from the Actions tab. Leave the version empty for the newest stable
release. It checks the patches first, and only then creates the release and starts these builds:

| Workflow | Result |
|---|---|
| `release-docker` | Docker Hub image, amd64 only |
| `release-pc` | Linux, Windows and Mac (Apple silicon) |
| `release-android` | arm64 APK |

Nothing runs on a schedule.

## Secrets

| Name | Value |
|---|---|
| `DOCKER_HUB_USER`, `DOCKER_HUB_PWD` | Docker Hub user name and access token |
| `KEYSTORE` | the Android `.jks` file, base64-encoded (key alias `debug`) |
| `KEYSTORE_PASSWORD` | its password |

## Updating the patches for a new SiYuan version

1. `./check-patches.sh` tests both patches against the newest release and names any conflicting files.
2. If there's a conflict, clone SiYuan at that tag, run `git apply --3way`, and fix the conflicts.
   `kernel/conf/appearance.go` is the usual one.
3. Check that the mock user in `kernel/api/setting.go` still matches `kernel/conf/user.go`, and that
   the kernel compiles: `cd kernel && go build -tags "fts5 sqlcipher" ./api/... ./model/... ./conf/...`
4. Save the result with `git add -A && git diff --cached --full-index > siyuan.patch`.
5. Compare SiYuan's own `desktop-build.yml`, `dockerimage.yml` and `cd.yml` with the workflows here,
   since its build steps change too. demoshang's repo is a good reference for both.
