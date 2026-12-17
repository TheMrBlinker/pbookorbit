.pragma library

// Dates and numbers are in the system language's formats: Qt.locale() is its locale (see
// Languages in docs/technical.md).

// The language's short date format ("dd/MM/yyyy" in English, "dd.MM.yy" in German), with
// a four- or two-digit year
function shortDateFormat(yearDigits) {
    const shortFormat = 1 // Locale.ShortFormat, which a library script can't see
    return Qt.locale().dateFormat(shortFormat).replace(/y+/, yearDigits === 2 ? "yy" : "yyyy")
}

// "12/03/1948" from an ISO date, else the year alone ("1948"), else ""
function date(isoDate, year) {
    return isoDate ? Qt.formatDate(new Date(isoDate), shortDateFormat(4)) : (year || "").toString()
}

// "12/03/48 14:05" from an ISO date and time, else "". twelveHour gives "2:05 PM", as the
// system's time format can be set (twelveHourClock).
function dateTime(isoDateTime, twelveHour) {
    return isoDateTime ? Qt.formatDateTime(new Date(isoDateTime),
                                           shortDateFormat(2) + " " + (twelveHour ? "h:mm AP" : "HH:mm"))
                       : ""
}

// "1,234" in English, "1.234" in German; decimals is the digits after the point
function number(n, decimals) {
    return Number(n).toLocaleString(Qt.locale(), "f", decimals || 0)
}

// "13 h 56 min", "45 min", or "" if unknown
function duration(seconds) {
    if (!seconds)
        return ""
    const minutes = Math.max(1, Math.round(seconds / 60))
    const hours = Math.floor(minutes / 60)
    return hours > 0 ? qsTr("%1 h %2 min").arg(hours).arg(minutes % 60) : qsTr("%1 min").arg(minutes)
}

// "EPUB, M4B" from ["epub", "m4b"]
function formats(list) {
    return list.map(format => format.toUpperCase()).join(", ")
}

// Whether text is HTML, as some sources send descriptions, rather than plain text (whose
// line breaks HTML would drop). Only a closing tag of an element descriptions use, or a
// line break tag, counts, so plain text with a stray "<", or "a <b and c>", stays plain.
const htmlTag = /<\/(p|div|span|a|b|i|u|em|strong|ul|ol|li|h[1-6]|blockquote)\s*>|<br\s*\/?>/i
function isHtml(text) {
    return htmlTag.test(text || "")
}

// "1.9 MB", "820 KB" or "1.1 GB"
function fileSize(bytes) {
    return bytes >= 1024 * 1024 * 1024 ? qsTr("%1 GB").arg(number(bytes / (1024 * 1024 * 1024), 1))
         : bytes >= 1024 * 1024 ? qsTr("%1 MB").arg(number(bytes / (1024 * 1024), 1))
         : qsTr("%1 KB").arg(number(Math.max(1, Math.round(bytes / 1024))))
}

// "45%", or as the language writes it ("45 %" in French)
function percent(n) {
    return qsTr("%1%").arg(number(n))
}
