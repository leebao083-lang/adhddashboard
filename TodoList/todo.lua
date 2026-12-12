-- Winter Arc Todo List
-- Reads the backend-exported TODO1..TODO20 values.
-- Expected example: "☑ 07:00 | Task title" or "☐ 07:00 | Task title".
-- Text and status are handled separately; no checkbox glyph is rendered.

local MAX_TODO = 20
local lastOptions = {}

local function setOption(meter, option, value)
    local key = meter .. ":" .. option
    if lastOptions[key] ~= value then
        SKIN:Bang("!SetOption", meter, option, value)
        lastOptions[key] = value
    end
end

local function setVisible(meter, visible)
    local key = meter .. ":Visible"
    if lastOptions[key] ~= visible then
        if visible then
            SKIN:Bang("!ShowMeter", meter)
        else
            SKIN:Bang("!HideMeter", meter)
        end
        lastOptions[key] = visible
    end
end

local function trim(value)
    return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function isDone(raw)
    -- Detect the backend's checked box and common equivalent checked markers.
    -- Plain-string search avoids Lua-pattern handling of multi-byte UTF-8 glyphs.
    if raw:find("☑", 1, true) then return true end
    if raw:find("✓", 1, true) then return true end
    if raw:find("✔", 1, true) then return true end
    if raw:match("^%s*%[[xX]%]") then return true end

    local upper = raw:upper()
    if upper:match("^%s*DONE[%s|]") then return true end

    return false
end

function Initialize()
    return 0
end

function Update()
    local total = tonumber(SKIN:GetVariable("TOTAL")) or 0
    local visibleCount = 0

    for i = 1, MAX_TODO do
        local raw = trim(SKIN:GetVariable("TODO" .. i) or "")
        local timeValue = raw:match("(%d%d:%d%d)")
        local title = raw:match("%d%d:%d%d%s*|%s*(.*)$")
        local visible = (i <= total and timeValue ~= nil and title ~= nil and title ~= "")

        local timeMeter = "TodoTime" .. i
        local pendingTitleMeter = "TodoTitlePending" .. i
        local doneTitleMeter = "TodoTitleDone" .. i
        local pendingStatusMeter = "TodoStatusPending" .. i
        local doneStatusMeter = "TodoStatusDone" .. i

        if visible then
            visibleCount = visibleCount + 1
            local done = isDone(raw)

            setOption(timeMeter, "Text", timeValue)
            setOption(pendingTitleMeter, "Text", title)
            setOption(doneTitleMeter, "Text", title)

            setVisible(timeMeter, true)
            setVisible(pendingTitleMeter, not done)
            setVisible(doneTitleMeter, done)
            setVisible(pendingStatusMeter, not done)
            setVisible(doneStatusMeter, done)
        else
            setVisible(timeMeter, false)
            setVisible(pendingTitleMeter, false)
            setVisible(doneTitleMeter, false)
            setVisible(pendingStatusMeter, false)
            setVisible(doneStatusMeter, false)
        end
    end

    setVisible("EmptyState", visibleCount == 0)
    SKIN:Bang("!UpdateMeter", "EmptyState")
    SKIN:Bang("!UpdateMeter", "Background")
    SKIN:Bang("!Redraw")
    return 0
end
