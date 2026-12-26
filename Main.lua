local _,U=...
local L=U.L
local icon=U.media.."EasyPocketIcon"
local icons={133632,134829,134400,132623,134414,133784,135907,134419,132794,134712,133971,135966,
    132272,135145,132337,134062,134940,132761,
    132355,132350,132347,132282,132223,132339,132335,132147,132222,
    135812,135846,135940,135922,136048,136116,136243,136197,136235,
    133640,133641,133642,133643,133644,133645,133646,133647,133648,
    132161,132165,132203,132185,132211,132261,132270,132248,132262}
local function title(db,index)
    return db.label or L("Tasche ","Pocket ")..index
end
local visibility={L("Manuell","Manual"),L("Im Kampf","In combat"),L("Außer Kampf","Out of combat"),L("Angriff oder Kampf","Attack or combat")}
local function macroInfo(name)
    if not GetMacroIndexByName or not GetMacroInfo then return end
    local i=GetMacroIndexByName(name)
    if not i or i<1 then return end
    local current,art=GetMacroInfo(i)
    if not U.private(current) and current==name then return current,art end
end
local function readShortcut()
    local kind,id,_,spell=GetCursorInfo()
    if U.private(kind) or U.private(id) or U.private(spell) then return end
    if kind=="action" and GetActionInfo and type(id)=="number" then
        kind,id=GetActionInfo(id)
        if U.private(kind) or U.private(id) then return end
    elseif kind=="spell" then id=spell end
    if type(id)~="number" or id<1 or id%1~=0 then return end
    if kind=="spell" or kind=="item" then return {type=kind,id=id} end
    if kind=="macro" and GetMacroInfo and GetMacroIndexByName then
        local name=GetMacroInfo(id)
        if not U.private(name) and type(name)=="string" and name~="" and GetMacroIndexByName(name)==id then
            return {type="macro",name=name}
        end
    elseif (kind=="petaction" or kind=="pet") and id<=10 and GetPetActionInfo and GetPetActionInfo(id) then
        return {type="pet",id=id}
    end
end
local function shortcutIcon(e)
    local tex
    if e and e.type=="spell" then
        local name;name,tex=U.spell(e.id)
    elseif e and e.type=="macro" then
        local name;name,tex=macroInfo(e.name)
    elseif e and e.type=="pet" and GetPetActionInfo then
        local name,token
        name,tex,token=GetPetActionInfo(e.id)
        if token and type(tex)=="string" then tex=_G[tex] or tex end
    elseif e and e.type=="item" then
        if C_Item and C_Item.GetItemIconByID then tex=C_Item.GetItemIconByID(e.id)
        elseif GetItemIcon then tex=GetItemIcon(e.id) end
    end
    if not U.private(tex) and (type(tex)=="number" or type(tex)=="string") then return tex end
end
local function pocketArt(db)
    return db.customArt or icons[db.art]
end
local function shortcutTip(b,e)
    if not e then return end
    if e.type=="macro" then
        GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
        GameTooltip:AddLine(e.name,1,.85,.55)
        GameTooltip:AddLine(macroInfo(e.name) and L("Makro","Macro") or L("Makro fehlt","Missing macro"))
        GameTooltip:Show()
    elseif e.type=="pet" then
        GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
        if GameTooltip.SetPetAction and GetPetActionInfo and GetPetActionInfo(e.id) then
            GameTooltip:SetPetAction(e.id)
        end
        GameTooltip:AddLine(L("Pet-Aktionsplatz ","Pet action slot ")..e.id,1,.85,.55)
        GameTooltip:Show()
    else U.tooltip(b,e) end
    -- Some pocket actions produce plain lines with no tooltipData.
    -- Hand off the exact owner and visible action only, never macro text.
    local api=_G.EasyToolipAPI
    if api and api.PocketTooltip then
        pcall(function() api.PocketTooltip(b,e.type,e.id,shortcutIcon(e)) end)
    end
end
local function inventory(id)
    if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(id) end
    if GetItemCount then return GetItemCount(id) end
