-- Winter Arc Todo List
-- Parses the existing TODO1..TODO20 variables exported by dashboard.inc.
-- Each value has the form: "☑ 07:00 | Task title" or "☐ 07:00 | Task title".

local MAX_TODO = 20
local lastOptions = {}

local COLOR_TASK = "226,226,226,255"
local COLOR_TIME = "118,118,118,255"
local COLOR_STATUS = "118,118,118,255"
local COLOR_DONE = "88,88,88,255"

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

function Initialize()
    return 0
end

function Update()
    local total = tonumber(SKIN:GetVariable("TOTAL")) or 0
    local visibleCount = 0

    for i = 1, MAX_TODO do
        local raw = trim(SKIN:GetVariable("TODO" .. i) or "")
        local timeValue, title, marker

        if i <= total and raw ~= "" then
            marker, timeValue, title = raw:match("^(%S+)%s+(%d%d:%d%d)%s*|%s*(.*)$")
        end

        local visible = (i <= total and timeValue ~= nil and title ~= nil)
        local timeMeter = "TodoTime" .. i
        local titleMeter = "TodoTitle" .. i
        local statusMeter = "TodoStatus" .. i

        if visible then
            visibleCount = visibleCount + 1
            local done = marker == "☑"
            local rowColor = done and COLOR_DONE or COLOR_TASK
            local timeColor = done and COLOR_DONE or COLOR_TIME
            local statusColor = done and COLOR_DONE or COLOR_STATUS
            local statusText = done and "☑" or "☐"

            setOption(timeMeter, "Text", timeValue)
            setOption(timeMeter, "FontColor", timeColor)
            setOption(titleMeter, "Text", title)
            setOption(titleMeter, "FontColor", rowColor)
            setOption(statusMeter, "Text", statusText)
            setOption(statusMeter, "FontColor", statusColor)

            setVisible(timeMeter, true)
            setVisible(titleMeter, true)
            setVisible(statusMeter, true)
        else
            setVisible(timeMeter, false)
            setVisible(titleMeter, false)
            setVisible(statusMeter, false)
        end
    end

    setVisible("EmptyState", visibleCount == 0)
    SKIN:Bang("!UpdateMeter", "EmptyState")
    SKIN:Bang("!Redraw")
    return 0
end
