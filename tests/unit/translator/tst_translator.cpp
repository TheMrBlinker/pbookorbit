#include <QCoreApplication>
#include <QTest>
#include <memory>

#include "core/translator.h"
#include "fakeinkview.h"

// The app's text in the system's language, asked for as qsTr() asks: text with a system key
// from the firmware's language file (FakeInkview's langTexts), the rest from the app's own
// translations, and English when neither has it
class TestTranslator : public QObject
{
    Q_OBJECT

private slots:
    void init()
    {
        m_inkview.langTexts.clear();
    }

    void cleanup()
    {
        m_translator.reset();
    }

    void systemKeysComeFromTheLanguageFile()
    {
        m_inkview.langTexts.insert("@Cancel", "Abbrechen");
        install("de");

        QCOMPARE(translated("main", "Cancel", "@Cancel"), QString("Abbrechen"));
    }

    // Where the system's text isn't good enough, the app's translation has its own. The
    // test's German (i18n/pbookorbit_de.ts) replaces Delete's, and leaves Cancel unfinished.
    void theAppsTranslationCanReplaceTheSystems()
    {
        m_inkview.langTexts.insert("@Delete", "Löschen");
        m_inkview.langTexts.insert("@Cancel", "Abbrechen");
        install("de");

        QCOMPARE(translated("main", "Delete", "@Delete"), QString("Entfernen"));
        QCOMPARE(translated("main", "Cancel", "@Cancel"), QString("Abbrechen"));
    }

    // Some keys are missing from older firmware, and some language files leave them empty
    void englishWhenTheLanguageFileHasNoText()
    {
        m_inkview.langTexts.insert("@SortBy", "");
        install("fr");

        QCOMPARE(translated("main", "Sort by", "@SortBy"), QString("Sort by"));
        QCOMPARE(translated("main", "Cancel", "@Cancel"), QString("Cancel"));
    }

    // The source text is English. Its file has only the plural forms, which other
    // languages fall back to until their translation has them. The count is written as
    // the language writes numbers.
    void englishPlurals_data()
    {
        QTest::addColumn<QString>("language");
        QTest::addColumn<QString>("thousands");
        QTest::newRow("English") << "en" << "1,234 books";
        QTest::newRow("a language whose translation lacks them") << "de" << "1.234 books";
        QTest::newRow("a language with no translation yet") << "fr" << "1\u202f234 books";
    }
    void englishPlurals()
    {
        QFETCH(QString, language);
        QFETCH(QString, thousands);
        install(language);

        QCOMPARE(translated("GroupRow", "%Ln book(s)", nullptr, 1), QString("1 book"));
        QCOMPARE(translated("GroupRow", "%Ln book(s)", nullptr, 3), QString("3 books"));
        QCOMPARE(translated("GroupRow", "%Ln book(s)", nullptr, 1234), thousands);
        QCOMPARE(translated("main", "Sign out"), QString("Sign out"));
    }

    // The system's language codes, as currentLang() gives them, and the language files'
    // own names say they are
    void localeOfEachLanguage_data()
    {
        QTest::addColumn<QString>("language");
        QTest::addColumn<QString>("locale");
        QTest::newRow("English") << "en" << "en_GB";
        QTest::newRow("German") << "de" << "de_DE";
        QTest::newRow("Armenian") << "am" << "hy_AM";
        QTest::newRow("Simplified Chinese") << "ch" << "zh_CN";
        QTest::newRow("Traditional Chinese") << "zh" << "zh_TW";
        QTest::newRow("Georgian") << "gr" << "ka_GE";
        QTest::newRow("Greek") << "el" << "el_GR";
        QTest::newRow("Norwegian") << "no" << "nb_NO";
    }
    void localeOfEachLanguage()
    {
        QFETCH(QString, language);
        QFETCH(QString, locale);
        QCOMPARE(Translator::locale(language).name(), locale);
    }

private:
    // As main.cpp does
    void install(const QString &language)
    {
        QLocale::setDefault(Translator::locale(language));
        m_translator = std::make_unique<Translator>(language);
        QCoreApplication::installTranslator(m_translator.get());
    }

    static QString translated(const char *context, const char *text, const char *key = nullptr, int n = -1)
    {
        return QCoreApplication::translate(context, text, key, n);
    }

    FakeInkview m_inkview;
    std::unique_ptr<Translator> m_translator;
};

QTEST_GUILESS_MAIN(TestTranslator)
#include "tst_translator.moc"
