local raw, readError = noctalia.readFile("catalog.json")
assert(raw, readError)
local catalog, parseError = noctalia.json.decode(raw)
assert(catalog, parseError)

local groupsById = {}
local actionsById = {}

local function words(text)
    local result = {}
    for word in string.gmatch(string.lower(text), "%w+") do
        table.insert(result, word)
    end
    return result
end

local function startsWith(text, prefix)
    return string.sub(text, 1, #prefix) == prefix
end

local function wordScore(query, candidates, exact, prefix)
    for _, candidate in ipairs(candidates) do
        if candidate == query then
            return exact
        end
    end
    for _, candidate in ipairs(candidates) do
        if startsWith(candidate, query) then
            return prefix
        end
    end
    return 0
end

for _, group in ipairs(catalog.groups) do
    groupsById[group.id] = group
end

for _, action in ipairs(catalog.actions) do
    local group = assert(groupsById[action.group], action.group)
    action.title = string.lower(action.label)
    action.titleWords = words(action.title)
    action.keywords = words(action.id .. " " .. (action.aliases or ""))
    action.categoryWords = words(group.label .. " " .. group.id)
    actionsById[action.id] = action
end

local function score(action, query, tokens)
    if action.title == query then
        return 160
    end
    if startsWith(action.title, query) then
        return 120
    end
    if #query == 1 then
        return nil
    end

    local total = 0
    for _, token in ipairs(tokens) do
        local matched = math.max(
            wordScore(token, action.titleWords, 80, 64),
            wordScore(token, action.keywords, 56, 40),
            wordScore(token, action.categoryWords, 24, 12)
        )
        if matched == 0 then
            return nil
        end
        total = total + matched
    end
    return total / #tokens
end

local function results(text, options)
    local query = string.lower(noctalia.string.trim(text))
    local tokens = words(query)
    local matches = {}
    if #tokens == 0 and (query ~= "" or options.global) then
        return matches
    end

    for index, action in ipairs(catalog.actions) do
        if not options.group or action.group == options.group then
            local rank = #tokens == 0 and 0 or score(action, query, tokens)
            if rank ~= nil then
                -- In Noctalia 5.6 fuzzy app-name hits start near 3000 and
                -- app-name prefixes near 3500. Put strong action hits between.
                if options.global and #query > 1 and rank >= 64 then
                    rank = 3200 + rank
                end
                table.insert(matches, {
                    index = index,
                    id = action.id,
                    title = action.label,
                    subtitle = action.description,
                    glyph = action.glyph,
                    score = rank,
                })
            end
        end
    end
    table.sort(matches, function(left, right)
        if left.score == right.score then
            return left.index < right.index
        end
        return left.score > right.score
    end)
    if options.global then
        for index = #matches, 7, -1 do
            matches[index] = nil
        end
    end
    return matches
end

local function activate(id)
    if actionsById[id] then
        noctalia.runAsync({ "shadow", "menu-run", id })
    end
end

return {
    groups = catalog.groups,
    groupsById = groupsById,
    results = results,
    activate = activate,
}
