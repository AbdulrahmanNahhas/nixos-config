local catalog = require("./catalog.luau")

function onQuery(text)
    launcher.setResults(text, catalog.results(text, {}))
end

onActivate = catalog.activate
