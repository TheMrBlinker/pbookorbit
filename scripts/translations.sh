#!/bin/bash
# Updates the app's translations, src/i18n/pbookorbit_<language>.ts, from the text marked in
# the source, with the SDK's lupdate. Runs in the build container: make translations, or
# make translations LANGUAGE=de to start a language's file.
#
#   scripts/translations.sh [language]

set -euo pipefail
cd "$(dirname "$0")/.."

lupdate() {
    "$PB_SDK_USR/local/qt6/bin/lupdate" -silent -source-language en -locations none -no-obsolete src "$@"
}

# English is the source text, so it only needs its plural forms ("1 book", "2 books")
lupdate -pluralonly -ts src/i18n/pbookorbit_en.ts
for ts in src/i18n/pbookorbit_*.ts ${1:+src/i18n/pbookorbit_$1.ts}; do
    [[ $ts == src/i18n/pbookorbit_en.ts ]] || lupdate -ts "$ts"
done
