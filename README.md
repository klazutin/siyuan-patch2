# siyuan-patch2

Personal patched builds of [SiYuan](https://github.com/siyuan-note/siyuan). Current base: **v3.9.1**.

Based on [demoshang/siyuan-patch](https://github.com/demoshang/siyuan-patch), whose history is kept here.
This repo holds only the patches and the build workflows; SiYuan's source is downloaded at build time.

## What the patches change

`patches/siyuan.sh` (Docker, desktop and Android):

- Uses a local mock account, so S3 and WebDAV sync work without a SiYuan account
- Turns off the account refresh, update checks and automatic update downloads
- Hides the VIP badge and title in the top bar
- Changes defaults: sync to S3, create a document on sync conflicts, minimize to tray on close

`patches/siyuan-android.sh` (Android only): signs the app with our own key and fixes the
launcher shortcuts for the `org.b3log.siyuan.debug` package name.

## Making a release

The **release** workflow looks for a new stable SiYuan version every day and builds it if it isn't
built yet. You can also run it from the Actions tab, for the newest version or a specific one.
It checks the patches first, and only then creates the release and starts these builds:

| Workflow | Result |
|---|---|
| `release-docker` | Docker Hub image, amd64 only |
| `release-pc` | Linux, Windows and Mac (Apple silicon) |
| `release-android` | arm64 APK |

If the patches no longer apply, the run fails before anything is built, GitHub emails you, and it
tries again the next day.

After each new release it updates the base version at the top of this file. That commit also keeps
the schedule alive: GitHub turns schedules off in public repos after 60 days without activity.

## Secrets

| Name | Value |
|---|---|
| `DOCKER_HUB_USER`, `DOCKER_HUB_PWD` | Docker Hub user name and access token |
| `KEYSTORE` | the Android `.jks` file, base64-encoded (key alias `debug`) |
| `KEYSTORE_PASSWORD` | its password |

## How the patches work

They are shell scripts that find each spot by its text, not its position, so most SiYuan releases
don't break them. Every edit must match exactly one line. If SiYuan changed that spot, the script
says which edit failed and the build stops, instead of quietly leaving the change out.

## Updating the patches for a new SiYuan version

1. `./check-patches.sh` runs both scripts on the newest release and lists each edit as ok or FAILED.
2. For a failed edit, find the new code in SiYuan and adjust that one entry in `patches/`.
3. Check that the kernel still compiles after patching:
   `cd kernel && go build -tags "fts5 sqlcipher" ./api/... ./model/... ./conf/...`
4. Compare SiYuan's own `desktop-build.yml`, `dockerimage.yml` and `cd.yml` with the workflows here,
   since its build steps change too. demoshang's repo is a good reference for both.
