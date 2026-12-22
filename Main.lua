local _,U=...
local L=U.L
local icon="Interface\\Icons\\INV_Misc_Bag_08"
local function inventory(id)
    if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(id) end
    if GetItemCount then return GetItemCount(id) end
end
local function cooldown(e)
    if e.type=="item" then
        if C_Item and C_Item.GetItemCooldown then return C_Item.GetItemCooldown(e.id) end
        if C_Container and C_Container.GetItemCooldown then return C_Container.GetItemCooldown(e.id) end
        if GetItemCooldown then return GetItemCooldown(e.id) end
    else
        if C_Spell and C_Spell.GetSpellCooldown then
            local info=C_Spell.GetSpellCooldown(e.id)
            if info then return info.startTime,info.duration,info.isEnabled end
        elseif GetSpellCooldown then return GetSpellCooldown(e.id) end
    end
end
-- Leave the cursor and existing macros alone unless this is an explicit drag.
local function putOnCursor(index,body)
    if U.lock() then return end
    GameTooltip:Hide()
    if GetCursorInfo() then return U.say(L("Bitte zuerst den Mauszeiger leeren.","Clear your cursor first.")) end
    if not (CreateMacro and PickupMacro and GetMacroIndexByName and GetMacroInfo) then
        return U.say(L("Makro manuell anlegen: ","Create a macro manually: ")..body)
    end
    local function matching(id)
        if not id or id==0 then return end
        local _,_,text=GetMacroInfo(id)
        return not U.private(text) and type(text)=="string" and text:match("^%s*(.-)%s*$")==body
    end
    local function pickup()
        local name="EasyPocket"..index
        local id=GetMacroIndexByName(name)
        if id and id>0 and not matching(id) then
            name="EPForever"..index
            id=GetMacroIndexByName(name)
            if id and id>0 and not matching(id) then
                U.say(L("Makronamen belegt. Eigenes Makro: ","Macro names taken. Use your own macro: ")..body)
                return true
            end
        end
        if not id or id==0 then
            local file=133632
            if GetFileIDFromPath then
                local ok,v=pcall(GetFileIDFromPath,icon..".blp")
                if ok and v then file=v end
            end
            id=CreateMacro(name,file and file>0 and file or 133632,body,true)
        end
        if not matching(id) then return false end
        PickupMacro(id)
        return GetCursorInfo()=="macro"
    end
    local ok,done=pcall(pickup)
    if not ok or not done then
        U.say(L("Freien Charakter-Makroplatz prüfen. Alternativ: ","Check free character macro slots. Or use: ")..body)
    end
