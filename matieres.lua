local refreshSeconds = 5

local monitor, monitorSide = peripheral.find("monitor")
if monitor then
    monitor.setTextScale(1.5)
    term.redirect(monitor)
end

-- A name without a namespace matches that item name from any mod.
local materials = {
    { "Raw Iron", { "raw_iron" } },
    { "Raw Copper", { "raw_copper" } },
    { "Raw Gold", { "raw_gold" } },
    { "Coal", { "minecraft:coal" } },
    { "Redstone", { "minecraft:redstone" } },
    { "Lapis Lazuli", { "minecraft:lapis_lazuli" } },
    { "Emerald", { "minecraft:emerald" } },
    { "Diamond", { "minecraft:diamond" } },
    { "Quartz", { "minecraft:quartz" } },
    { "Raw Tin", { "raw_tin" } },
    { "Raw Lead", { "raw_lead" } },
    { "Raw Antimony", { "raw_antimony" } },
    { "Raw Nickel", { "raw_nickel" } },
    { "Raw Platinum", { "raw_platinum" } },
    { "Raw Iridium", { "raw_iridium" } },
    { "Raw Titanium", { "raw_titanium" } },
    { "Raw Tungsten", { "raw_tungsten" } },
    { "Raw Uranium", { "raw_uranium" } },
}

local function readMaterials()
    local bridge = peripheral.find("meBridge") or peripheral.find("me_bridge")
    if not bridge then
        return nil, "ME Bridge not found"
    end

    if bridge.isOnline then
        local ok, online = pcall(bridge.isOnline)
        if not ok or not online then
            return nil, "ME network is offline"
        end
    end

    local ok, items, err
    if bridge.listItems then
        ok, items, err = pcall(bridge.listItems)
    elseif bridge.getItems then
        ok, items, err = pcall(bridge.getItems, {})
    else
        return nil, "Unsupported ME Bridge API"
    end
    if not ok or type(items) ~= "table" then
        return nil, "Unable to read items: " .. tostring(err or items)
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
    local exact = string.format("%.0f", amount)
    exact = exact:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    if exact:sub(1, 1) == "," then
        exact = exact:sub(2)
    end

    local suffix, divisor
    if amount >= 1000000000 then
        suffix, divisor = "G", 1000000000
    elseif amount >= 1000000 then
        suffix, divisor = "M", 1000000
    elseif amount >= 1000 then
        suffix, divisor = "k", 1000
    else
        return exact
    end
    local short = string.format("%.2f", amount / divisor):gsub("0+$", ""):gsub("%.$", "")
    return short .. suffix .. " (" .. exact .. ")"
end

local offset = 0
local totals, errorMessage = readMaterials()
local useColors = term.isColor()

local function setColors(textColor, backgroundColor)
    if useColors then
        term.setTextColor(textColor)
        term.setBackgroundColor(backgroundColor or colors.black)
    end
end

local function writeLine(row, text, textColor, backgroundColor)
    local width = term.getSize()
    setColors(textColor, backgroundColor)
    term.setCursorPos(1, row)
    term.write(text:sub(1, width))
    setColors(colors.white)
end

local function writeCentered(row, text, textColor)
    local width = term.getSize()
    local clipped = text:sub(1, width)
    local padding = math.max(0, math.floor((width - #clipped) / 2))
    writeLine(row, string.rep(" ", padding) .. clipped, textColor)
end

local function draw()
    local width, height = term.getSize()
    setColors(colors.white, colors.black)
    term.clear()
    writeCentered(1, "AE2 RAW MATERIALS", colors.cyan)

    if errorMessage then
        if height > 1 then
            writeCentered(2, "NETWORK STATUS", colors.lightBlue)
        end
        if height > 2 then
            writeLine(3, errorMessage, colors.red)
        elseif height > 1 then
            writeLine(2, errorMessage, colors.red)
        end
        setColors(colors.white)
        return
    end

    if height > 1 then
        setColors(colors.white, colors.gray)
        term.setCursorPos(1, 2)
        term.write(string.rep(" ", width))
        term.setCursorPos(2, 2)
        term.write("MATERIAL")
        local heading = "IN STOCK"
        term.setCursorPos(math.max(1, width - #heading + 1), 2)
        term.write(heading:sub(1, width))
        setColors(colors.white)
    end

    local visible = math.max(0, height - 3)
    offset = math.max(0, math.min(offset, #materials - visible))
    for row = 1, math.min(visible, #materials) do
        local i = row + offset
        local y = row + 2
        local amount = formatAmount(totals[i])
        local amountX = math.max(1, width - #amount + 1)
        local nameWidth = math.max(0, amountX - 2)

        setColors(colors.white)
        term.setCursorPos(2, y)
        term.write(materials[i][1]:sub(1, nameWidth))
        setColors(colors.lime)
        term.setCursorPos(amountX, y)
        term.write(amount:sub(1, width - amountX + 1))
        setColors(colors.white)
    end

    if height > 2 then
        local first = visible > 0 and offset + 1 or 0
        local last = math.min(#materials, offset + visible)
        local controls = monitor and "UP/DOWN - TAP TOP/BOTTOM" or "UP/DOWN TO SCROLL"
        local footer = string.format(
            "%02d-%02d / %02d   %s",
            first,
            last,
            #materials,
            controls
        )
        writeCentered(height, footer, colors.lightGray)
    end
end

draw()
local timer = os.startTimer(refreshSeconds)
while true do
    local event, value, x, y = os.pullEvent()
    if event == "timer" and value == timer then
        totals, errorMessage = readMaterials()
        draw()
        timer = os.startTimer(refreshSeconds)
    elseif event == "key" and (value == keys.up or value == keys.down) then
        offset = offset + (value == keys.up and -1 or 1)
        draw()
    elseif event == "monitor_touch" and value == monitorSide then
        local _, height = term.getSize()
        local step = math.max(1, height - 3)
        offset = offset + (y <= height / 2 and -step or step)
        draw()
    elseif event == "term_resize" then
        draw()
    end
end
