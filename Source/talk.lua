import 'CoreLibs/graphics'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'screen'
import 'CoreLibs/ui'
import 'CoreLibs/timer'
import "upgradeMenu"

local gfx = playdate.graphics
local pd = playdate
local talkCloud = pd.ui.gridview.new(0, 20)
local linesOfText = {}
local font = gfx.font.new("fonts/antiquity-print-10")
local smallfont = gfx.font.new("fonts/Mini Sans-table-9-10")
talkCloud.backgroundImage = gfx.nineSlice.new("images/ui/cloud", 12, 6, 10, 6)
talkCloud:setNumberOfColumns(1)
talkCloud:setNumberOfRows(1)
talkCloud:setCellPadding(5,5,1,1)
talkCloud:setContentInset(12,8,6,8)
function talkCloud:drawCell(section, row, column, selected, x, y, width, height)
    local yAdd = 0
    gfx.setFont(smallfont)
    for _, line in pairs(linesOfText) do
        gfx.drawTextInRect(line  , x, y + yAdd, width, height, nil, nil, kTextAlignment.left)
        yAdd = yAdd + 9 
    end
end

class('TalkCloud').extends(gfx.sprite)
function TalkCloud:init(type,x ,y ,speach)
    TalkCloud.super.init(self)
    self.parts = {}
    self.longestLineValue = 0
    self.longestLine = ""
    linesOfText = self:splitByBreak(speach);
    self.lines = #linesOfText
    self.maxY = self.lines * 13 + 12
    self.maxX = self.tableWidth+ 30
    self:setSize(self.maxX ,self.maxY)
    self:setCenter(0.0, 0.0)
    self:setZIndex(1000)
    self.refreshed = false
    self.tableHeight = 9
    self.tabbleHAddition = 0
    self.pos = 0
    self.covers = {}
    self.coverStart = {}
    self.once = true
    self.activeCover = 1
    if type == 'hero' then
        x = x + 8
        y = y - 20 - self.maxY
    end
    self.x = x
    self.y = y
    self:add()
    function destroy()
        self:remove()
    end
    pd.timer.new(self.lines * 1000 + 3000, destroy)
end

function TalkCloud:update()
    TalkCloud.super.update(self)
    self:moveTo(self.x, self.y)
    local gridviewImage = gfx.image.new(self.maxX, self.maxY)
    gfx.pushContext(gridviewImage)
    talkCloud:drawInRect(0,0,self.maxX, self.maxY)
    if self.once == true then
        self.once = false
        self:initCovers()
    end
    self:coverText()
    gfx.popContext()
    self:setImage(gridviewImage)
end

function TalkCloud:initCovers()
    for i = 1, self.lines do
        table.insert(self.covers, 0)
    end
end

function TalkCloud:coverText()
    for i, val in ipairs(self.covers) do
        gfx.setColor(gfx.kColorWhite)
        print(self.parts[i])
        if i == self.activeCover then
            if val > self.parts[i] then
                self.activeCover = self.activeCover + 1
            end
            if self.parts[i] >= val then
                self.covers[i] = val + 4
                gfx.fillRect(val + 12, i * 9 - 2, self.parts[i]+12 - val, 9)
            end
        elseif i < self.activeCover then
        else
            gfx.fillRect(val + 12, i * 9 - 2, self.parts[i] +12 - val, 9)
        end
    end
end

function TalkCloud:splitByBreak(sentence)
    local resultArray = {}
    local pattern = "(.-)<br>"

    sentence = sentence .. "<br>" -- Append "<br>" at the end to ensure the last part is captured
    for part in sentence:gmatch(pattern) do
        part = part:gsub("^%s*(.-)%s*$", "%1")
        table.insert(resultArray, part)
        gfx.setFont(smallfont)
        if #part > self.longestLineValue then
            self.longestLineValue = #part
            self.longestLine = part
            self.tableWidth, _ = gfx.drawText(self.longestLine, 0,-100)
        end
        local width, _ = gfx.drawText(part, 0,-100)
        table.insert(self.parts, width)
        print(width, self.tableWidth)
    end
    gfx.setFont(smallfont)
    
    return resultArray
end