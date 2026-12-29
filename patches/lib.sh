# Shared by siyuan.sh and siyuan-android.sh. Works with the bash and awk on Linux, Mac and Windows (Git Bash).

failed=0

# change FILE REGEX NEW DESCRIPTION
#   Replaces the part of a line that matches REGEX with NEW, which may contain several lines.
# add_after FILE REGEX NEW DESCRIPTION
#   Keeps the line that matches REGEX and adds NEW below it.
#
# REGEX must match exactly one line. Otherwise SiYuan changed that spot, so the file is
# left alone and finish() makes the script fail, instead of building without the change.
change() { edit replace "$@"; }
add_after() { edit after "$@"; }

edit() {
  local mode=$1 file=$2 regex=$3 new=$4 what=$5 count
  if [[ ! -f $file ]]; then
    echo "FAILED: $what ($file no longer exists)" >&2
    failed=1
    return
  fi
  count=$(RE=$regex awk '$0 ~ ENVIRON["RE"] { n++ } END { print n + 0 }' "$file")
  if [[ $count != 1 ]]; then
    echo "FAILED: $what (found $count matches in $file, expected 1)" >&2
    failed=1
    return
  fi
  MODE=$mode RE=$regex NEW=$new awk '{
    if (!match($0, ENVIRON["RE"])) print
    else if (ENVIRON["MODE"] == "after") { print; print ENVIRON["NEW"] }
    else print substr($0, 1, RSTART - 1) ENVIRON["NEW"] substr($0, RSTART + RLENGTH)
  }' "$file" > "$file.tmp"
  cat "$file.tmp" > "$file"   # keeps the file mode
  rm "$file.tmp"
  echo "ok: $what"
}

finish() {
  if [[ $failed != 0 ]]; then
    echo "Some changes could not be made, see above." >&2
    exit 1
  fi
}