end
local function makePocket(db,index,configure,refresh)
    db.slots=db.slots or {}
    db.cols=math.max(2,math.min(5,tonumber(db.cols) or 4))
    db.rows=math.max(2,math.min(5,tonumber(db.rows) or 4))
    local function capacity() return db.cols*db.rows end
    local function lastSlot()
        for i=25,1,-1 do if db.slots[i] then return i end end
        return 0
    end
    if lastSlot()>capacity() then db.rows=5;db.cols=5 end
    local panel=U.window(db,"pos","EasyPocket "..index,230,318,305+index*9,-34-index*9,icon,index-1)
    local slots={}
    local close
    local function toggle()
        if U.lock() then return end
        panel:SetShown(not panel:IsShown())
    end
    local body="/ep "..index
    local function secureToggle()
        local name="EasyPocketForeverToggle"..index
        local button=CreateFrame("Button",name,UIParent,"SecureHandlerClickTemplate")
        button:SetSize(1,1);button:SetPoint("TOPLEFT");button:EnableMouse(false)
        button:RegisterForClicks("AnyUp")
        button:SetFrameRef("pocket",panel)
        button:SetAttribute("_onclick",[[
            local p=self:GetFrameRef("pocket")
            if p:IsShown() then p:Hide() else p:Show() end
        ]])
        body="/click "..name
    end
    pcall(secureToggle)
    local handle=CreateFrame("Button",nil,panel.bar)
    handle:SetPoint("TOPLEFT",panel,"TOPLEFT",panel.easyNative and -5 or 4,panel.easyNative and 5 or -4)
    local side=panel.easyNative and 51 or 25
    handle:SetFrameLevel(panel.bar:GetFrameLevel()+2);handle:SetSize(side,side);handle:RegisterForDrag("LeftButton")
    local dragged=false
    handle:RegisterForClicks("LeftButtonUp")
    handle:SetScript("OnMouseDown",function() dragged=false end)
    handle:SetScript("OnDragStart",function() dragged=true;putOnCursor(index,body) end)
    handle:SetScript("OnClick",function() if not dragged then configure(index) end end)
    U.tip(handle,L("Tasche ","Pocket ")..index,L("Klick: einrichten. Auf die Aktionsleiste ziehen: Charakter-Makro anlegen oder verwenden.","Click to configure. Drag onto your action bar to create or reuse a character macro."))
    local function live(b,e)
        if e.type=="item" then
            local ok,n=pcall(inventory,e.id)
            if ok and not U.private(n) and type(n)=="number" then
                b.count:SetText(n~=1 and tostring(n) or "")
                b.icon:SetDesaturated(n==0)
            else b.count:SetText("");b.icon:SetDesaturated(false) end
        end
        if b.cool and b.cool.SetCooldown then
            if e.type=="spell" and b.cool.SetCooldownFromDurationObject and C_Spell and C_Spell.GetSpellCooldownDuration then
                local ok,duration=pcall(C_Spell.GetSpellCooldownDuration,e.id,false)
                if ok and duration and pcall(b.cool.SetCooldownFromDurationObject,b.cool,duration,true) then return end
            end
            local ok,t,d,enabled=pcall(cooldown,e)
            if ok and not U.private(enabled) and enabled~=false and enabled~=0 and not U.private(d) and not U.private(t) and type(d)=="number" and type(t)=="number" and d>0 then
                pcall(b.cool.SetCooldown,b.cool,t,d)
            elseif b.cool.Clear then pcall(b.cool.Clear,b.cool) end
        end
    end
    local function draw(i)
        local b,e=slots[i],db.slots[i]
        local tex
        if e and e.type=="spell" then
            local name;name,tex=U.spell(e.id)
        elseif e and e.type=="item" then
            if C_Item and C_Item.GetItemIconByID then tex=C_Item.GetItemIconByID(e.id)
            elseif GetItemIcon then tex=GetItemIcon(e.id) end
        end
        U.color(b.edge,e and U.brass or {.25,.23,.18})
        b.icon:SetTexture(tex or (e and 134400 or nil))
        b.icon:SetDesaturated(false)
        b.empty:SetShown(not e);b.count:SetText("")
        if e then live(b,e) elseif b.cool and b.cool.Clear then pcall(b.cool.Clear,b.cool) end
    end
    local function apply(i)
        local b,e=slots[i],db.slots[i]
        b:SetAttribute("type1",e and e.type or nil)
        b:SetAttribute("spell1",e and e.type=="spell" and e.id or nil)
        b:SetAttribute("item1",e and e.type=="item" and ("item:"..e.id) or nil)
        draw(i)
    end
    local function layout()
        local gap=db.small and 39 or 48
        local w=math.max(190,20+gap*db.cols)
        panel:SetSize(w,60+gap*db.rows)
        close:ClearAllPoints();close:SetPoint("TOPRIGHT",-5,-3)
        for i,b in ipairs(slots) do
            local x=(w-gap*db.cols)/2+2+((i-1)%db.cols)*gap
            local y=51+math.floor((i-1)/db.cols)*gap
            b:ClearAllPoints();b:SetPoint("TOPLEFT",x,-y);b:SetSize(gap-4,gap-4)
            b:SetShown(i<=capacity());b.icon:SetSize(gap-10,gap-10)
        end
    end
    local function resize(k,delta)
        if U.lock() then return end
        if k=="small" then db.small=not db.small
        else
            local val=db[k]+delta
            if val<2 or val>5 then return end
            if val*db[k=="cols" and "rows" or "cols"]<lastSlot() then
                return U.say(L("Zuerst die letzten belegten Plätze leeren.","Clear the last occupied slots first."))
            end
            db[k]=val
        end
        layout();refresh()
    end
    local function drop(i)
        if U.lock() then return end
        local kind,id=U.cursor(true)
        if not id then return end
        GameTooltip:Hide()
        db.slots[i]={type=kind,id=id}
        ClearCursor();apply(i);return true
    end
    close=U.button(panel.bar,"X",0,0,24,24,toggle)
    for i=1,25 do
        local b=U.secure(panel,0,0,42,42);slots[i]=b
        b.icon=U.icon(b,nil,3,3,36,true)
        b.empty=b:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        b.empty:SetPoint("CENTER");b.empty:SetTextColor(.53,.49,.39);b.empty:SetText(tostring(i))
        if C_Spell or GetSpellCooldown then
            b.cool=CreateFrame("Cooldown",nil,b,"CooldownFrameTemplate")
            b.cool:SetAllPoints(b.icon);b.cool:EnableMouse(false)
        end
        local overlay=CreateFrame("Frame",nil,b);overlay:SetAllPoints(b)
        overlay:SetFrameLevel(b:GetFrameLevel()+3);overlay:EnableMouse(false)
        b.count=overlay:CreateFontString(nil,"OVERLAY","NumberFontNormal")
        b.count:SetPoint("BOTTOMRIGHT",-4,4)
        -- The secure template owns the left click. Right has no action.
        -- A drag release may also generate a click; consume that gesture
        -- without firing either the old or the newly assigned action.
        local received,blocked=false,false
        b:RegisterForClicks("LeftButtonUp","RightButtonUp")
        b:SetScript("OnMouseDown",function() received=false end)
        b:SetScript("OnReceiveDrag",function()
            received=true
            if GetCursorInfo() then drop(i) end
        end)
        b:SetScript("PreClick",function(self,mouse)
            if mouse=="LeftButton" and not InCombatLockdown() and (received or GetCursorInfo()) then
                blocked=true
                self:SetAttribute("type1",nil)
            end
        end)
        b:SetScript("PostClick",function(self,mouse)
            if mouse=="RightButton" then
                if GetCursorInfo() or not db.slots[i] or U.lock() then return end
                GameTooltip:Hide();db.slots[i]=nil;apply(i)
            elseif blocked then
                blocked=false
                if InCombatLockdown() then self.pending=true;return end
                if received or not GetCursorInfo() or not drop(i) then apply(i) end
            end
            received=false
        end)
        b:SetScript("OnEnter",function(self) U.tooltip(self,db.slots[i]) end)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
        apply(i)
    end
    local elapsed,dirty=0,true
    for _,event in ipairs({"BAG_UPDATE_DELAYED","BAG_UPDATE_COOLDOWN","SPELL_UPDATE_COOLDOWN","PLAYER_EQUIPMENT_CHANGED"}) do
        pcall(panel.RegisterEvent,panel,event)
    end
    panel:HookScript("OnShow",function() db.hidden=false;dirty=true;elapsed=.08;refresh() end)
    panel:HookScript("OnHide",function() db.hidden=true;refresh() end)
    panel:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    panel:RegisterEvent("PLAYER_REGEN_ENABLED")
    panel:HookScript("OnEvent",function(_,event,id)
        if event=="PLAYER_REGEN_ENABLED" then
            for i,b in ipairs(slots) do if b.pending then b.pending=nil;apply(i) end end
        elseif event=="GET_ITEM_INFO_RECEIVED" then
            for i,e in pairs(db.slots) do if e.type=="item" and e.id==id and slots[i] then draw(i) end end
        end
        dirty=true
    end)
    panel:HookScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed<(dirty and .05 or 2) then return end
        dirty=false;elapsed=0
        for i,b in ipairs(slots) do if db.slots[i] then live(b,db.slots[i]) end end
    end)
    layout();panel:SetShown(not db.hidden)
    return {panel=panel,toggle=toggle,resize=resize,settings=db,body=body}
