# The app's translations, src/i18n/pbookorbit_<language>.ts, built into its resources at
# :/i18n (see Translations in docs/technical.md). make translations updates them from the
# source. Included by the app and the tests that show its text.
TRANSLATIONS += $$files($$PWD/i18n/pbookorbit_*.ts)
CONFIG += lrelease embed_translations
