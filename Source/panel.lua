import 'CoreLibs/sprites'

local gfx = playdate.graphics
local pd = playdate
local smallFont = gfx.font.new("fonts/antiquity-print-10")

class('TopPanel').extends(gfx.sprite)
function TopPanel:init(Game)
    TopPanel.super.init(self)
    self:moveTo(200, 0)
    self.panelImg = gfx.image.new("images/ui/panel.png")
    self:setImage(self.panelImg)
    self.hero = Game.hero
    self.game = Game
    self.currentArrow = 0
    self.currentLvl = 0
    self.defaultScore = 0
    self.defaultStreak = 0
    self.defaultCoins = 0
    self.defaultHealth = 100
    self.defaultWave = 1
    self.firstRun = true
    self.arrowImg = gfx.image.new("images/ui/arrow.png")
    self.specialLabel = nil
    self.specialLabelSprites = {}
    self.arrowSprite = gfx.sprite.new(self.arrowImg)
    self.maxArrowNum = 5
    self.arrowList = {}
    -- Keep the full HUD overlay above the playfield and enemy sprites, while
    -- still below any full-screen modal layer like a pause/summary overlay.
    self:setZIndex(3000)
    self.arrowSprite:setZIndex(3001)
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
    -- The top bar shows the special-arrow quiver (normal arrows are unlimited).
    self:maxArrows(self.maxArrowNum)
end

local LABEL_HEIGHT = 15

-- White text with a black outline, scaled to LABEL_HEIGHT px tall, shown under the arrow icons.
function TopPanel:setSpecialLabel(text)
    for i = 1, #self.specialLabelSprites do
        self.specialLabelSprites[i]:remove()
    end
    self.specialLabelSprites = {}
    if text == nil then return end

    local w, h = smallFont:getTextWidth(text), smallFont:getHeight()
    local function render(mode)
        local img = gfx.image.new(w, h)
        gfx.pushContext(img)
        gfx.setFont(smallFont)
        gfx.setImageDrawMode(mode)
        gfx.drawText(text, 0, 0)
        gfx.popContext()
        return img:scaledImage(LABEL_HEIGHT / h)
    end
    local white = render(gfx.kDrawModeFillWhite)
    local black = render(gfx.kDrawModeFillBlack)
    local sw, sh = white:getSize()
    local pad = 2
    local out = gfx.image.new(sw + pad * 2, sh + pad * 2)
    gfx.pushContext(out)
    for dx = -1, 1 do
        for dy = -1, 1 do
            if dx ~= 0 or dy ~= 0 then
                black:draw(pad + dx, pad + dy)
            end
        end
    end
    white:draw(pad, pad)
    gfx.popContext()

    local label = gfx.sprite.new(out)
    label:setIgnoresDrawOffset(true)
    label:setZIndex(1999)
    label:moveTo(320 - self.maxArrowNum * 10 + (self.maxArrowNum * 10) / 2 - 5, 18 + LABEL_HEIGHT / 2 + 2)
    label:add()
    table.insert(self.specialLabelSprites, label)
end

function TopPanel:maxArrows(arrowNum)
    for i = arrowNum, 1, -1 do
        local arrow = self.arrowSprite:copy()
        arrow:setIgnoresDrawOffset(true)
        arrow:moveTo(320 - i*10, 8)
        arrow:add()
        arrow:setVisible(false)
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
    -- PanelText sprites render live values above this static background. Keeping
    -- the background immutable avoids locking and repainting an image every frame.
    TopPanel.super.draw(self)
end

function TopPanel:update()
    TopPanel.super.update(self)
    if self.lvl.value ~= self.game.currentLvl or
        self.currentArrow ~= self.hero.quiverCurrent or
        self.currentArrowSize ~= self.hero.quiverSize or
        self.healthPanel.value ~= self.game.tower.hp or
        self.comboPanel.value ~= self.game.streakValue or
        self.coinsPanel.value ~= self.game.currentCoins
    then
        self:markDirty()
    end
    
    -- quiverCurrent counts special arrows; show only as many icons as are held.
    if self.currentArrow ~= self.hero.quiverCurrent then
        for i = self.maxArrowNum, 1, -1 do
            self.arrowList[i]:setVisible(i <= self.hero.quiverCurrent)
        end
    end
    local wantType = self.hero.quiverCurrent > 0 and self.hero.quiverKind or nil
    if self.iconType ~= wantType then
        self.iconType = wantType
        local labels = { bomb = "BOMB", coin = "COIN" }
        self:setSpecialLabel(labels[self.iconType])
    end
    self.currentArrow = self.hero.quiverCurrent
    self.currentArrowSize = self.hero.quiverSize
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
    self:setZIndex(3002)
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
    self:setZIndex(3002)
    self:setIgnoresDrawOffset(true)
    self:add()
end

function PanelText:draw()
    
    gfx.setFont(smallFont)
    local fontHeight = smallFont:getHeight()
    gfx.setColor(gfx.kColorBlack)
	gfx.drawTextAligned(self.text .. self.value , self.x, -smallFont:getHeight()/4, kTextAlignment.left)
end
