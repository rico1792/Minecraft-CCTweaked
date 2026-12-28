local refreshSeconds = 5

-- A name without a namespace matches that item name from any mod.
local materials = {
    { "Fer brut",       { "raw_iron" } },
    { "Cuivre brut",    { "raw_copper" } },
    { "Or brut",        { "raw_gold" } },
    { "Charbon",        { "minecraft:coal" } },
    { "Redstone",       { "minecraft:redstone" } },
    { "Lapis-lazuli",   { "minecraft:lapis_lazuli" } },
    { "Emeraude",       { "minecraft:emerald" } },
    { "Diamant",        { "minecraft:diamond" } },
    { "Quartz",         { "minecraft:quartz" } },
    { "Etain brut",     { "raw_tin" } },
    { "Plomb brut",     { "raw_lead" } },
    { "Antimoine brut", { "raw_antimony" } },
    { "Nickel brut",    { "raw_nickel" } },
    { "Platine brut",   { "raw_platinum" } },
    { "Iridium brut",   { "raw_iridium" } },
    { "Titane brut",    { "raw_titanium" } },
    { "Tungstene brut", { "raw_tungsten" } },
    { "Uranium brut",   { "raw_uranium" } },
}

local function readMaterials()
    local bridge = peripheral.find("meBridge") or peripheral.find("me_bridge")
    if not bridge then
        return nil, "ME Bridge introuvable"
    end

    if bridge.isOnline then
        local ok, online = pcall(bridge.isOnline)
        if not ok or not online then
            return nil, "Reseau ME hors ligne"
        end
    end

    local ok, items, err
    if bridge.listItems then
        ok, items, err = pcall(bridge.listItems)
    elseif bridge.getItems then
        ok, items, err = pcall(bridge.getItems, {})
    else
        return nil, "API ME Bridge non prise en charge"
    end
    if not ok or type(items) ~= "table" then
        return nil, "Lecture impossible: " .. tostring(err or items)
    end

    local totals = {}
    for i = 1, #materials do totals[i] = 0 end
    for _, item in pairs(items) do
        if type(item.name) == "string" then
            local path = item.name:match("^[^:]+:(.+)$")
            for i, material in ipairs(materials) do
                for _, id in ipairs(material[2]) do
                    if item.name == id or path == id then
                        totals[i] = totals[i] + (item.amount or item.count or 0)
                        break
                    end
                end
            end
        end
    end
    return totals
end

local function formatAmount(amount)
    local suffix, divisor
    if amount >= 1000000000 then
        suffix, divisor = "G", 1000000000
    elseif amount >= 1000000 then
        suffix, divisor = "M", 1000000
    elseif amount >= 1000 then
        suffix, divisor = "k", 1000
    else
        return tostring(amount)
    end
    local short = string.format("%.2f", amount / divisor):gsub("0+$", ""):gsub("%.$", "")
    return short .. suffix .. " (" .. tostring(amount) .. ")"
end

local offset = 0
local totals, errorMessage = readMaterials()

local function draw()
    local width, height = term.getSize()
    term.clear()
    term.setCursorPos(1, 1)
    term.write(("AE2 - Matieres (fleches haut/bas)"):sub(1, width))
    if errorMessage then
        if height > 1 then
            term.setCursorPos(1, 2)
            term.write(errorMessage:sub(1, width))
        end
        return
    end

    local visible = math.max(0, height - 1)
    offset = math.max(0, math.min(offset, #materials - visible))
    for row = 1, math.min(visible, #materials) do
        local i = row + offset
        term.setCursorPos(1, row + 1)
        term.write((materials[i][1] .. " - " .. formatAmount(totals[i])):sub(1, width))
    end
end

draw()
local timer = os.startTimer(refreshSeconds)
while true do
    local event, value = os.pullEvent()
    if event == "timer" and value == timer then
        totals, errorMessage = readMaterials()
        draw()
        timer = os.startTimer(refreshSeconds)
    elseif event == "key" and (value == keys.up or value == keys.down) then
        offset = offset + (value == keys.up and -1 or 1)
        draw()
    elseif event == "term_resize" then
        draw()
    end
end
