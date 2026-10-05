import 'CoreLibs/graphics'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'screen'
import 'CoreLibs/ui'
import 'CoreLibs/timer'
import "upgradeMenu"
import 'talk'

local gfx = playdate.graphics
local pd = playdate
local gridviewSummary = pd.ui.gridview.new(0, 20)
local summaryTitles = {"Wave Cleared","Score:","Income:","Bonus Gold:"}
local summaryValues = {"", "", "", ""}
local font = gfx.font.new("fonts/antiquity-print-10")
local smallfont = gfx.font.new("fonts/Mini Sans-table-9-10")
gridviewSummary.backgroundImage = gfx.nineSlice.new("images/ui/menu", 20, 20, 60, 60)

gridviewSummary:setNumberOfColumns(1)
gridviewSummary:setNumberOfRows(5)
gridviewSummary:setCellPadding(5,5,1,1)
gridviewSummary:setContentInset(7,7,7,7)
function gridviewSummary:drawCell(section, row, column, selected, x, y, width, height)
    local titles = summaryTitles[row]
    local values = summaryValues[row]
    local allignment = kTextAlignment.left
    local yAdd = 0
    if row == 1 then
        allignment = kTextAlignment.center
    end
    gfx.setFont(font)
    gfx.drawTextInRect(titles, x, y+2, width, height, nil, nil, allignment)
    if type(values) == "number" then
        values = tostring(values)
    end
    if type(values) == "table" then
        gfx.setFont(smallfont)
        for name, income in pairs(values) do
            local incomeStr = tostring(income)
            gfx.drawTextInRect(name .. "  +" .. incomeStr , x+100, y + yAdd, width, height+50, nil, nil, kTextAlignment.left)
            yAdd = yAdd + 9 
        end
        return
    end
    gfx.drawTextInRect(values, x + 80, y+2, width, height, nil, nil, kTextAlignment.left)
end

class('LvlSummary').extends(gfx.sprite)
function LvlSummary:init()
    self:moveTo(200,120)
    self:setSize(240,150)
    self:setZIndex(3000)
    self:setResources()
    
    GAME_OBJECT.currentCoins = GAME_OBJECT.currentCoins + self.income + self.incomeBonus
    summaryValues = {"", GAME_OBJECT.score, "+" .. self.income, self.bonusIncome}
    gridviewSummary.needsDisplay = true
    GAME_OBJECT.pause = true
    self.refreshed = false
    self.tableHeight = 9
    self.tabbleHAddition = 0
    self.pos = 0
    self.maxY = (#self.bonusIncome -1)  * 9
    function showDelay()
        if GAME_OBJECT.gameEnded == false then
            self:add()
        end
    end
    pd.timer.new(3000, showDelay)
    self:setIgnoresDrawOffset(true)
    function scroll()
        local change = pd.getCrankChange()
        if change == 0 then return end
        if change > 0  then
            self.pos = self.pos + 1
            if self.pos > self.maxY then
                self.pos = self.maxY
            end
        end
        if change < 0 then
            self.pos = self.pos - 1
            if self.pos < 0 then
                self.pos = 0
            end 
        end
        gridviewSummary:setScrollPosition(0, self.pos, false)
        gridviewSummary.needsDisplay = true
    end
    -- IMPORTANT: this timer must be removed when the summary closes (see update()).
    -- A new LvlSummary is created every level; without removing it, each finished
    -- level leaves behind an orphaned 5ms timer running forever in the background,
    -- which is a real, compounding FPS leak across a play session.
    self.timerScroll = pd.timer.keyRepeatTimerWithDelay(5,5,scroll)
end
function LvlSummary:update()
    LvlSummary.super.update(self)
    gfx.setLineWidth(5)
    if gridviewSummary.needsDisplay then
        gridviewSummary.needsDisplay = false
        gridviewSummary:addHorizontalDividerAbove(1, 2)
        gridviewSummary:addHorizontalDividerAbove(1, 3)
        gridviewSummary:addHorizontalDividerAbove(1, 4)
        gridviewSummary:addHorizontalDividerAbove(1, 5)
        local gridviewImage = gfx.image.new(240,150)
        gfx.pushContext(gridviewImage)
            gridviewSummary:drawInRect(0,0,240,150) 
        gfx.popContext()
        self:setImage(gridviewImage)
    end
    if pd.buttonJustPressed(pd.kButtonA) then
        UpgradesGridFacade()
        if self.timerScroll then
            self.timerScroll:remove()
            self.timerScroll = nil
        end
        self:remove()
    end
end

function LvlSummary:setResources()
    self.bonusIncome = GAME_OBJECT.upgrades.bonusIncome
    self.income = 1
    if GAME_OBJECT.currentCoins > 4 and GAME_OBJECT.currentCoins < 10 then
        self.income = 2
    elseif GAME_OBJECT.currentCoins > 9 then
        self.income = 3
    end
    if GAME_OBJECT.tower.prevHp <= GAME_OBJECT.tower.hp + 10 then
        self.bonusIncome['Tower hp'] = 1
    end
    self.incomeBonus = 0;
    for _, value in pairs(self.bonusIncome) do
        self.incomeBonus = self.incomeBonus + value
    end
end

