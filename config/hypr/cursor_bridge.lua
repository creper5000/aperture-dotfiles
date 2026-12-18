local SEAM_X = 1366
local TV_TOP_Y = 230
local TV_BOT_Y = 583
local FACTOR = 1080.0 / (TV_BOT_Y - TV_TOP_Y)

local function set_pos(x, y)
    hl.dispatch(hl.dsp.cursor.move({ x = x, y = y }))
end

local init_pos = hl.get_cursor_pos()
local prev_side = (init_pos and init_pos.x < SEAM_X) and "left" or "right"
local wall_ticks = 0

hl.timer(function()
    local pos = hl.get_cursor_pos()
    if not pos then return end

    local x = math.floor(pos.x)
    local y = math.floor(pos.y)
    local side = (x < SEAM_X) and "left" or "right"

    if side ~= prev_side then
        if side == "right" then
            if y < TV_TOP_Y or y > TV_BOT_Y then
                set_pos(SEAM_X - 1, y)
                side = "left"
            else
                local new_y = math.max(0, math.min(1079, math.floor((y - TV_TOP_Y) * FACTOR)))
                set_pos(x + 2, new_y)
            end
        else
            local new_y = math.max(TV_TOP_Y, math.min(TV_BOT_Y, math.floor((y / FACTOR) + TV_TOP_Y)))
            set_pos(x - 2, new_y)
        end
        wall_ticks = 0
    elseif x == SEAM_X and y >= 768 then
        wall_ticks = wall_ticks + 1
        if wall_ticks >= 2 then
            local new_y = math.max(TV_TOP_Y, math.min(TV_BOT_Y, math.floor((y / FACTOR) + TV_TOP_Y)))
            set_pos(SEAM_X - 4, new_y)
            side = "left"
            wall_ticks = 0
        end
    else
        wall_ticks = 0
    end

    prev_side = side
end, { timeout = 8, type = "repeat" })
