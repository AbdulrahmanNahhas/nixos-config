local catalog = require("./catalog.luau")

local back = {
    id = "menu:back", title = "Back", glyph = "arrow-left", query = "", score = 1000,
}

function onQuery(text)
    local query = noctalia.string.trim(text)
    if query == "" then
        local rows = {
            { id = "menu:search", title = "Search actions", glyph = "search", query = "all" },
        }
        for _, group in ipairs(catalog.groups) do
            table.insert(rows, {
                id = "menu:" .. group.id,
                title = group.label,
                subtitle = group.description,
                glyph = group.icon,
                query = group.id ~= "applications" and group.id or nil,
            })
        end
        launcher.setResults(text, rows)
        return
    end

    local first, rest = string.match(query, "^(%S+)%s*(.*)$")
    if first == "all" or (catalog.groupsById[first] and first ~= "applications") then
        local group = first ~= "all" and first or nil
        local rows = catalog.results(rest, { group = group })
        table.insert(rows, 1, back)
        launcher.setResults(text, rows)
    else
        launcher.setResults(text, catalog.results(query, {}))
    end
end

function onActivate(id)
    if id == "menu:applications" then
        noctalia.runAsync({ "shadow", "menu", "applications" })
    else
        catalog.activate(id)
    end
end
