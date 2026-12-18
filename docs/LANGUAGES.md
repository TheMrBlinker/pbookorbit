# Languages

The app follows the system's language, as the firmware's own Qt apps do (NOTES.md,
Languages, has how they do it). `main.cpp` reads it with `currentLang()` when the app
starts and installs a `Translator`, so a change of language shows the next time the app
opens, as with the system's apps. It also sets the default locale from it, for dates and
numbers.

Text is marked in one of two ways:

- **Words the system already has** carry its key as `qsTr()`'s second argument:
  `qsTr("Cancel", "@Cancel")`. `Translator` asks `GetLangText()` for the key, so they read
  as they do in the system's apps, in every language the firmware has. A key is only used
  where the system's English is exactly the app's and means the same, never a key from a
  store or cloud service's screens. A language file without the key, or with it empty,
  leaves the English.
- **Everything else** is the English itself: `qsTr("Downloaded only")` in QML, `tr()` in
  C++ classes and `QCoreApplication::translate()` elsewhere. Sentences are whole, with
  `%1` for what goes in them, and counts use `%Ln` (`qsTr("%Ln book(s)", "", count)`), so a
  language can order and inflect them its own way.

The app's own translations are `src/i18n/pbookorbit_<language>.ts`, built into the app at
`:/i18n` by `lrelease` (`src/translations.pri`). English only has the plural forms ("1
book", "2 books"), which other languages fall back to until they have their own. Files are
named by Qt locale, which `Translator::locale()` gives for the system's codes: `de`, but
`zh_CN` for the system's `ch`.

`make translations` updates them from the source with the SDK's `lupdate`, and `make
translations LANGUAGE=de` starts a language's file. Strings with a system key are in it
too, with the key as their comment. Left unfinished, they read as the system has them;
translated, the translation replaces the system's, for where it doesn't fit the app. The
app's translation is asked first, then the system's language file, then English.

Dates and numbers are in the language's formats (`format.js`): `Format.date()` and
`dateTime()` use its short date ("19/09/2026" in English, "19.09.2026" in German), and
`Format.number()`, `fileSize()` and `percent()` its separators ("1,9 MB" in German). English is
British, day first, as the system's apps show dates. Times are 24-hour, or 12-hour when the
system's time format is (`timeformat=1` in `global.cfg`, the `twelveHourClock` context
property). The library's date sections and their jump rail keep the system library's
`yyyy/MM/dd` in every language, so the rail's labels stay a fixed length.

Not done yet: right-to-left languages (`IsRTL()`) and a jump rail for other alphabets.

To see a language in the emulator, build into a scratch folder
(`PB_BUILD_DIR=<scratch> kit/pb.sh pc .`), copy the language's file from a device's
`/ebrmain/language` into its `pbookorbit/<sdk>/pc/system/language`, and set `language=` in
its `system/config/global.cfg` (`timeformat=1` there for a 12-hour clock). The emulator
only comes with English.
