import 'CoreLibs/graphics'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import "CoreLibs/ui"
import "CoreLibs/nineslice"
import "screen"
local gfx = playdate.graphics
local pd = playdate
gfx.setBackgroundColor(gfx.kColorClear)
local gridview = pd.ui.gridview.new(0, 30)
local menuOptions = {"Long night", "Champions", "How to Play", "Credits"}
local arrowAnimationTable, result = gfx.imagetable.new("images/ui/arrowhit")
local arrowAnimation = gfx.animation.loop.new(40, arrowAnimationTable)
local unflodTable, result = gfx.imagetable.new("images/ui/unfoldmenu")
local unflodAnimation = gfx.animation.loop.new(100, unflodTable)
local activeMenuGrid = nil

arrowAnimation.loop = false
unflodAnimation.loop = false
gridview:setNumberOfRows(#menuOptions)
gridview:setContentInset(10,10,45,0)
gridview:setSectionHeaderHeight(30)
gridview:setSectionHeaderPadding(0,0,0,10)

-- gridview.backgroundImage = gfx.nineSlice.new("images/ui/menu", 20, 20, 60, 60)
-- selectImage = gfx.nineSlice.new("images/ui/select", 15, 15, 10, 10)
selectImage = gfx.nineSlice.new("images/ui/underline", 6, 2, 7, 4)
function gridview:drawSectionHeader(section, x, y, width, height)
    local font = gfx.font.new("fonts/antiquity-print-12")
    gfx.setFont(font)
    local fontHeight = font:getHeight()
    gfx.drawTextInRect("Hell of a Night", x, y + (height - fontHeight), width, height, nil, nil, kTextAlignment.center)
end
function gridview:drawCell(section, row, column, selected, x, y, width, height)
    local font = gfx.font.new("fonts/antiquity-print-10")
    gfx.setFont(font)
    local fontHeight = font:getHeight()
    if selected then
        selectImage:drawInRect(x + 10, y + font:getHeight() + 6, width - 20, 8)
    else 
        -- gfx.setImageDrawMode(gfx.kDrawModeCopy)
    end
    
    gfx.drawTextInRect(menuOptions[row], x, y + (height/2 - fontHeight/2), width, height, nil, nil, kTextAlignment.center)
end

class('MenuGrid').extends(gfx.sprite)
function MenuGrid:init()
    MenuGrid.super.init(self)
    activeMenuGrid = self
    BgMenu()
    self:setCenter(0,0)
    self:moveTo(100,0)
    self:setZIndex(5)
    self:setVisible(false)
    MENU_INTRO_DELAY_MS = nil
    self:add()
end
local function spawnEyes()
    Eyes(385,100, "big", 12000)
    Eyes(375,130, "small", 3200)
    Eyes(390,150, "tiny",5500)
    Eyes(350,160, "tiny",14500)
    Eyes(349,113, "big", 7000)
    Eyes(370,85, "tiny",8900)
    Eyes(385,135, "tiny",11200)
    Eyes(360,121, "tiny",15000)
    Eyes(392,160, "small", 10000)
    Eyes(335,148, "small", 13200)
    Eyes(345,176, "small", 9200)
end

class('BgMenu').extends(gfx.sprite)
function BgMenu:init()
    BgMenu.super.init(self)
    local function startAmbientAnimation()
        ArrowMenu()
        spawnEyes()
    end
    if MENU_DELAY_ANIM_ON_RETURN then
        local animationDelay = MENU_ANIM_DELAY_MS or 1200
        MENU_DELAY_ANIM_ON_RETURN = nil
        MENU_ANIM_DELAY_MS = nil
        pd.timer.new(animationDelay, startAmbientAnimation)
    else
        startAmbientAnimation()
    end
    local menuBg = gfx.image.new("images/ui/menubg")
    self:setImage(menuBg)
    self:setZIndex(-32768)
    self:moveTo(200,120)
    gridview.needsDisplay = true
    self:add()
end

function MenuGrid:update()
    MenuGrid.super.update(self)
    gfx.setLineWidth(5)
    if pd.buttonJustPressed(pd.kButtonUp) then
        gridview:selectPreviousRow(false)
    elseif pd.buttonJustPressed(pd.kButtonDown) then
        gridview:selectNextRow(false)
    elseif pd.buttonJustPressed(pd.kButtonLeft) then
        gridview:selectPreviousColumn(false)
    elseif pd.buttonJustPressed(pd.kButtonRight) then
        gridview:selectNextColumn(false)
    elseif pd.buttonJustPressed(pd.kButtonA) then
        local _, row, _ = gridview:getSelection()
        if row == NEW_GAME then
            screen.refreshScreen(1, pd.start)
        end
    end
    if gridview.needsDisplay then
        gridview.needsDisplay = false
        local gridviewImage = gfx.image.new(180,210)
        gfx.pushContext(gridviewImage)
            gridview:drawInRect(0,0,180,210)
        gfx.popContext()
        self:setImage(gridviewImage)
    end
end

class('ArrowMenu').extends(gfx.sprite)
function ArrowMenu:init()
    ArrowMenu.super.init(self)
    local menuBg = gfx.image.new("images/ui/arrowmenu")
    local lineSegment = pd.geometry.lineSegment.new(2000, 50, 195, 50)
    local animatorArrow = gfx.animator.new(700, lineSegment, pd.easingFunctions.linear)
    self:setImage(menuBg)
    self.currentAnimator = animatorArrow
    self.hitAnimation = arrowAnimation
    self.unflodAnimation = unflodAnimation
    self.currentAnimation = nil
    self.hitted = false
    self.unfolds = false
    self.menuRevealed = false
    self:setAnimator(animatorArrow)
    self:setZIndex(1)
    self:add()
end

function ArrowMenu:update()
    ArrowMenu.super.update(self)
    if self.currentAnimator:ended() then
        if self.hitted == false then
            self.currentAnimation = self.hitAnimation
            self.currentAnimation.frame = self.currentAnimation.startFrame
            self.hitted = true
        end
        if self.currentAnimation:isValid() == false and self.unfolds == false then
            self:moveBy(0, 75)
            self.currentAnimation = self.unflodAnimation
            self.currentAnimation.frame = self.currentAnimation.startFrame
            self.unfolds = true
        end
        self:setImage(self.currentAnimation:image())
        if self.currentAnimation == self.unflodAnimation and self.menuRevealed == false then
            local unfoldLastFrame = self.currentAnimation.startFrame + #unflodTable - 1
            if self.currentAnimation.frame >= unfoldLastFrame or self.currentAnimation:isValid() == false then
                self.menuRevealed = true
                if activeMenuGrid then
                    activeMenuGrid:setVisible(true)
                end
            end
        end
    end
end


class('Eyes').extends(gfx.sprite)
function Eyes:init(x, y, type, delay)
    Eyes.super.init(self)
    if type == "big" then
        self.currentImageTable, result = gfx.imagetable.new("images/ui/eyesbig")
        self.currentAnimation = gfx.animation.loop.new(100, self.currentImageTable)
        self.currentAnimation.loop = false
    elseif type == "small" then
        self.currentImageTable, result = gfx.imagetable.new("images/ui/eyessmall")
        self.currentAnimation = gfx.animation.loop.new(100, self.currentImageTable)
        self.currentAnimation.loop = false
    elseif type == "tiny" then
        self.currentImageTable, result = gfx.imagetable.new("images/ui/eyestiny")
        self.currentAnimation = gfx.animation.loop.new(100, self.currentImageTable)
        self.currentAnimation.loop = false
    end
    
    self.interval = math.random(6,20) * 1000
    local function blink()
        self.currentAnimation.frame = self.currentAnimation.startFrame
    end

    local function startAnimation()
        self:setVisible(true)
        pd.timer.keyRepeatTimerWithDelay(self.interval, self.interval, blink)
    end
    self:moveTo(x,y)
    self:setVisible(false)
    pd.timer.new(delay, startAnimation)
    self:add()
end

function Eyes:update()
    Eyes.super.update(self)
    self:setImage(self.currentAnimation:image())
end

