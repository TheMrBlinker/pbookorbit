#pragma once

#include <QLocale>
#include <QTranslator>

// The app's text in the system's language. Text marked with a system key, as in
// qsTr("Cancel", "@Cancel"), comes from the firmware's language files, as in the firmware's
// own Qt apps, unless the app's translation for the language has its own; everything else
// from the app's translations in src/i18n. Text neither has stays in English, with English
// plurals.
class Translator : public QTranslator
{
public:
    // language is the system's code for it, as currentLang() gives it, e.g. "de"
    explicit Translator(const QString &language, QObject *parent = nullptr);

    QString translate(const char *context, const char *sourceText, const char *disambiguation = nullptr,
                      int n = -1) const override;
    // Never, with the system's language files to draw on
    bool isEmpty() const override { return false; }
    // Whether the app has a translation of its own for the language
    bool hasAppTranslation() const { return !m_app.isEmpty(); }

    // The locale of a system language. Most of the system's codes are ISO 639-1, not all.
    // English is British, day first, as the system's apps show dates.
    static QLocale locale(const QString &language);
    // Whether the system's time format is 12-hour
    static bool twelveHourClock();

private:
    QTranslator m_app;
    QTranslator m_english;
};
