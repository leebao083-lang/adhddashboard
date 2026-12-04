function Initialize()
end

function Update()
    local next_var = SKIN:GetVariable('NEXT_EPOCH') or SKIN:GetVariable('NEXT_EPOCH#')
    local mNow = SKIN:GetMeasure('MeasureNowEpoch')
    if not mNow then return 0 end

    local next = tonumber(next_var) or 0
    local now = tonumber(mNow:GetValue()) or 0
    local next_formatted = ""

    if next <= 0 then
        -- A zero epoch means there is no next task; never calculate from Unix epoch.
        next_formatted = ""
    elseif next >= now then
        local diff = next - now
        local hours = math.floor(diff/3600)
        local mins = math.floor((diff % 3600)/60)
        local secs = math.floor(diff % 60)
        next_formatted = string.format("%dh %dm %02ds", hours, mins, secs)
    else
        local diff = next - now
        local elapsed = now - next
        local hours = math.floor(elapsed/3600)
        local mins = math.floor((elapsed % 3600)/60)
        local secs = math.floor(elapsed % 60)
        next_formatted = string.format("+%dh %dm %02ds", hours, mins, secs)
    end

    -- Update NEXT countdown meter
    SKIN:Bang('!SetOption', 'TextCountdown', 'Text', next_formatted)
    SKIN:Bang('!UpdateMeter', 'TextCountdown')

    -- Hide overdue immediately when the active task is already done/undone.
    local can_undo = tonumber(SKIN:GetVariable('CAN_UNDO') or SKIN:GetVariable('CAN_UNDO#')) or 0
    if can_undo > 0 then
        SKIN:Bang('!SetOption', 'TextOverdue', 'Text', "")
        SKIN:Bang('!UpdateMeter', 'TextOverdue')
        SKIN:Bang('!Redraw')
        return 0
    end

    -- Read PREVIOUS_EPOCH and CURRENT_EPOCH from variables (safer than Calc measures)
    local prev_var = SKIN:GetVariable('PREVIOUS_EPOCH') or SKIN:GetVariable('PREVIOUS_EPOCH#')
    local prev = tonumber(prev_var) or 0
    -- Update overdue display: prefer PREVIOUS_EPOCH, fallback to CURRENT_EPOCH
    if prev > 0 then
        if now > prev then
            local elapsed = now - prev
            local hours = math.floor(elapsed/3600)
            local mins = math.floor(elapsed/60)
            local secs = math.floor(elapsed - mins*60)
            mins = mins % 60
            local overdue_formatted = string.format("+%dh %dm %02ds", hours, mins, secs)
            SKIN:Bang('!SetOption', 'TextOverdue', 'Text', overdue_formatted)
            SKIN:Bang('!UpdateMeter', 'TextOverdue')
        else
            SKIN:Bang('!SetOption', 'TextOverdue', 'Text', "")
            SKIN:Bang('!UpdateMeter', 'TextOverdue')
        end
    else
        -- fallback: try CURRENT_EPOCH
        local curr_var = SKIN:GetVariable('CURRENT_EPOCH') or SKIN:GetVariable('CURRENT_EPOCH#')
        local curr = tonumber(curr_var) or 0
        if curr > 0 and now > curr then
            local elapsed = now - curr
            local hours = math.floor(elapsed/3600)
            local mins = math.floor(elapsed/60)
            local secs = math.floor(elapsed - mins*60)
            mins = mins % 60
            local overdue_formatted = string.format("+%dh %dm %02ds", hours, mins, secs)
            SKIN:Bang('!SetOption', 'TextOverdue', 'Text', overdue_formatted)
            SKIN:Bang('!UpdateMeter', 'TextOverdue')
        else
            SKIN:Bang('!SetOption', 'TextOverdue', 'Text', "")
            SKIN:Bang('!UpdateMeter', 'TextOverdue')
        end
    end

    SKIN:Bang('!Redraw')
    return 0
end
