import QtQuick
import "../helpers"

// The filter menu's language, chosen in a window of its own. The server's books are in English, German (stored as "de"
// and as "ger") and French, most of them English. A language is one choice however the
// server stores it, named in itself, and filters every list as the content type does:
// the server's lists by a language rule, the downloaded books by their own language, and
// series by their books'. It's kept until signing out.
AppTestCase {
    name: "LanguageFilter"

    readonly property string languages: "/api/v1/metadata/languages"

    function serveLanguages() {
        fakeServer.respondJson("GET", languages, 200, [{name: "en"}, {name: "de"}, {name: "fr"}, {name: "ger"}])
    }

    function openMixedLibrary(options) {
        serveLanguages()
        // The German books
        fakeServer.respond("POST", "/api/v1/libraries/1/books", 200, "libraries/mixed-ebooks.json",
                           {filter: {rules: [{field: "language"}]}})
        openLibrary("libraries/mixed.json", "libraries/mixed-jump-buckets.json", options)
        tryVerify(() => titlesIn(find("bookList")) === "Dune, Neuromancer, The Martian", 5000, "the whole library")
    }

    function openFilter() {
        tap("filterButton", find("bookList"))
        return find("filterMenu")
    }

    // Opens the language window from the filter menu
    function openLanguages() {
        tap("languageItem", openFilter())
        const dialog = find("languageDialog")
        tryVerify(() => dialog.visible, 5000, "the language window opens")
        return dialog
    }

    function chooseLanguage(name) {
        tap("language " + name, openLanguages())
    }

    // The language rule of the latest query for the library's books, or null. Lookups of
    // a page's other records have no sort.
    function lastLanguageRule() {
        const requests = fakeServer.requests.filter(r => r.method === "POST" && r.path === "/api/v1/libraries/1/books"
                                                         && r.body.sort)
        const last = requests[requests.length - 1]
        const rules = last && last.body.filter ? last.body.filter.rules : []
        return rules.find(rule => rule.field === "language") || null
    }

    function optionNames(dialog) {
        return dialog.options.map(option => option.name).join(", ")
    }

    function test_theWindowListsTheServersLanguages() {
        openMixedLibrary()
        tryVerify(() => bookOrbit.languages.length === 3, 5000, "the languages are fetched")

        const menu = openFilter()
        compare(find("languageItem", menu).value, "All", "the menu says what's chosen")
        tap("languageItem", menu)

        const dialog = find("languageDialog")
        verify(dialog.visible, "the language window opens")
        verify(!menu.visible, "in place of the menu")
        compare(optionNames(dialog), "All languages, English, Deutsch, Français",
                "every language, then the commonest first, German once")
        verify(find("language All languages", dialog).checked, "every language to start with")
        verify(!dialog.pageButtons.visible, "all in view")
    }

    function test_cancelOrATapOutsideLeavesTheLanguage() {
        openMixedLibrary()
        tryVerify(() => bookOrbit.languages.length === 3, 5000, "the languages are fetched")

        const dialog = openLanguages()
        tap("cancelLanguage", dialog)
        verify(!dialog.visible, "Cancel closes it")

        openLanguages()
        mouseClick(dialog, 5, 5)
        verify(!dialog.visible, "so does a tap outside")
        compare(find("filterButton", find("bookList")).text, "All titles")
    }

    // More than fit the screen: the window stays within it and scrolls, the page keys page
    // it, and it opens with the chosen language in view
    function test_manyLanguagesScroll() {
        const codes = ["en", "de", "fr", "es", "it", "nl", "sv", "da", "fi", "pl", "cs", "hu", "tr", "ro", "el",
                       "ru", "uk", "ja", "ko", "zh", "ar", "he", "hr", "sk", "bg"]
        openMixedLibrary()
        fakeServer.respondJson("GET", languages, 200, codes.map(code => ({name: code})))
        bookOrbit.loadLanguages()
        tryVerify(() => bookOrbit.languages.length === codes.length, 5000, "the languages are fetched")
        compare(bookOrbit.languages[3].name, "Español", "without a country")

        const dialog = openLanguages()
        const list = find("languageList", dialog)
        const panel = find("languagePanel", dialog)
        verify(panel.y > 0 && panel.y + panel.height < dialog.height, "within the screen")
        verify(dialog.pageButtons.visible, "with page buttons")
        compare(list.contentY, 0)

        keyClick(Qt.Key_PageDown)
        verify(list.contentY > 0, "the page keys page it")
        for (let i = 0; i < 10; i++)
            keyClick(Qt.Key_PageDown)
        const last = bookOrbit.languages[codes.length - 1].name
        tap("language " + last, dialog)
        tryCompare(find("filterButton", find("bookList")), "text", last)

        openLanguages()
        verify(list.contentY > 0, "opens at the chosen language")
        verify(find("language " + last, dialog).checked)
    }

    function test_choosingALanguageAsksTheServerForIt() {
        openMixedLibrary()
        tryVerify(() => bookOrbit.languages.length === 3, 5000, "the languages are fetched")

        chooseLanguage("Deutsch")

        tryVerify(() => titlesIn(find("bookList")) === "Dune, Neuromancer", 5000, "the German books")
        const rule = lastLanguageRule()
        compare(rule.operator, "includesAny")
        compare(Array.from(rule.value), ["de", "ger"], "however the server stores German")
        compare(find("filterButton", find("bookList")).text, "Deutsch")
        verify(!find("languageDialog").visible, "the window closes")
        const menu = openFilter()
        compare(find("languageItem", menu).value, "Deutsch", "the menu names it")
        tap("languageItem", menu)
        verify(find("language Deutsch", find("languageDialog")).checked, "Deutsch is ticked")
    }

    function test_withAContentTypeTheButtonNamesBoth() {
        openMixedLibrary()
        tryVerify(() => bookOrbit.languages.length === 3, 5000, "the languages are fetched")
        chooseLanguage("Deutsch")

        tap("Audiobooks", openFilter())

        tryCompare(find("filterButton", find("bookList")), "text", "Ebooks · Deutsch")
    }

    function test_theLanguageIsKeptWhenTheAppStartsAgain() {
        openMixedLibrary()
        tryVerify(() => bookOrbit.languages.length === 3, 5000, "the languages are fetched")
        chooseLanguage("Deutsch")
        tryVerify(() => titlesIn(find("bookList")) === "Dune, Neuromancer", 5000, "the German books")

        reopen()

        tryVerify(() => titlesIn(find("bookList")) === "Dune, Neuromancer", 5000, "still the German books")
        compare(find("filterButton", find("bookList")).text, "Deutsch")
        verify(lastLanguageRule() !== null, "asked for by language")
    }

    function test_allLanguagesListsEveryBookAgain() {
        openMixedLibrary()
        tryVerify(() => bookOrbit.languages.length === 3, 5000, "the languages are fetched")
        chooseLanguage("Deutsch")
        tryVerify(() => titlesIn(find("bookList")) === "Dune, Neuromancer", 5000, "the German books")

        chooseLanguage("All languages")

        tryVerify(() => titlesIn(find("bookList")) === "Dune, Neuromancer, The Martian", 5000, "every book")
        compare(lastLanguageRule(), null, "no language rule")
        compare(find("filterButton", find("bookList")).text, "All titles")
    }

    // Not books the server lists here, whose records would replace these
    function test_downloadedBooksAreFilteredByTheirLanguage() {
        openMixedLibrary({books: [
            {id: 101, title: "Dune", authors: ["Frank Herbert"], formats: ["epub"], language: "de", file: "Dune.epub"},
            {id: 103, title: "Neuromancer", authors: ["William Gibson"], formats: ["epub"], language: "en",
             file: "Neuromancer.epub"},
        ]})
        tryVerify(() => bookOrbit.languages.length === 3, 5000, "the languages are fetched")
        tap("downloadedOnly", openFilter())
        tryVerify(() => titlesIn(find("bookList")) === "Dune, Neuromancer", 5000, "both downloads")
        tap("filterButton", find("bookList"))

        chooseLanguage("Deutsch")

        tryVerify(() => titlesIn(find("bookList")) === "Dune", 5000, "only the German download")
    }

    // Only series with books in the language, counting just those. Children of Dune is an
    // English ebook and a German audiobook; Leviathan Wakes is stored as "ger".
    function test_seriesAreFilteredByTheirBooksLanguage() {
        openMixedLibrary()
        fakeServer.respond("GET", "/api/v1/series", 200, "series/list.json")
        fakeServer.respond("POST", everyLibrary, 200, "series/books-languages.json", {filter: {rules: [{field: "series"}]}})
        tryVerify(() => bookOrbit.languages.length === 3, 5000, "the languages are fetched")
        tap("SeriesTab")
        tryVerify(() => groupRows("seriesPage") === "Dune (3), Hyperion Cantos (1), The Expanse (2)", 5000,
                  groupRows("seriesPage"))

        tap("filterButton", find("seriesPage"))
        tap("languageItem", find("filterMenu"))
        tap("language Deutsch", find("languageDialog"))

        tryVerify(() => groupRows("seriesPage") === "Dune (1), The Expanse (1)", 5000, groupRows("seriesPage"))
    }

    // A server with one language, or without the list, offers no choice
    function test_noChoiceWithoutSeveralLanguages() {
        fakeServer.respondJson("GET", languages, 200, [{name: "en"}])
        openLibrary("libraries/mixed.json", "libraries/mixed-jump-buckets.json")
        tryVerify(() => titlesIn(find("bookList")) === "Dune, Neuromancer, The Martian", 5000, "the whole library")
        tryVerify(() => fakeServer.requests.some(r => r.path === languages), 5000, "the languages are asked for")

        const menu = openFilter()

        verify(!find("languageItem", menu).visible, "no Language row")
    }
}
