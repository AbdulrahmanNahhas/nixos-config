local catalog = require("./catalog.luau")

function onQuery(text)
    launcher.setResults(text, catalog.results(text, { global = true }))
end

onActivate = catalog.activate
