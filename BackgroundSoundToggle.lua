-- 后台声音开关 (BackgroundSoundToggle)
-- 可拖动按钮, 一键开关"在后台播放声音"
-- 按钮风格: 对齐 FlatSkin 对 WhisperPop NotifyButton 的扁平化处理
--   暗底(0.06,0.06,0.06,0.85) + 1px黑边 + 14x14图标 + 右上角状态点(绿=开/红=关)
-- CVar: Sound_EnableSoundWhenGameIsInBG (1=后台也播放, 0=后台静音)

BackgroundSoundToggleDB = BackgroundSoundToggleDB or {}
local DB = BackgroundSoundToggleDB

-- FlatSkin 主题配色 (与 FlatSkin/Core/Theme.lua 完全一致)
local BG_R, BG_G, BG_B = 0.06, 0.06, 0.06    -- 暗底
local BG_A = 0.85                              -- 面板透明度
local BRD_R, BRD_G, BRD_B, BRD_A = 0, 0, 0, 1 -- 1px 黑边

print("|cff00ff00[后台声音开关]|r 插件已加载")

-- ========== 创建按钮 (FlatSkin WhisperPop NotifyButton 风格) ==========
-- 尺寸 20x20, 与 WhisperPop CreateIconButton(..., 20, true) 一致
local btn = CreateFrame("Button", "BackgroundSoundToggleButton", UIParent)
btn:SetSize(20, 20)
btn:SetFrameStrata("HIGH")
btn:SetMovable(true)
btn:SetClampedToScreen(true)
btn:EnableMouse(true)
btn:RegisterForDrag("LeftButton")
btn:RegisterForClicks("LeftButtonUp")

-- 高亮/按下纹理 (与 WhisperPop CreateIconButton 原始设置一致, FlatSkin 保留不改)
btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
btn:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")

-- 暗底 (FlatSkin AddFlatBG: SetColorTexture(0.06,0.06,0.06,0.85), SetAllPoints)
local bg = btn:CreateTexture(nil, "BACKGROUND", nil, -1)
bg:SetColorTexture(BG_R, BG_G, BG_B, BG_A)
bg:SetAllPoints(btn)

-- 1px 黑边 (FlatSkin AddBorder: 4 条 strip 纹理, (0,0,0,1))
local function mkBorder()
    local t = btn:CreateTexture(nil, "OVERLAY", nil, 7)
    t:SetColorTexture(BRD_R, BRD_G, BRD_B, BRD_A)
    return t
end
local bTop = mkBorder()
bTop:SetPoint("TOPLEFT"); bTop:SetPoint("TOPRIGHT"); bTop:SetHeight(1)
local bBot = mkBorder()
bBot:SetPoint("BOTTOMLEFT"); bBot:SetPoint("BOTTOMRIGHT"); bBot:SetHeight(1)
local bLeft = mkBorder()
bLeft:SetPoint("TOPLEFT"); bLeft:SetPoint("BOTTOMLEFT"); bLeft:SetWidth(1)
local bRight = mkBorder()
bRight:SetPoint("TOPRIGHT"); bRight:SetPoint("BOTTOMRIGHT"); bRight:SetWidth(1)

-- 图标 (14x14, 用颜色直接指示状态: 开=绿 关=红)
local icon = btn:CreateTexture(nil, "ARTWORK")
icon:SetSize(14, 14)
icon:SetPoint("CENTER")
icon:SetTexture("Interface\\AddOns\\BackgroundSoundToggle\\Media\\icon.tga")
icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

-- ========== 按下效果 (与 WhisperPop CreateIconButton 一致: 图标偏移 1px) ==========
btn:SetScript("OnMouseDown", function(self)
    icon:SetPoint("CENTER", 1, -1)
end)
btn:SetScript("OnMouseUp", function(self)
    icon:SetPoint("CENTER")
end)

-- ========== 状态 ==========
local function IsOn()
    return GetCVar("Sound_EnableSoundWhenGameIsInBG") == "1"
end

local function UpdateVisual()
    local on = IsOn()
    if on then
        -- 开: 绿色图标
        icon:SetVertexColor(0.2, 1, 0.2, 1)
    else
        -- 关: 红色图标
        icon:SetVertexColor(1, 0.2, 0.2, 1)
    end
end

-- ========== 点击切换 ==========
btn:SetScript("OnClick", function()
    SetCVar("Sound_EnableSoundWhenGameIsInBG", IsOn() and "0" or "1")
    UpdateVisual()
    print("|cff00ff00[后台声音开关]|r 已切换: " .. (IsOn() and "开(后台可听)" or "关(后台静音)"))
end)

-- ========== 悬停 tooltip ==========
btn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine("后台声音开关", 1, 1, 1)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("左键点击：开关在后台播放声音", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("当前：" .. (IsOn() and "|cff22ff22开（后台可听）|r" or "|cffff5555关（后台静音）|r"), 1, 1, 1)
    GameTooltip:AddLine("拖动：移动按钮", 0.8, 0.8, 0.8)
    GameTooltip:Show()
end)
btn:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

-- ========== 拖拽移动 ==========
btn:SetScript("OnDragStart", function(self)
    self:StartMoving()
end)
btn:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relativePoint, x, y = self:GetPoint()
    DB.position = { point = point, relativePoint = relativePoint, x = x, y = y }
end)

-- ========== 位置恢复 ==========
local pos = DB.position
if pos then
    btn:ClearAllPoints()
    btn:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
else
    btn:SetPoint("CENTER", UIParent, "CENTER", 300, 100)
end

-- 初始化
btn:Show()
UpdateVisual()

-- ========== 斜杠命令 ==========
SLASH_BACKGROUNDSOUNDTOGGLE1 = "/bs"
SlashCmdList.BACKGROUNDSOUNDTOGGLE = function(msg)
    msg = strlower(strtrim(msg or ""))
    if msg == "reset" then
        DB.position = nil
        btn:ClearAllPoints()
        btn:SetPoint("CENTER", UIParent, "CENTER", 300, 100)
        print("|cff00ff00[后台声音开关]|r 按钮已重置到屏幕中右")
    else
        if btn:IsShown() then btn:Hide() else btn:Show() end
        print("|cff00ff00[后台声音开关]|r " .. (btn:IsShown() and "显示" or "隐藏"))
        print("按钮位置: " .. math.floor(btn:GetLeft() or 0) .. ", " .. math.floor(btn:GetBottom() or 0))
    end
end
