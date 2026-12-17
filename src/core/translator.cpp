#include "translator.h"

#include <inkview.h>
#include <cstring>

Translator::Translator(const QString &language, QObject *parent)
    : QTranslator(parent)
{
    // :/i18n/pbookorbit_<language>.qm, built from src/i18n. English, which has only the
    // plural forms, covers text the language's lacks.
    (void)m_app.load(locale(language), "pbookorbit", "_", ":/i18n");
    (void)m_english.load(":/i18n/pbookorbit_en.qm");
}

QString Translator::translate(const char *context, const char *sourceText, const char *disambiguation, int n) const
{
    // The app's own first, so a translator can replace the system's text for a key
    const QString own = m_app.translate(context, sourceText, disambiguation, n);
    if (!own.isNull())
        return own;

    // GetLangText() gives back the key itself when the language file lacks it, and some
    // files have keys with no text
    if (disambiguation && disambiguation[0] == '@') {
        const char *text = GetLangText(disambiguation);
        if (text && *text && strcmp(text, disambiguation) != 0)
            return QString::fromUtf8(text);
    }
    return m_english.translate(context, sourceText, disambiguation, n);
}

QLocale Translator::locale(const QString &language)
{
    // The language files' own names say which these are
    if (language == "am")
        return QLocale(QLocale::Armenian);
    if (language == "ch")
        return QLocale(QLocale::Chinese, QLocale::SimplifiedHanScript, QLocale::China);
    if (language == "zh")
        return QLocale(QLocale::Chinese, QLocale::TraditionalHanScript, QLocale::Taiwan);
    if (language == "gr")
        return QLocale(QLocale::Georgian);
    if (language == "no")
        return QLocale(QLocale::NorwegianBokmal);
    if (language == "en")
        return QLocale(QLocale::English, QLocale::UnitedKingdom);
    return QLocale(language);
}

bool Translator::twelveHourClock()
{
    // 1 for 12-hour, as inkview's own time formats read it
    iconfig *config = OpenConfig(GLOBALCONFIGFILE, nullptr);
    if (!config)
        return false;
    const bool twelveHour = ReadInt(config, "timeformat", 0) == 1;
    CloseConfigNoSave(config);
    return twelveHour;
}
