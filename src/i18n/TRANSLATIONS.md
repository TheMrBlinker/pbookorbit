# Translating PBookOrbit

PBookOrbit shows its text in the language set on the PocketBook, like the device's own apps.
Many words, such as Cancel, Delete or Library, are already translated by PocketBook in every
language the device offers, and the app uses those. The rest of the app's text needs a
translation, and that's what this folder holds: one file per language.

## Files

The translations live here as `pbookorbit_<code>.ts`, one per language. To add a language,
run this from the top of the repository:

```sh
make translations LANGUAGE=de
```

That creates `pbookorbit_de.ts` with every piece of the app's text in it, ready to
translate. The code is the language's name as Qt knows it: usually two letters (`de`, `fr`),
with a region where it matters (`zh_CN` for Simplified Chinese, `zh_TW` for Traditional).

Run `make translations` again whenever the app's text has changed. New text is added
unfinished, text the app no longer uses is removed, and your translations are kept. The
translations are built into the app, so a normal build picks them up. To see the app in
your language in the emulator, follow Languages in
[docs/technical.md](../../docs/technical.md).

Edit them with Qt Linguist (`qt6-tools` on most Linux distributions) or any text editor.

## Translating

Contexts are the QML file or C++ class the text comes from (`main` is `main.qml`: the
library, its menus and tabs). Only finished entries are used. Anything unfinished falls back
to English, so a partial translation is fine to send.

- Keep every `%1`, `%2` placeholder, in whatever order the sentence needs.
- `%Ln` entries are plurals: fill in every numerus form your language has, each a whole
  phrase with `%Ln` where the number goes.
- Keep labels short. The screen is narrow, and buttons, tabs and menu items have little room.
- Leave product names as they are: PBookOrbit, BookOrbit, PocketBook, GitHub.
- Dates and numbers are formatted by the app from the locale. Only the units (`%1 MB`) and
  the percent sign (`%1%`) are text to translate.

## System words

Entries with a comment starting with `@`, such as `@Cancel`, are keys into the firmware's
own language files. Left unfinished, they show the firmware's translation and match the rest
of the device. Translate one only when the firmware's text is wrong in this place, too long
or missing: yours then replaces it in this app.

## Sending in a translation

Send your file as a pull request on GitHub.

- One language per pull request, changing only that language's file. Run `make
  translations` first, so it matches the app's current text.
- Say in the description which PocketBook words (the `@` entries) you replaced, and why.
- It's checked to build and looked over in the app before it's merged. A screenshot or two
  of the app in your language helps, from the emulator or a device.
