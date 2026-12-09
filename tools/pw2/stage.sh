#!/bin/sh
set -eu

source=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
device=${1:?Usage: tools/pw2/stage.sh /path/to/Kindle [install|rollback]}
action=${2:-install}
if ! grep -q '^Kindle 5\.12\.2\.2 ' "$device/system/version.txt"; then
    printf 'Expected a mounted Kindle on firmware 5.12.2.2.\n' >&2
    exit 1
fi

reader="$device/hackedupreader"
backup="$reader/bin/cr3.before-pw2"
case "$action" in
    install)
        archive="$source/build-pw2/hackedupreader-pw2.tar.gz"
        scratch=$(mktemp -d)
        trap 'rm -rf "$scratch"' EXIT
        trap 'exit 1' HUP INT TERM
        tar -xzf "$archive" -C "$scratch"
        test -s "$scratch/hackedupreader/bin/cr3"
        if [ -d "$reader" ]; then
            test -d "$reader/bin"
            test -d "$reader/share"
            if [ -f "$reader/bin/cr3" ] && [ ! -e "$backup" ]; then
                cat "$reader/bin/cr3" > "$backup"
            fi
            cat "$scratch/hackedupreader/bin/cr3" > "$reader/bin/cr3.new"
            chmod +x "$reader/bin/cr3.new"
            mv -f "$reader/bin/cr3.new" "$reader/bin/cr3"
        else
            COPYFILE_DISABLE=1 cp -R "$scratch/hackedupreader" "$reader"
        fi
        ;;
    rollback)
        test -s "$backup"
        cat "$backup" > "$reader/bin/cr3.new"
        chmod +x "$reader/bin/cr3.new"
        mv -f "$reader/bin/cr3.new" "$reader/bin/cr3"
        ;;
    *) printf 'Unknown action: %s\n' "$action" >&2; exit 2 ;;
esac
sync
