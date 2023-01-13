import 'CoreLibs/sprites'

local gfx = playdate.graphics
local pd = playdate

class('TopPanel').extends(gfx.sprite)
function TopPanel:init(Game)
    TopPanel.super.init(self)
    self:moveTo(200, 0)
    local panelImg = gfx.image.new("images/ui/panel.png")
    self:setImage(panelImg)
    self.hero = Game.hero
    self.game = Game
    self.panelImg = gfx.image.new("images/ui/panel.png")
    self.currentArrow = 0
    self.currentLvl = 0
    self.currentScore = nil
    self.currentStreak = nil
    self.firstRun = true
    self.arrowImg = gfx.image.new("images/ui/arrow.png")
    self.arrowSprite = gfx.sprite.new(self.arrowImg)
    self.maxArrowNum = 6
    self.arrowList = {}
    self:setZIndex(1000)
    self.arrowSprite:setZIndex(1001)
    self:setIgnoresDrawOffset(true)
    self:add()
    self:maxArrows(6)
end

function TopPanel:maxArrows(arrowNum)
    for i = arrowNum, 1, -1 do
        local arrow = self.arrowSprite:copy()
        arrow:setIgnoresDrawOffset(true)
        arrow:moveTo(325 - i*10, 8)
        arrow:add()
        table.insert(self.arrowList, arrow)
    end
end

-- function TopPanel:lvl(lvl)
-- 	gfx.lockFocus(self.panelImg)
-- 	local font = gfx.font.new("fonts/antiquity-print-10")
--     gfx.setFont(font)
--     local fontHeight = font:getHeight()
--     gfx.fillRect(self.width/2 + 20, 0, 60, 30)
-- 	gfx.drawTextAligned("lvl " .. lvl, self.width/2 + 20, self.height/2 - 5, kTextAlignment.left)
-- 	gfx.unlockFocus()
-- 	self:setImage(self.panelImg)
-- end

function TopPanel:score(score)
	gfx.lockFocus(self.panelImg)
	local font = gfx.font.new("fonts/antiquity-print-10")
    gfx.setFont(font)
    local fontHeight = font:getHeight()
    gfx.fillRect(30, 0, self.width/2 - 30, 30)
	gfx.drawTextAligned("score:" .. score , 35, self.height/2 - 5, kTextAlignment.left)
	gfx.unlockFocus()
	self:setImage(self.panelImg)
end

function TopPanel:combo(combo)
	gfx.lockFocus(self.panelImg)
	local font = gfx.font.new("fonts/antiquity-print-10")
    gfx.setFont(font)
    local fontHeight = font:getHeight()
    gfx.fillRect(self.width/2 - 10, 0, 70, 30)
	gfx.drawTextAligned("streak:" .. combo ,self.width/2 - 10, self.height/2 - 5, kTextAlignment.left)
	gfx.unlockFocus()
	self:setImage(self.panelImg)
end

function TopPanel:update()
    TopPanel.super.update(self)
    if self.currentArrow ~= self.hero.quiverCurrent then
        for i = self.maxArrowNum, 1, -1 do
            if i <= self.hero.quiverCurrent then
                self.arrowList[i]:setVisible(true)
            else 
                self.arrowList[i]:setVisible(false)
            end
        end
    end
    self.currentArrow = self.hero.quiverCurrent
    -- if self.game.currentLvl ~= self.currentLvl then
    --     self.currentLvl = self.game.currentLvl
    --     self:lvl(self.currentLvl)
    -- end
    if self.game.score ~= self.currentScore then
        self.currentScore = self.game.score
        self:score(self.currentScore)  
    end
    if self.game.streakValue ~= self.currentStreak then
        self.currentStreak = self.game.streakValue
        self:combo(self.currentStreak)
    end
end
--- Print lvl, do arrow quiver limit, show bonuses, sila zeby nie mozna bylo naparzac na jana
