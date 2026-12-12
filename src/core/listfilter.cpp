#include "core/listfilter.h"
#include "core/database.h"
#include "core/session.h"

ListFilter::ListFilter(Session *session, Database *database, QObject *parent)
    : QObject(parent)
    , m_database(database)
{
    // Saved as what's hidden, so a missing setting shows everything
    m_ebooks = !m_database->flag("hideEbooks");
    m_audiobooks = !m_database->flag("hideAudiobooks");
    m_downloadedOnly = m_database->flag("downloadedOnly");
    m_languages = m_database->list("languages");
    m_languageName = m_languages.isEmpty() ? QString() : m_database->text("languageName");

    // The next user starts with everything
    connect(session, &Session::signedOut, this, [this]() {
        if (m_ebooks && m_audiobooks && !m_downloadedOnly && m_languages.isEmpty())
            return;
        m_ebooks = true;
        m_audiobooks = true;
        m_downloadedOnly = false;
        m_languages.clear();
        m_languageName.clear();
        save();
    });
}

ListFilter::ListFilter(QObject *parent)
    : QObject(parent)
{
}

void ListFilter::showContent(const QString &kind, bool on)
{
    bool &shown = kind == "ebook" ? m_ebooks : m_audiobooks;
    const bool other = kind == "ebook" ? m_audiobooks : m_ebooks;
    if (shown == on || (!on && !other))
        return;
    shown = on;
    save();
}

void ListFilter::setDownloadedOnly(bool on)
{
    if (on == m_downloadedOnly)
        return;
    m_downloadedOnly = on;
    save();
}

void ListFilter::setLanguage(const QString &name, const QStringList &values)
{
    const QString shownName = values.isEmpty() ? QString() : name;
    if (values == m_languages && shownName == m_languageName)
        return;
    m_languages = values;
    m_languageName = shownName;
    save();
}

void ListFilter::copy(ListFilter *other)
{
    if (!other || (m_ebooks == other->m_ebooks && m_audiobooks == other->m_audiobooks
                   && m_downloadedOnly == other->m_downloadedOnly
                   && m_languages == other->m_languages && m_languageName == other->m_languageName))
        return;
    m_ebooks = other->m_ebooks;
    m_audiobooks = other->m_audiobooks;
    m_downloadedOnly = other->m_downloadedOnly;
    m_languages = other->m_languages;
    m_languageName = other->m_languageName;
    save();
}

void ListFilter::save()
{
    if (!m_database) {
        emit changed();
        return;
    }
    m_database->setFlag("hideEbooks", !m_ebooks);
    m_database->setFlag("hideAudiobooks", !m_audiobooks);
    m_database->setFlag("downloadedOnly", m_downloadedOnly);
    m_database->setList("languages", m_languages);
    m_database->setText("languageName", m_languageName);
    emit changed();
}
