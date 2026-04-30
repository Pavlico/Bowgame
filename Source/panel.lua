import 'CoreLibs/sprites'

local gfx = playdate.graphics
local pd = playdate
local smallFont = gfx.font.new("fonts/antiquity-print-10")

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
    self.defaultScore = 0
    self.defaultStreak = 0
    self.defaultCoins = 0
    self.defaultHealth = 100
    self.defaultWave = 1
    self.firstRun = true
    self.arrowImg = gfx.image.new("images/ui/arrow.png")
    self.arrowSprite = gfx.sprite.new(self.arrowImg)
    self.maxArrowNum = 5
    self.arrowList = {}
    self:setZIndex(998)
    self.arrowSprite:setZIndex(1001)
    self:setIgnoresDrawOffset(true)
    self.wave = 87
    self.hpX = 155
    self.coinsX = 200
    self.streakX = 235
    PanelIcon(self.hpX, 7, "images/ui/tower.png")
    PanelIcon(self.coinsX, 7, "images/ui/coin.png")
    PanelIcon(self.streakX, 8, "images/ui/skull.png")
    self.healthPanel = PanelText(self.hpX + 6, ": ", self.defaultHealth)
    self.coinsPanel = PanelText(self.coinsX  + 8, ": ", self.defaultCoins)
    self.comboPanel = PanelText(self.streakX + 9, ": ", self.defaultStreak)
    self.lvl = PanelText(self.wave, "wave: ", self.defaultWave)
    self:add()
    self:maxArrows(self.maxArrowNum)
end

function TopPanel:maxArrows(arrowNum)
    for i = arrowNum, 1, -1 do
        local arrow = self.arrowSprite:copy()
        arrow:setIgnoresDrawOffset(true)
        arrow:moveTo(320 - i*10, 8)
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
function TopPanel:draw()
    TopPanel.super.draw(self)
	self:combo()
    self:score()
end

function TopPanel:combo(combo)
	gfx.lockFocus(self.panelImg)
	local font = gfx.font.new("fonts/antiquity-print-10")
    gfx.setFont(font)
    local fontHeight = font:getHeight()
    gfx.setColor(gfx.kColorBlack)
    gfx.fillRect(self.width/2 - 10, 0, 70, 30)
	gfx.drawTextAligned(":" .. combo ,self.width/2 - 10, self.height/2 - 5, kTextAlignment.left)
	gfx.unlockFocus()
	self:setImage(self.panelImg)
end

function TopPanel:update()
    TopPanel.super.update(self)
    if self.currentArrow ~= self.hero.quiverCurrent or
        self.lvl.value ~= self.game.currentLvl or
        self.healthPanel.value ~= self.game.tower.hp or
        self.comboPanel.value ~= self.game.streakValue or
        self.coinsPanel.value ~= self.game.currentCoins
    then
        self:markDirty()
    end
    
    if self.currentArrow ~= self.hero.quiverCurrent then
        for i = self.maxArrowNum, 1, -1 do
            if i <= self.hero.quiverCurrent then
                if self.arrowList[i]:isVisible() == false then
                    self.arrowList[i]:setVisible(true)
                end
            else 
                self.arrowList[i]:setVisible(false)
            end
        end
    end
    self.currentArrow = self.hero.quiverCurrent
    self.lvl.value = self.game.currentLvl
    self.healthPanel.value = self.game.tower.hp
    self.comboPanel.value = self.game.streakValue
    self.coinsPanel.value = self.game.currentCoins
end

class('PanelIcon').extends(gfx.sprite)
function PanelIcon:init(x, y, imgPath)
    PanelIcon.super.init(self)
    self:setImage(gfx.image.new(imgPath))
    self:moveTo(x, y)
    self:setZIndex(999)
    self:setIgnoresDrawOffset(true)
    self:add()
end

class('PanelText').extends(gfx.sprite)
function PanelText:init(x, text ,value)
    PanelText.super.init(self)
    self:setBounds(0,0,400,70)
    self.x = x
    self.text = text
    self.value = value
    self:setZIndex(999)
    self:setIgnoresDrawOffset(true)
    self:add()
end

function PanelText:draw()
    
    gfx.setFont(smallFont)
    local fontHeight = smallFont:getHeight()
    gfx.setColor(gfx.kColorBlack)
	gfx.drawTextAligned(self.text .. self.value , self.x, -smallFont:getHeight()/4, kTextAlignment.left)
end
