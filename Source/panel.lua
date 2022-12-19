local gfx = playdate.graphics
local pd = playdate

class('TopPanel').extends(gfx.sprite)
function TopPanel:init()
    TopPanel.super.init(self)
    self:moveTo(200, 0)
    local panelImg = gfx.image.new("images/ui/panel.png")
    self:setImage(panelImg)
    self:setIgnoresDrawOffset(true)
    self:add()
end

--- Print lvl, do arrow quirell limit, show bonuses, sila zeby nie mozna bylo naparzac na jana