end
local function cooldown(e)
    if e.type=="macro" then
        if not GetMacroSpell then return end
        local id=GetMacroSpell(e.name)
        if U.private(id) or type(id)~="number" then return end
        e={type="spell",id=id}
    elseif e.type=="pet" then
        if GetPetActionCooldown then return GetPetActionCooldown(e.id) end
        return
    end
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
local function putOnCursor(index,body,file)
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
            id=CreateMacro(name,file,body,true)
        elseif EditMacro then
            local _,current=GetMacroInfo(id)
            if current~=file then
                local updated=EditMacro(id,name,file,body)
                if type(updated)=="number" and updated>0 then id=updated end
            end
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
-- Draw the client's action-bar artwork on our own secure buttons.
-- The built-in action-button mixin would take over the action slot.
local function slotArt(b)
    local base="UI-HUD-ActionBar-IconFrame"
    local function atlas(layer,key)
        local tx=b:CreateTexture(nil,layer)
        if not tx.SetAtlas then return end
        if C_Texture and C_Texture.GetAtlasInfo and not C_Texture.GetAtlasInfo(key) then return end
        if not pcall(tx.SetAtlas,tx,key,false) then return end
        tx:SetAllPoints(b)
        return tx
    end
    b.slotFrame=atlas("OVERLAY",base)
    if b.slotFrame then
        b.slotBack=atlas("BACKGROUND",base.."-Background")
        b.slotInset=atlas("BORDER","ui-hud-actionbar-iconframe-slot")
        local over=atlas("HIGHLIGHT",base.."-Mouseover")
        if over then over:SetBlendMode("ADD") end
        local down=atlas("ARTWORK",base.."-Down")
        if down then b:SetPushedTexture(down) end
        if b.CreateMaskTexture and b.icon.AddMaskTexture then
            local mask=b:CreateMaskTexture()
            if pcall(mask.SetAtlas,mask,base.."-Mask",true) then
                -- The native mask has a transparent margin outside the 45-unit button.
                -- Stretching that whole texture into the button shrinks the icon.
                b.maskWidth,b.maskHeight=mask:GetWidth(),mask:GetHeight()
                mask:SetPoint("CENTER",b.icon,"CENTER")
                b.icon:AddMaskTexture(mask)
                b.slotMask=mask
            end
        end
    else
        -- Independent edges keep the empty center clear even without the atlas.
        b.fallbackEdges={}
        for _,edge in ipairs({"TOP","BOTTOM","LEFT","RIGHT"}) do
            local t=b:CreateTexture(nil,"BORDER")
            if edge=="TOP" or edge=="BOTTOM" then
                t:SetPoint(edge.."LEFT");t:SetPoint(edge.."RIGHT");t:SetHeight(1)
            else
                t:SetPoint("TOP"..edge);t:SetPoint("BOTTOM"..edge);t:SetWidth(1)
            end
            b.fallbackEdges[#b.fallbackEdges+1]=t
        end
        b.slotBack=U.fill(b,{.08,.07,.06},"BACKGROUND",0,1)
        U.fill(b,{1,.84,.50,.23},"HIGHLIGHT")
    end
end
local function fitSlot(b,size)
    if b.slotFrame then
        b.slotFrame:ClearAllPoints();b.slotFrame:SetPoint("TOPLEFT",b,"TOPLEFT",0,0)
        b.slotFrame:SetSize(size*46/45,size)
    end
    local inset=b.slotMask and 0 or 2
    b.icon:ClearAllPoints()
    b.icon:SetPoint("TOPLEFT",b,"TOPLEFT",inset,-inset)
    b.icon:SetSize(size-2*inset,size-2*inset)
    if b.slotMask then
        b.slotMask:SetSize(b.maskWidth*size/45,b.maskHeight*size/45)
    end
end
local function gridSample(menu)
    local f=U.inset(menu,322,148,291,174)
    local badge=U.icon(f,nil,9,7,18,true)
    local label=U.small(f,"",35,10,218,U.gold)
    U.label(f,"×",259,8,24,U.ivory,"GameFontNormalLarge","CENTER")
    local cells={}
    for i=1,25 do
        local b=CreateFrame("Button",nil,f)
        b:EnableMouse(false);b.sampleSlot=i
        b.icon=U.icon(b,nil,0,0,24,true)
        slotArt(b)
        if b.fallbackEdges then
            for _,edge in ipairs(b.fallbackEdges) do U.color(edge,U.brass) end
        end
        cells[i]=b
    end
    return function(d,index)
        badge:SetTexture(pocketArt(d));label:SetText(title(d,index))
        f.edge:SetShown(not d.minimal);f.inside:SetShown(not d.minimal)
        local size=(d.small and 35 or 44)*.57
        local dx,dy=size*(1+1.2/44),size*(1+2.4/44)
        local left=(291-size-dx*(d.cols-1))/2
        local top=34+(134-size-dy*(d.rows-1))/2
        for i,b in ipairs(cells) do
            b:SetShown(i<=d.cols*d.rows)
            if i<=d.cols*d.rows then
                local entry=d.slots[i]
                local ok,file=pcall(shortcutIcon,entry)
                b.icon:SetTexture(ok and file or (entry and 134400))
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT",left+((i-1)%d.cols)*dx,-top-math.floor((i-1)/d.cols)*dy)
                b:SetSize(size,size);fitSlot(b,size)
                if b.slotBack then b.slotBack:SetShown(not entry and not d.minimal) end
                if b.slotInset then b.slotInset:SetShown(not entry and not d.minimal) end
            end
        end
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
    if not icons[db.art] then db.art=index end
    if type(db.label)~="string" or db.label=="" then db.label=nil end
    local panel=U.window(db,"pos",title(db,index),230,318,305+index*9,-34-index*9,pocketArt(db),(index-1)*.7)
    local trim={}
    local function remember(region)
        if region and region:IsShown() then trim[#trim+1]=region end
    end
    for _,key in ipairs({"PortraitContainer","TitleContainer","NineSlice","FrameGlow","Bg","Inset","TopTileStreaks"}) do
        remember(panel[key])
    end
    if panel.GetRegions then for _,r in ipairs({panel:GetRegions()}) do remember(r) end end
    if panel.bar.GetRegions then for _,r in ipairs({panel.bar:GetRegions()}) do remember(r) end end
    local smallTitle=U.small(panel.bar,"",31,6,104,U.gold)
    smallTitle:SetShadowOffset(1,-1);smallTitle:SetShadowColor(0,0,0,1)
    local function slotBackground(b,e)
        local fill=not e and not db.minimal
        if b.slotBack then b.slotBack:SetShown(fill) end
        if b.slotInset then b.slotInset:SetShown(fill) end
    end
    local slots={}
    local close
    local function toggle()
        if U.lock() then return end
        panel:SetShown(not panel:IsShown())
    end
    -- One state transition per combat change. A manual toggle between
    -- changes remains in effect until the next transition.
    local controller,attacking
    local function attackState()
        local query=C_Spell and C_Spell.IsCurrentSpell or IsCurrentSpell
        if query then
            local ok,on=pcall(query,6603)
            if ok and not U.private(on) and on~=nil then return on==true or on==1 end
        end
        return attacking or false
    end
    local function setVisibility(mode)
        if U.lock() then return end
        local previous=db.visibility or 1
        if mode~=2 and mode~=3 and mode~=4 then mode=1 end
        if mode==1 and not controller then
            db.visibility=1;panel:SetShown(not db.hidden);return
        end
        local ok=pcall(function()
            if not (RegisterStateDriver and UnregisterStateDriver) then error("state driver") end
            if not controller then
                controller=CreateFrame("Frame",nil,UIParent,"SecureHandlerStateTemplate")
                controller:SetFrameRef("pocket",panel)
                controller:SetAttribute("_onstate-pocket",[[
                    local p=self:GetFrameRef("pocket")
                    if newstate=="open" then p:Show()
                    elseif newstate=="closed" then p:Hide() end
                ]])
            else
                UnregisterStateDriver(controller,"pocket")
                controller:SetAttribute("state-pocket",nil)
            end
            db.visibility=mode
            if mode==1 then
                panel:SetShown(not db.hidden)
            else
                local condition=mode~=3 and "[combat] open; closed" or "[combat] closed; open"
                RegisterStateDriver(controller,"pocket",condition)
                if mode==4 then attacking=attackState() end
                panel:SetShown(mode==3 or (mode==4 and attacking))
            end
        end)
        if not ok then
            if controller and UnregisterStateDriver then pcall(UnregisterStateDriver,controller,"pocket") end
            db.visibility=1
            panel:SetShown(not db.hidden)
            U.say(L("Automatik nicht verfügbar. Tasche bleibt manuell.","Automatic visibility unavailable. Using manual mode."))
        end
        if previous~=db.visibility then refresh() end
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
    local badge=U.icon(handle,pocketArt(db),0,0,23,true)
    local dragged=false
    handle:RegisterForClicks("LeftButtonUp")
    handle:SetScript("OnMouseDown",function() dragged=false end)
    handle:SetScript("OnDragStart",function() dragged=true;putOnCursor(index,body,pocketArt(db)) end)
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
        local tex=shortcutIcon(e)
        if b.fallbackEdges then
            for _,edge in ipairs(b.fallbackEdges) do U.color(edge,e and U.brass or {.4,.36,.25}) end
        end
        slotBackground(b,e)
        b.icon:SetTexture(tex or (e and 134400 or nil))
        b.icon:SetDesaturated(false)
        b.count:SetText("")
        if e then live(b,e) elseif b.cool and b.cool.Clear then pcall(b.cool.Clear,b.cool) end
    end
    local function apply(i)
        local b,e=slots[i],db.slots[i]
        local kind=e and e.type
        if kind=="macro" and not macroInfo(e.name) then kind=nil end
        b:SetAttribute("type1",kind)
        b:SetAttribute("macro1",kind=="macro" and e.name or nil)
        b:SetAttribute("action1",kind=="pet" and e.id or nil)
        b:SetAttribute("spell1",e and e.type=="spell" and e.id or nil)
        b:SetAttribute("item1",e and e.type=="item" and ("item:"..e.id) or nil)
        draw(i)
    end
    local function layout()
        local size=db.small and 35 or 44
        -- The native rims leave about 4 UI units visible at the normal size.
        -- Increase that gap by 30% across and 60% down, preserving the hit area.
        local rimGap=4*size/44
        local stepX,stepY=size+rimGap*.30,size+rimGap*.60
        local gridWidth=size+stepX*(db.cols-1)
        local gridHeight=size+stepY*(db.rows-1)
        local compact=db.minimal
        local w=math.max(compact and 96 or 190,(compact and 10 or 24)+gridWidth)
        local header=compact and 37 or 51
        panel:SetSize(w,header+(compact and 7 or 13)+gridHeight)
        local label=title(db,index)
        if panel.easyNative then
            panel:SetTitle(label);panel:SetPortraitTextureRaw(pocketArt(db))
        elseif panel.easyTitle then panel.easyTitle:SetText(label) end
        for _,region in ipairs(trim) do region:SetShown(not compact) end
        smallTitle:SetWidth(w-63);smallTitle:SetText(label);smallTitle:SetShown(compact)
        handle:ClearAllPoints()
        handle:SetPoint("TOPLEFT",panel,"TOPLEFT",compact and 4 or panel.easyNative and -5 or 4,
            compact and -2 or panel.easyNative and 5 or -4)
        handle:SetSize(compact and 22 or side,compact and 22 or side)
        badge:SetTexture(pocketArt(db));badge:SetShown(compact or not panel.easyNative)
        close:ClearAllPoints();close:SetPoint("TOPRIGHT",-5,-3)
        for i,b in ipairs(slots) do
            local x=(w-gridWidth)/2+((i-1)%db.cols)*stepX
            local y=header+math.floor((i-1)/db.cols)*stepY
            b:ClearAllPoints();b:SetPoint("TOPLEFT",x,-y);b:SetSize(size,size)
            b:SetShown(i<=capacity())
            slotBackground(b,db.slots[i])
            fitSlot(b,size)
        end
    end
    local function resize(k,delta)
        if U.lock() then return end
        if k=="small" or k=="minimal" then db[k]=not db[k]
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
        local ok,entry=pcall(readShortcut)
        if not ok or not entry then
            U.say(L("Zauber, Makro, Pet-Aktion oder Gegenstand ablegen.","Drop a spell, macro, pet action or item."))
            return
        end
        GameTooltip:Hide()
        db.slots[i]=entry
        ClearCursor();apply(i);refresh();return true
    end
    close=U.button(panel.bar,"X",0,0,24,24,toggle)
    for i=1,25 do
        local b=CreateFrame("Button",nil,panel,"SecureActionButtonTemplate")
        slots[i]=b
        b.slotIndex=i;b:SetSize(42,42);b:SetAttribute("useOnKeyDown",false)
        b.icon=U.icon(b,nil,3,3,36,true)
        slotArt(b)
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
                GameTooltip:Hide();db.slots[i]=nil;apply(i);refresh()
            elseif blocked then
                blocked=false
                if InCombatLockdown() then self.pending=true;return end
                if received or not GetCursorInfo() or not drop(i) then apply(i) end
            end
            received=false
        end)
        b:SetScript("OnEnter",function(self) shortcutTip(self,db.slots[i]) end)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
        apply(i)
    end
    local elapsed,dirty=0,true
    for _,event in ipairs({"PLAYER_ENTER_COMBAT","PLAYER_LEAVE_COMBAT","CURRENT_SPELL_CAST_CHANGED","ACTIONBAR_UPDATE_STATE","BAG_UPDATE_DELAYED","BAG_UPDATE_COOLDOWN","SPELL_UPDATE_COOLDOWN","PLAYER_EQUIPMENT_CHANGED","UPDATE_MACROS","PET_BAR_UPDATE","UNIT_PET","PET_BAR_UPDATE_COOLDOWN"}) do
        pcall(panel.RegisterEvent,panel,event)
    end
    panel:HookScript("OnShow",function() if db.visibility==1 then db.hidden=false end;dirty=true;elapsed=.08;refresh() end)
    panel:HookScript("OnHide",function() if db.visibility==1 then db.hidden=true end;refresh() end)
    panel:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    panel:RegisterEvent("PLAYER_REGEN_ENABLED")
    panel:HookScript("OnEvent",function(_,event,id)
        if event=="PLAYER_ENTER_COMBAT" or event=="PLAYER_LEAVE_COMBAT" then
            attacking=event=="PLAYER_ENTER_COMBAT"
            if db.visibility==4 and not InCombatLockdown() then panel:SetShown(attacking) end
            return
        elseif event=="CURRENT_SPELL_CAST_CHANGED" or event=="ACTIONBAR_UPDATE_STATE" then
            if db.visibility==4 and not InCombatLockdown() then
                local active=attackState()
                if active~=attacking then attacking=active;panel:SetShown(active) end
            end
            return
        end
        if event=="PLAYER_REGEN_ENABLED" then
            if db.visibility==4 and not InCombatLockdown() then attacking=attackState();panel:SetShown(attacking) end
            for i,b in ipairs(slots) do if b.pending then b.pending=nil;apply(i) end end
        elseif event=="UPDATE_MACROS" or event=="PET_BAR_UPDATE" or event=="UNIT_PET" then
            for i,e in pairs(db.slots) do
                if slots[i] and (e.type=="macro" or e.type=="pet") then
                    if InCombatLockdown() then slots[i].pending=true;draw(i) else apply(i) end
                end
            end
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
    layout();setVisibility(db.visibility)
    return {panel=panel,toggle=toggle,resize=resize,settings=db,body=body,layout=layout,visibility=setVisibility}
end
U.login(function()
    local db=U.profile()
    db.pockets=db.pockets or {}
    db.current=tonumber(db.current) or 1
    if db.current<1 or db.current>6 or db.current%1~=0 then db.current=1 end
    local pockets,tabs,choices={},{},{}
    local artPage,counter=1,nil
    local menu=U.window(db,"config","EasyPocket",632,526,-316,263,icon,4.2)
    menu:Hide();menu:EnableMouse(true)
    local cols,rows,size,toggle,combatMode
    local styles={}
    local sample=gridSample(menu)
    U.line(menu,17,110,598,1,U.brass)
    U.line(menu,306,124,1,326,U.brass)
    U.label(menu,L("Name","Name"),18,132,65,U.gold)
    U.label(menu,L("Vorschau","Preview"),323,124,280,U.gold)
    local name=CreateFrame("EditBox",nil,menu,"InputBoxTemplate")
    name:SetPoint("TOPLEFT",87,-124);name:SetSize(201,28);name:SetAutoFocus(false);name:SetMaxLetters(20)
    local editing
    local function rename()
        if not editing then return end
        local p=pockets[editing]
        editing=nil
        if not p or U.lock() then return end
        local value=name:GetText():gsub("[|%c]",""):match("^%s*(.-)%s*$")
        p.settings.label=value~="" and value or nil
        p.layout();sample(p.settings,db.current)
        name:SetText(title(p.settings,db.current))
    end
    name:SetScript("OnEditFocusGained",function() editing=db.current;name:HighlightText() end)
    name:SetScript("OnEditFocusLost",rename)
    name:SetScript("OnEnterPressed",function() rename();name:ClearFocus() end)
    name:SetScript("OnEscapePressed",function()
        editing=nil;name:ClearFocus();name:SetText(title(pockets[db.current].settings,db.current))
    end)
    U.button(menu.bar,"X",599,3,24,24,function() rename();menu:Hide() end)
    local function refresh()
        if not menu:IsShown() then return end
        local p=pockets[db.current]
        if not p then return end
        for i,b in ipairs(tabs) do
            U.color(b.edge,i==db.current and U.gold or U.brass)
            b.art:SetTexture(pocketArt(pockets[i].settings))
            b.number:SetTextColor(unpack(i==db.current and U.gold or U.ivory))
        end
        if counter then counter:SetText(artPage.." / "..(#icons/18)) end
        for i,b in ipairs(choices) do
            b.preset=(artPage-1)*18+i
            b.art:SetTexture(icons[b.preset])
            U.color(b.edge,not p.settings.customArt and b.preset==p.settings.art and U.gold or U.brass)
        end
        if not editing then name:SetText(title(p.settings,db.current)) end
        cols:SetText(tostring(p.settings.cols));rows:SetText(tostring(p.settings.rows))
        size.text:SetText(p.settings.small and L("Klein","Small") or L("Normal","Normal"))
        U.active(styles[1],not p.settings.minimal);U.active(styles[2],p.settings.minimal)
        sample(p.settings,db.current)
        combatMode.text:SetText(visibility[p.settings.visibility])
        toggle.text:SetText(p.panel:IsShown() and L("Tasche schließen","Close pocket") or L("Tasche öffnen","Open pocket"))
    end
    local function configure(i)
        rename();name:ClearFocus();db.current=i
        artPage=math.floor((pockets[i].settings.art-1)/18)+1
        menu:Show();refresh()
    end
    local function chooseArt(index,preset)
        if U.lock() then return end
        local p=pockets[index]
        local file=icons[preset]
        if preset then p.settings.art=preset;p.settings.customArt=nil
        else
            local ok,entry=pcall(readShortcut)
            if not ok or not entry then return end
            file=shortcutIcon(entry)
            if not file then return end
            p.settings.customArt=file
            ClearCursor()
        end
        p.layout();refresh()
        if GetMacroIndexByName and GetMacroInfo and EditMacro then
            for _,prefix in ipairs({"EasyPocket","EPForever"}) do
                local key=prefix..index
                local id=GetMacroIndexByName(key)
                if id and id>0 then
                    local _,_,body=GetMacroInfo(id)
                    if not U.private(body) and body==p.body then pcall(EditMacro,id,key,file,p.body) end
                end
            end
        end
    end
    local function iconButton(parent,x,y,len,texture)
        local b=CreateFrame("Button",nil,parent)
        b:SetSize(len,len);b:SetPoint("TOPLEFT",x,-y)
        U.skin(b);b.art=U.icon(b,texture,3,3,len-6,true)
        U.fill(b,{1,.84,.50,.23},"HIGHLIGHT")
        return b
    end
    for i=1,6 do
        if i>1 then db.pockets[i]=db.pockets[i] or {hidden=true} end
        local p=makePocket(i==1 and db or db.pockets[i],i,configure,refresh)
        pockets[i]=p
        local b=iconButton(menu,83+(i-1)*82,42,52,pocketArt(p.settings))
        tabs[i]=b
        b.number=U.label(b,tostring(i),29,31,18,U.ivory,"NumberFontNormal","RIGHT")
        b.number:SetShadowOffset(1,-1);b.number:SetShadowColor(0,0,0,1)
        b:RegisterForDrag("LeftButton");b:RegisterForClicks("LeftButtonUp")
        local dragged=false
        b:SetScript("OnMouseDown",function() dragged=false end)
        b:SetScript("OnDragStart",function()
            dragged=true;putOnCursor(i,p.body,pocketArt(p.settings))
        end)
        b:SetScript("OnReceiveDrag",function() chooseArt(i) end)
        b:SetScript("OnClick",function()
            if dragged then return end
            if GetCursorInfo() then chooseArt(i) else configure(i) end
        end)
        b:SetScript("OnEnter",function(self)
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT");GameTooltip:AddLine(title(p.settings,i),1,.8,.42)
            GameTooltip:AddLine(L("Aktion ablegen, um ihr Symbol zu übernehmen","Drop an action here to use its icon"),1,.8,.42)
            GameTooltip:AddLine(L("Umschalt + Ziehen entfernt den Leistenplatz.","Shift-drag off the action bar to remove the shortcut."),.85,.85,.85)
            GameTooltip:AddLine(L("Ziehen für Aktionsleiste","Drag to action bar"),.9,.9,.82);GameTooltip:Show()
        end)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    end
    U.label(menu,L("Taschensymbol","Pocket icon"),18,175,145,U.gold)
    local function page(step)
        artPage=(artPage-1+step)%(#icons/18)+1;refresh()
    end
    U.choice(menu,"<",186,170,26,23,function() page(-1) end)
    counter=U.label(menu,"",212,175,50,U.ivory,nil,"CENTER")
    U.choice(menu,">",262,170,26,23,function() page(1) end)
    for i=1,18 do
        local b=iconButton(menu,18+((i-1)%6)*46,207+math.floor((i-1)/6)*46,40,icons[i])
        choices[i]=b
        b:SetScript("OnClick",function() chooseArt(db.current,b.preset) end)
    end
    U.label(menu,L("Öffnen","Open"),18,367,74,U.gold)
    combatMode=U.dropdown(menu,94,360,195,visibility,function(i)
        pockets[db.current].visibility(i);refresh()
    end)
    U.tip(combatMode,L("Sichtbarkeit","Visibility"),L("Angriff öffnet die Tasche bereits beim Aktivieren des automatischen Angriffs.",
        "Attack or combat opens as soon as auto-attack starts, even before the first hit."))
    U.small(menu,L("Eigenes Symbol gewünscht?","Use a custom icon"),18,405,278,U.gold)
    U.small(menu,L("Aktion auf das Taschensymbol oben ziehen.","Drop an action on a pocket icon above."),18,426,278)
    local function dimension(label,x,k)
        U.label(menu,label,x,343,68)
        for i,d in ipairs({-1,1}) do
            U.choice(menu,i==1 and "−" or "+",x+66+(i-1)*49,338,23,23,function() pockets[db.current].resize(k,d) end)
        end
        return U.label(menu,"",x+89,343,26,U.gold,nil,"CENTER")
    end
    cols=dimension(L("Spalten","Columns"),323,"cols");rows=dimension(L("Zeilen","Rows"),475,"rows")
    U.label(menu,L("Platzgröße","Slot size"),323,378,113)
    size=U.dropdown(menu,443,371,170,{L("Normal","Normal"),L("Klein","Small")},function(n)
        local p=pockets[db.current]
        if (not not p.settings.small)~=(n==2) then p.resize("small") end
    end)
    for i,label in ipairs({L("Fenster","Framed"),"Minimal"}) do
        local b=U.choice(menu,label,323+(i-1)*150,409,140,34,function()
            local p=pockets[db.current]
            if (not not p.settings.minimal)~=(i==2) then p.resize("minimal") end
        end)
        styles[i]=b
        if i==1 then U.line(b,8,7,22,20,U.brass);U.line(b,9,11,20,15,U.coal) end
        for j=0,3 do U.line(b,11+j%2*9,13+math.floor(j/2)*7,7,6,U.gold,"OVERLAY") end
    end
    U.line(menu,17,458,598,1,U.brass)
    toggle=U.button(menu,"",443,474,170,30,function() pockets[db.current].toggle() end)
    U.small(menu,L("Taschensymbol oben auf die Aktionsleiste ziehen.",
        "Drag a pocket icon above to an action bar. Shift-drag to remove."),18,470,415,U.gold)
    U.small(menu,L("Zauber, Makros, Pet-Aktionen oder Gegenstände hineinziehen.",
        "Drop spells, macros, pet actions or items into the open pocket."),18,487,415)
    U.small(menu,L("Links benutzen · Rechts entfernen · Außerhalb des Kampfes ändern",
        "Left to use · Right to remove · Edit outside combat"),18,504,415)
    U.mini(db,"EasyPocket",icon,4.56,function(mouse)
        if mouse=="RightButton" then pockets[db.current].toggle() else configure(db.current) end
    end,L("Links: Taschen einrichten\nRechts: Tasche öffnen/schließen","Left: Configure pockets\nRight: Toggle pocket"))
    U.commands("EASYPOCKETFOREVER","ep",function(msg)
        if msg=="reset" then U.reset();return end
        local index=tonumber(msg:match("^([1-6])$"))
        if index then pockets[index].toggle()
        elseif msg=="bar" then
            local p=pockets[db.current];putOnCursor(db.current,p.body,pocketArt(p.settings))
        elseif msg=="options" then configure(db.current)
        else pockets[db.current].toggle() end
    end)
    U.say(L("/ep options · Taschensymbol auf die Aktionsleiste ziehen.","/ep options · Drag a pocket icon to the action bar."))
end)
