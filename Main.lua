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
local function makePocket(db,index,selectPocket)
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
    local slots,edit,selected={},false,nil
    local mode,size,status,cols,rows,close,back,forward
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
    handle:SetScript("OnDragStart",function() putOnCursor(index,body) end)
    U.tip(handle,L("Tasche ","Pocket ")..index,L("Auf die Aktionsleiste ziehen. Legt bei Bedarf ein Charakter-Makro an.","Drag onto your action bar. Creates a character macro if needed."))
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
            b.mask:SetShown(edit and i<=capacity())
            if db.slots[i] then used=used+1 end
            U.color(b.edge,i==selected and U.gold or edit and {.49,.77,.48} or db.slots[i] and U.brass or {.25,.23,.18})
            U.color(b.mask.shade,i==selected and {1,.77,.27,.39} or {.28,.7,.42,.06})
        end
        U.active(mode,edit)
        mode.text:SetText(edit and L("Fertig","Done") or L("Bearbeiten","Edit"))
        status:SetText(selected and (L("Platz ","Swap slot ")..selected..L(" tauschen mit …"," with …")) or edit and L("Ablegen oder Platz wählen","Drop or pick a slot") or (used.." / "..capacity()..L(" · Symbol auf Leiste ziehen"," · Drag icon to bar")))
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
        local gap=db.small and 39 or 48
        local w=math.max(222,20+gap*db.cols)
        local bottom=62+gap*db.rows
        panel:SetSize(w,bottom+86)
        local function place(f,x,y,width)
            f:ClearAllPoints();f:SetPoint("TOPLEFT",x,-y);f:SetWidth(width)
        end
        local mid=math.floor((w-26)/2)
        place(mode,10,bottom+30,w-20)
        place(cols,10,bottom,mid);place(rows,16+mid,bottom,mid)
        cols.text:SetText(L("Breite: ","Width: ")..db.cols)
        rows.text:SetText(L("Höhe: ","Height: ")..db.rows)
        place(status,5,bottom+61,w-10)
        place(close,w-32,3,24)
        place(back,60,30,34);place(forward,w-44,30,34)
        place(size,100,30,w-150)
        size.text:SetText(db.small and L("Größer","Larger") or L("Kleiner","Smaller"))
        for i,b in ipairs(slots) do
            local x=(w-gap*db.cols)/2+2+((i-1)%db.cols)*gap
            local y=60+math.floor((i-1)/db.cols)*gap
            for _,f in ipairs({b,b.mask}) do
                f:ClearAllPoints();f:SetPoint("TOPLEFT",x,-y);f:SetSize(gap-4,gap-4)
            end
            b:SetShown(i<=capacity());b.icon:SetSize(gap-10,gap-10)
        end
    end
    local function resize(k,other)
        if U.lock() then return end
        local val=db[k]%5+1
        if val*db[other]<lastSlot() then
            return U.say(L("Zuerst die letzten belegten Plätze verschieben.","Move the last filled slots first."))
        end
        db[k]=val;selected=nil;layout();paint()
    end
    cols=U.button(panel,"",0,0,96,24,function() resize("cols","rows") end)
    rows=U.button(panel,"",0,0,96,24,function() resize("rows","cols") end)
    close=U.button(panel.bar,"X",0,0,24,24,toggle)
    back=U.button(panel,"<",0,0,34,23,function() selectPocket(index,(index+2)%4+1) end)
    forward=U.button(panel,">",0,0,34,23,function() selectPocket(index,index%4+1) end)
    U.tip(back,L("Vorherige Tasche","Previous pocket"),L("Vier unabhängige Taschen.","Four independent pockets."))
    U.tip(forward,L("Nächste Tasche","Next pocket"),L("Vier unabhängige Taschen.","Four independent pockets."))
    mode=U.button(panel,L("Bearbeiten","Edit"),11,226,182,24,function()
        if U.lock() then return end
        edit=not edit;selected=nil;paint()
    end)
    U.tip(mode,L("Belegung ändern","Edit slots"),L("Zauber oder Item hineinziehen. Zwei Plätze anklicken zum Tauschen. Rechtsklick entfernt nur die Verknüpfung.","Drop a spell or item. Click two slots to swap. Right-click to remove the shortcut."))
    size=U.button(panel,"–",164,4,29,22,function()
        if U.lock() then return end
        db.small=not db.small;layout()
    end)
    U.tip(size,L("Größe wechseln","Change size"),L("Wechselt zwischen normaler und kompakter Tasche.","Switch between normal and compact sizes."))
    status=U.small(panel,"",5,256,194,U.quiet,"CENTER")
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
    panel:HookScript("OnShow",function() db.hidden=false;dirty=true;elapsed=.08 end)
    panel:HookScript("OnHide",function()
        db.hidden=true
        if edit then edit=false;selected=nil;paint() end
    end)
    panel:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    panel:RegisterEvent("PLAYER_REGEN_DISABLED")
    panel:HookScript("OnEvent",function(_,event,id)
        if event=="PLAYER_REGEN_DISABLED" then
            if edit then edit=false;selected=nil;paint() end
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
    local function editMode()
        if U.lock() then return end
        panel:Show();edit=not edit;selected=nil;paint()
    end
    layout();paint();panel:SetShown(not db.hidden)
    return {panel=panel,toggle=toggle,edit=editMode,body=body}
end
U.login(function()
    local db=U.profile()
    db.pockets=db.pockets or {}
    db.current=tonumber(db.current) or 1
    if db.current<1 or db.current>4 then db.current=1 end
    local pockets={}
    local function selectPocket(old,new)
        if U.lock() then return end
        pockets[old].panel:Hide()
        db.current=new
        pockets[new].panel:Show()
    end
    for i=1,4 do
        if i>1 then db.pockets[i]=db.pockets[i] or {hidden=true} end
        pockets[i]=makePocket(i==1 and db or db.pockets[i],i,selectPocket)
    end
    U.mini(db,"EasyPocket",icon,4.56,function(mouse)
        local p=pockets[db.current]
        if mouse=="RightButton" then p.edit() else p.toggle() end
    end,L("Links: Tasche\nRechts: Bearbeiten","Left: Pocket\nRight: Edit"))
    U.commands("EASYPOCKETFOREVER","ep",function(msg)
        if msg=="reset" then U.reset();return end
        local index=tonumber(msg:match("^([1-4])$"))
        if index then pockets[index].toggle()
        elseif msg=="bar" then putOnCursor(db.current,pockets[db.current].body)
        else pockets[db.current].toggle() end
    end)
    U.say(L("/ep · Taschensymbol oben links auf die Aktionsleiste ziehen.","/ep · Drag the top left bag icon onto your action bar."))
end)