end
U.login(function()
    local db=U.profile()
    db.pockets=db.pockets or {}
    db.current=tonumber(db.current) or 1
    if db.current<1 or db.current>4 or db.current%1~=0 then db.current=1 end
    local pockets,tabs={},{}
    local menu=U.window(db,"config",L("EasyPocket · Taschen","EasyPocket · Pockets"),380,318,-190,159,icon,4)
    menu:Hide();menu:EnableMouse(true)
    U.button(menu.bar,"X",348,3,24,24,function() menu:Hide() end)
    local cols,rows,size,toggle
    local function refresh()
        if not menu:IsShown() then return end
        local p=pockets[db.current]
        for i,b in ipairs(tabs) do U.active(b,i==db.current) end
        cols:SetText(tostring(p.settings.cols))
        rows:SetText(tostring(p.settings.rows))
        size.text:SetText(p.settings.small and L("Klein","Small") or L("Normal","Normal"))
        toggle.text:SetText(p.panel:IsShown() and L("Tasche schließen","Close pocket") or L("Tasche öffnen","Open pocket"))
    end
    local function configure(i)
        db.current=i
        menu:Show();refresh()
    end
    for i=1,4 do
        if i>1 then db.pockets[i]=db.pockets[i] or {hidden=true} end
        pockets[i]=makePocket(i==1 and db or db.pockets[i],i,configure,refresh)
        tabs[i]=U.button(menu,L("Tasche ","Pocket ")..i,15+(i-1)*89,54,83,27,function() configure(i) end)
    end
    local function dimension(label,y,k)
        U.label(menu,label,19,y+6,172,U.gold)
        for i,d in ipairs({-1,1}) do
            U.button(menu,i==1 and "–" or "+",203+(i-1)*118,y,42,26,function() pockets[db.current].resize(k,d) end)
        end
        return U.label(menu,"",245,y+6,76,U.ivory,nil,"CENTER")
    end
    cols=dimension(L("Spalten","Columns"),96,"cols")
    rows=dimension(L("Zeilen","Rows"),128,"rows")
    U.label(menu,L("Symbolgröße","Icon size"),19,166,172,U.gold)
    size=U.button(menu,"",203,160,160,26,function() pockets[db.current].resize("small") end)
    U.line(menu,15,199,348,1,U.brass)
    toggle=U.button(menu,"",15,211,170,28,function() pockets[db.current].toggle() end)
    U.button(menu,L("Auf Aktionsleiste","To action bar"),192,211,171,28,function()
        putOnCursor(db.current,pockets[db.current].body)
    end)
    U.small(menu,L("Zauber oder Gegenstand in einen Platz ziehen.","Drag a spell or item into a slot."),17,251,350)
    U.small(menu,L("Links: benutzen · Rechts: Verknüpfung entfernen","Left: use · Right: remove shortcut"),17,270,350)
    U.small(menu,L("Belegung und Größe nur außerhalb des Kampfes ändern.","Edit slots and sizes outside combat."),17,289,350)
    U.mini(db,"EasyPocket",icon,4.56,function(mouse)
        if mouse=="RightButton" then pockets[db.current].toggle() else configure(db.current) end
    end,L("Links: Taschen einrichten\nRechts: Tasche öffnen/schließen","Left: Configure pockets\nRight: Toggle pocket"))
    U.commands("EASYPOCKETFOREVER","ep",function(msg)
        if msg=="reset" then U.reset();return end
        local index=tonumber(msg:match("^([1-4])$"))
        if index then pockets[index].toggle()
        elseif msg=="bar" then putOnCursor(db.current,pockets[db.current].body)
        elseif msg=="options" then configure(db.current)
        else pockets[db.current].toggle() end
    end)
    U.say(L("/ep options · Taschensymbol auf die Aktionsleiste ziehen.","/ep options · Drag the bag icon onto your action bar."))
end)
