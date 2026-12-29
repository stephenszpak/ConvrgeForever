-- What players read stays short: a description is two lines on a card at the window's smallest size (some 75
-- letters a line there), a switch's label one line. Say what it does, not how; the details go in the README.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local TWO, ONE = 140, 75
local long = {}
local function Check(where, text, most)
    if type(text) ~= "string" then return end
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    for part in (text .. "\n"):gmatch("(.-)\n") do
        if #part > most then long[#long + 1] = ("%s (%d, at most %d): %s"):format(where, #part, most, part) end
    end
    local _, lines = text:gsub("\n", "")
    if lines > 1 then long[#long + 1] = where .. ": more than two lines" end
end
for _, key in ipairs(CF.moduleOrder) do
    local m = CF.modules[key]
    Check(key .. " description", m.description, TWO)
    for _, f in ipairs(m.features or {}) do
        local at = key .. "/" .. f.key
        Check(at .. " label", f.label, 40)
        Check(at .. " tip", f.tip, TWO)
        for _, o in ipairs(f.options or {}) do
            Check(at .. "/" .. (o.key or o.kind) .. " label", o.label, o.kind == "note" and TWO or ONE)
            Check(at .. "/" .. (o.key or o.kind) .. " tip", o.tip, TWO)
        end
    end
end
assert(#long == 0, table.concat(long, "\n"))
