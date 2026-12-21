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
U.login(function()
    local db=U.profile();db.slots=db.slots or {}
    local panel=U.window(db,"pos","EasyPocket",204,274,305,-58,icon)
    local slots,edit,selected={},false,nil
    local mode,size,status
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
    local function paint()
        local used=0
        for i,b in ipairs(slots) do
            b.mask:SetShown(edit)
            if db.slots[i] then used=used+1 end
            U.color(b.edge,i==selected and U.gold or edit and {.49,.77,.48} or db.slots[i] and U.brass or {.25,.23,.18})
            U.color(b.mask.shade,i==selected and {1,.77,.27,.39} or {.28,.7,.42,.06})
        end
        U.active(mode,edit)
        mode.text:SetText(edit and L("Fertig","Done") or L("Bearbeiten","Edit"))
        status:SetText(selected and (L("Platz ","Swap slot ")..selected..L(" tauschen mit …"," with …")) or edit and L("Ablegen oder Platz wählen","Drop or pick a slot") or (used..L(" / 16 belegt"," / 16 filled")))
    end
    local function set(i,remove)
        if not edit or U.lock() then return end
        GameTooltip:Hide()
        if remove then db.slots[i]=nil
        elseif GetCursorInfo() then
            local kind,id=U.cursor(true)
            if not id then return end
            db.slots[i]={type=kind,id=id};ClearCursor()
        elseif selected then
            db.slots[i],db.slots[selected]=db.slots[selected],db.slots[i]
            apply(selected)
        elseif db.slots[i] then selected=i;paint();return
        else return end
        selected=nil;apply(i);paint()
    end
    local function layout()
        local gap=db.small and 39 or 46
        local w=20+gap*4
        panel:SetSize(w,90+gap*4)
        mode:ClearAllPoints();mode:SetPoint("TOPLEFT",11,-42-gap*4);mode:SetWidth(w-22)
        status:ClearAllPoints();status:SetPoint("TOPLEFT",5,-72-gap*4);status:SetWidth(w-10)
        size:ClearAllPoints();size:SetPoint("TOPLEFT",w-40,-4)
        size.text:SetText(db.small and "+" or "–")
        for i,b in ipairs(slots) do
            local x,y=12+((i-1)%4)*gap,40+math.floor((i-1)/4)*gap
            for _,f in ipairs({b,b.mask}) do
                f:ClearAllPoints();f:SetPoint("TOPLEFT",x,-y);f:SetSize(gap-4,gap-4)
            end
            b.icon:SetSize(gap-10,gap-10)
        end
    end
    mode=U.button(panel,L("Bearbeiten","Edit"),11,226,182,24,function()
        if U.lock() then return end
        edit=not edit;selected=nil;paint()
    end)
    U.tip(mode,L("Belegung ändern","Edit slots"),L("Zauber oder Item hineinziehen. Zwei Plätze anklicken zum Tauschen. Rechtsklick entfernt nur die Verknüpfung.","Drop a spell or item. Click two slots to swap. Right-click to remove the shortcut."))
    size=U.button(panel.bar,"–",164,4,29,22,function()
        if U.lock() then return end
        db.small=not db.small;layout()
    end)
    U.tip(size,L("Größe wechseln","Change size"),L("Wechselt zwischen normaler und kompakter Tasche.","Switch between normal and compact sizes."))
    status=U.small(panel,"",5,256,194,U.quiet,"CENTER")
    for i=1,16 do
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
        local mask=CreateFrame("Button",nil,panel)
        mask:SetFrameLevel(b:GetFrameLevel()+5)
        mask.shade=U.fill(mask,{.28,.7,.42,.06})
        U.fill(mask,{1,.82,.4,.24},"HIGHLIGHT")
        mask:RegisterForClicks("LeftButtonUp","RightButtonUp")
        mask:SetScript("OnReceiveDrag",function() set(i,false) end)
        mask:SetScript("OnClick",function(_,mouse) set(i,mouse=="RightButton") end)
        b.mask=mask;mask:Hide()
        for _,f in ipairs({b,mask}) do
            f:SetScript("OnEnter",function(self) U.tooltip(self,db.slots[i]) end)
            f:SetScript("OnLeave",function() GameTooltip:Hide() end)
        end
        apply(i)
    end
    local elapsed,dirty=0,true
    for _,event in ipairs({"BAG_UPDATE_DELAYED","BAG_UPDATE_COOLDOWN","SPELL_UPDATE_COOLDOWN","PLAYER_EQUIPMENT_CHANGED"}) do
        pcall(panel.RegisterEvent,panel,event)
    end
    panel:SetScript("OnShow",function() dirty=true;elapsed=.08 end)
    panel:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    panel:RegisterEvent("PLAYER_REGEN_DISABLED")
    panel:SetScript("OnEvent",function(_,event,id)
        if event=="PLAYER_REGEN_DISABLED" then
            if edit then edit=false;selected=nil;paint() end
        elseif event=="GET_ITEM_INFO_RECEIVED" then
            for i,e in pairs(db.slots) do if e.type=="item" and e.id==id and slots[i] then draw(i) end end
        end
        dirty=true
    end)
    panel:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed<(dirty and .05 or 2) then return end
        dirty=false;elapsed=0
        for i,b in ipairs(slots) do if db.slots[i] then live(b,db.slots[i]) end end
    end)
    local function toggle()
        if U.lock() then return end
        db.hidden=panel:IsShown();panel:SetShown(not db.hidden)
        edit=false;selected=nil;paint()
    end
    U.mini(db,"EasyPocket",icon,4.56,function(mouse)
        if mouse=="RightButton" then
            if U.lock() then return end
            if db.hidden then toggle() end
            edit=not edit;selected=nil;paint()
        else toggle() end
    end,L("Links: Tasche\nRechts: Bearbeiten","Left: Pocket\nRight: Edit"))
    U.commands("EASYPOCKETFOREVER","ep",function(msg)
        if msg=="reset" then U.reset() else toggle() end
    end)
    layout();paint();panel:SetShown(not db.hidden)
    U.say(L("/ep · Tasche    Rechtsklick auf das Minimap-Symbol · Bearbeiten","/ep · Pocket    Right-click the minimap button to edit"))
end)
