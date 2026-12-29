#!/usr/bin/env bash
# Patches a fresh checkout of siyuan-note/siyuan.
# Usage: siyuan.sh [path to the checkout, default: current folder]
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
cd "${1:-.}"

# --- Local account, so S3 and WebDAV sync work without a SiYuan account ---

# A separate file can't clash with changes in SiYuan's own files.
# It's kept in memory only and never written to conf.json.
cat > kernel/api/local_user.go <<'GO'
package api

import "github.com/siyuan-note/siyuan/kernel/conf"

func localUser() *conf.User {
	return &conf.User{
		UserId:                     "0",
		UserName:                   "_",
		UserAvatarURL:              "data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7",
		UserTitles:                 []*conf.UserTitle{},
		UserCreateTime:             "29991231 00:00:00",
		UserSiYuanProExpireTime:    -1,
		UserToken:                  "token",
		UserTokenExpireTime:        "32503593600",
		UserSiYuanSubscriptionType: 1,
		UserSiYuanOneTimePayStatus: 1,
	}
}
GO

# The functions below return early. Their original code stays in place but is never reached.
add_after kernel/api/setting.go '^var getCloudUser = contractHandler[(].*[{]$' \
  '	model.Conf.SetUser(localUser())
	return apicontract.Success(settingUserPayload(localUser()))
' "use the local account"

add_after kernel/model/cloud_service.go '^func refreshUser[(].*[{]$' '	return
' "don't refresh the account from the cloud"

# --- No update checks or automatic downloads ---

add_after kernel/model/updater.go '^func CheckUpdate[(].*[{]$' '	return
' "don't check for updates"

add_after kernel/model/updater.go '^func skipNewVerInstallPkg[(].*[{]$' '	return true
' "don't download update packages"

change kernel/conf/system.go 'DownloadInstallPkg: *true,' 'DownloadInstallPkg: false,' \
  "automatic update download off by default"

# --- Defaults for new workspaces ---

change kernel/conf/appearance.go 'CloseButtonBehavior: *0,' 'CloseButtonBehavior: 1,' "minimize to tray on close"
change kernel/conf/sync.go 'GenerateConflictDoc: *false,' 'GenerateConflictDoc: true,' "create a document on sync conflicts"
change kernel/conf/sync.go 'Provider: *ProviderSiYuan,' 'Provider: ProviderS3,' "sync to S3"

# --- Hide the VIP badge and title in the top bar ---

for entry in toolbarVIP:accountDisplayVIP toolbarTitle:accountDisplayTitle; do
  id=${entry%%:*} label=${entry#*:}
  change app/src/config/entryVisibility/catalog.ts "node[(]\"$id\", lang[(]\"$label\"[)][)]," \
    "node(\"$id\", lang(\"$label\"), true, undefined, undefined, {
        defaultVisible: () => false,
        customDefaultVisible: false,
    })," "hide $id"
done

finish
