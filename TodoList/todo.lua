-- Winter Arc Todo List
-- Parses the existing TODO1..TODO20 variables exported by dashboard.inc.
-- Each value has the form: "☑ 07:00 | Task title" or "☐ 07:00 | Task title".
-- Unicode status glyphs are parsed only as data and are never rendered as text.

local MAX_TODO = 20
local lastOptions = {}

local COLOR_TASK = "224,224,224,255"
local COLOR_DONE = "88,88,88,255"
local COLOR_TIME = "118,118,118,255"
local COLOR_BOX_BORDER = "112,112,112,255"
local COLOR_BOX_EMPTY = "0,0,0,0"
local COLOR_BOX_FILL = "112,112,112,255"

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
        local marker, timeValue, title

        if i <= total and raw ~= "" then
            marker, timeValue, title = raw:match("^(%S+)%s+(%d%d:%d%d)%s*|%s*(.*)$")
        end

        local visible = (i <= total and timeValue ~= nil and title ~= nil and title ~= "")
        local timeMeter = "TodoTime" .. i
        local titleMeter = "TodoTitle" .. i
        local statusMeter = "TodoStatus" .. i

        if visible then
            visibleCount = visibleCount + 1
            local done = marker == "☑"
            local taskColor = done and COLOR_DONE or COLOR_TASK
            local timeColor = done and COLOR_DONE or COLOR_TIME

            setOption(timeMeter, "Text", timeValue)
            setOption(timeMeter, "FontColor", timeColor)

            setOption(titleMeter, "Text", title)
            setOption(titleMeter, "FontColor", taskColor)

            if done then
                setOption(titleMeter, "InlineSetting", "Strikethrough")
                setOption(statusMeter, "Shape",
                    "Rectangle 0,0,10,10,2 | Fill Color " .. COLOR_BOX_FILL ..
                    " | StrokeWidth 1 | Stroke Color " .. COLOR_BOX_BORDER)
            else
                -- Empty InlineSetting removes the previous strikethrough.
                setOption(titleMeter, "InlineSetting", "")
                setOption(statusMeter, "Shape",
                    "Rectangle 0,0,10,10,2 | Fill Color " .. COLOR_BOX_EMPTY ..
                    " | StrokeWidth 1 | Stroke Color " .. COLOR_BOX_BORDER)
            end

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
    SKIN:Bang("!UpdateMeter", "Background")
    SKIN:Bang("!Redraw")
    return 0
end
