import QtQuick
import "../helpers"

// The filter menu's languages. The server's books are in English, German (stored as "de"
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

    function chooseLanguage(name) {
        tap("language " + name, openFilter())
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

    function shownLanguages(menu) {
        const names = []
        for (const name of ["All languages", "English", "Deutsch", "Français"]) {
            const item = find("language " + name, menu)
            if (item && item.visible)
                names.push(item.y + ":" + name)
        }
        return names.sort((a, b) => parseFloat(a) - parseFloat(b)).map(entry => entry.split(":")[1]).join(", ")
    }

    function test_theMenuListsTheServersLanguages() {
        openMixedLibrary()
        tryVerify(() => bookOrbit.languages.length === 3, 5000, "the languages are fetched")

        const menu = openFilter()

        verify(find("languages heading", menu).visible, "a Language heading")
        compare(shownLanguages(menu), "All languages, English, Deutsch, Français",
                "every language, then the commonest first, German once")
        verify(find("language All languages", menu).checked, "every language to start with")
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
        verify(!find("filterMenu").visible, "the menu closes")
        verify(find("language Deutsch", openFilter()).checked, "Deutsch is ticked")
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
        tap("language Deutsch", find("filterMenu"))

        tryVerify(() => groupRows("seriesPage") === "Dune (1), The Expanse (1)", 5000, groupRows("seriesPage"))
    }

    // A server with one language, or without the list, offers no choice
    function test_noChoiceWithoutSeveralLanguages() {
        fakeServer.respondJson("GET", languages, 200, [{name: "en"}])
        openLibrary("libraries/mixed.json", "libraries/mixed-jump-buckets.json")
        tryVerify(() => titlesIn(find("bookList")) === "Dune, Neuromancer, The Martian", 5000, "the whole library")
        tryVerify(() => fakeServer.requests.some(r => r.path === languages), 5000, "the languages are asked for")

        const menu = openFilter()

        verify(!find("languages heading", menu).visible, "no Language heading")
    }
}
