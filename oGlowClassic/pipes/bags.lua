-- TODO:
--  - Prevent unnecessary double updates.
--  - Write a description.

local legacyHooked
local modernUpdateAllHooked
local _E
local baganatorHooked
local baganatorSkinListenerRegistered
local bagOpenHooks
local hookedModernFrames = setmetatable({}, {__mode = 'k'})
local hookedBaganatorButtons = setmetatable({}, {__mode = 'k'})

local pipe = function(self)
	if not (C_Container and C_Container.GetContainerItemLink) then
		return
	end

	if(oGlowClassic:IsPipeEnabled'bags') then
		local id = self:GetID()
		local name = self:GetName()
		local size = self.size
		for i=1, size do
			local bid = size - i + 1
			local slotFrame = _G[name .. 'Item' .. bid]
			local slotLink = C_Container.GetContainerItemLink(id, i)

			oGlowClassic:CallFilters('bags', 'Border', slotFrame, _E and slotLink)
		end
	end
end

-- The combined backpack uses pooled item buttons. It has no legacy
-- ContainerFrame_Update callback or name-based Item1..ItemN buttons.
local function pipeModernContainer(frame)
	if not (_E and frame and frame.Items and frame.EnumerateValidItems and C_Container and C_Container.GetContainerItemLink) then
		return
	end

	for _, button in frame:EnumerateValidItems() do
		if button and button.GetBagID and button.GetID then
			local bagID, slotID = button:GetBagID(), button:GetID()
			if bagID ~= nil and slotID ~= nil then
				oGlowClassic:CallFilters('bags', 'Border', button, C_Container.GetContainerItemLink(bagID, slotID))
			else
				oGlowClassic:CallFilters('bags', 'Border', button, false)
			end
		end
	end
end

local function hookModernContainerFrame(frame)
	if not (frame and frame.UpdateItems and frame.EnumerateValidItems and hooksecurefunc) or hookedModernFrames[frame] then
		return
	end

	hooksecurefunc(frame, 'UpdateItems', pipeModernContainer)
	hookedModernFrames[frame] = true
	pipeModernContainer(frame)
end

local function forEachContainerFrame(callback)
	local visited = {}
	local function visit(frame)
		if frame and not visited[frame] then
			visited[frame] = true
			callback(frame)
		end
	end

	visit(_G.ContainerFrameCombinedBags)

	local frames = _G.ContainerFrameContainer and _G.ContainerFrameContainer.ContainerFrames
	if type(frames) == 'table' then
		for _, frame in ipairs(frames) do
			visit(frame)
		end
	end

	for i = 1, NUM_CONTAINER_FRAMES or 13 do
		visit(_G['ContainerFrame' .. i])
	end
end

local function hookModernContainerFrames()
	forEachContainerFrame(hookModernContainerFrame)
end

-- Baganator integration (runs under the normal 'bags' pipe)
local function getBaganatorItemRef(button, passedLinkOrID)
	if passedLinkOrID then
		return passedLinkOrID
	end

	local bgr = button and button.BGR
	if not bgr then
		return nil
	end

	if bgr.itemLink then
		return bgr.itemLink
	end
	if bgr.itemID then
		return bgr.itemID
	end

	local itemInfo = bgr.itemInfo
	if type(itemInfo) == "table" then
		if itemInfo.itemLink then
			return itemInfo.itemLink
		end
		if itemInfo.itemID then
			return itemInfo.itemID
		end
	end

	return nil
end

local function updateBaganatorButton(button, passedLinkOrID, force)
	if not _E or not button then
		return
	end

	button.oGlowClassicIsBaganator = true

	local itemRef = getBaganatorItemRef(button, passedLinkOrID)
	if not itemRef then
		button.oGlowClassicLastItemLink = nil
		oGlowClassic:CallFilters('bags', 'Border', button, false)
		return
	end

	if not force and button.oGlowClassicLastItemLink == itemRef then
		return
	end
	button.oGlowClassicLastItemLink = itemRef

	oGlowClassic:CallFilters('bags', 'Border', button, itemRef)
end

local function updateBaganatorButtonAfterDetails(button)
	updateBaganatorButton(button)
end

local function trackBaganatorButton(details, force)
	if not (details and details.regionType == "ItemButton" and details.region) then
		return
	end

	local button = details.region
	if not hookedBaganatorButtons[button] and hooksecurefunc and type(button.SetItemDetails) == 'function' then
		-- Classic buttons can set their quality before replacing BGR. By the
		-- end of SetItemDetails, BGR describes the new item or the empty slot.
		hooksecurefunc(button, 'SetItemDetails', updateBaganatorButtonAfterDetails)
		hookedBaganatorButtons[button] = true
	end
	updateBaganatorButton(button, nil, force)
end

local function scanExistingBaganatorButtons(force, visibleOnly)
	local skins = Baganator and Baganator.API and Baganator.API.Skins
	if not (_E and skins) then
		return false
	end

	if not baganatorSkinListenerRegistered and skins.RegisterListener then
		skins.RegisterListener(function(details)
			if _E then
				trackBaganatorButton(details)
			end
		end)
		baganatorSkinListenerRegistered = true
	end

	local frames = skins.GetAllFrames and skins.GetAllFrames()
	if type(frames) ~= "table" then
		return false
	end

	for i = 1, #frames do
		local details = frames[i]
		local button = details and details.region
		if not visibleOnly or (button and button.IsVisible and button:IsVisible()) then
			trackBaganatorButton(details, force)
		end
	end

	return true
end

local function clearBaganatorButton(button)
	if not button then
		return
	end

	button.oGlowClassicLastItemLink = nil
	oGlowClassic:CallFilters('bags', 'Border', button, false)
	button.oGlowClassicIsBaganator = nil
end

local function clearExistingBaganatorButtons()
	if not (Baganator and Baganator.API and Baganator.API.Skins and Baganator.API.Skins.GetAllFrames) then
		return
	end

	local frames = Baganator.API.Skins.GetAllFrames()
	if type(frames) ~= "table" then
		return
	end

	for i = 1, #frames do
		local details = frames[i]
		if details and details.regionType == "ItemButton" and details.region then
			clearBaganatorButton(details.region)
		end
	end
end

local function hookBaganatorIfAvailable()
	if baganatorHooked then
		return
	end

	if not (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("Baganator")) then
		return
	end

	if hooksecurefunc and type(SetItemButtonQuality) == 'function' then
		hooksecurefunc("SetItemButtonQuality", function(button, quality, itemLinkOrID)
			if _E and button and button.BGR ~= nil and not hookedBaganatorButtons[button] then
				updateBaganatorButton(button, itemLinkOrID)
			end
		end)
	end

	baganatorHooked = true

	if C_Timer and C_Timer.After then
		C_Timer.After(0, function()
			if not scanExistingBaganatorButtons(true) and Baganator and Baganator.API and Baganator.API.RequestItemButtonsRefresh then
				Baganator.API.RequestItemButtonsRefresh()
			end
			scanExistingBaganatorButtons(true)
		end)
		C_Timer.After(0.2, function() scanExistingBaganatorButtons(true) end)
		C_Timer.After(1, function() scanExistingBaganatorButtons(true) end)
	else
		scanExistingBaganatorButtons(true)
	end
end

local function hookBagOpenFunctions()
	if bagOpenHooks or not hooksecurefunc then
		return
	end

	local function onOpen()
		if not oGlowClassic:IsPipeEnabled('bags') then
			return
		end
		hookModernContainerFrames()
		hookBaganatorIfAvailable()
		if C_Timer and C_Timer.After then
			C_Timer.After(0, function()
				hookModernContainerFrames()
				scanExistingBaganatorButtons(true)
			end)
			C_Timer.After(0.2, function() scanExistingBaganatorButtons(true) end)
		else
			scanExistingBaganatorButtons(true)
		end
	end

	if type(ToggleBackpack) == "function" then
		hooksecurefunc("ToggleBackpack", onOpen)
	end
	if type(OpenAllBags) == "function" then
		hooksecurefunc("OpenAllBags", onOpen)
	end
	if type(ToggleAllBags) == "function" then
		hooksecurefunc("ToggleAllBags", onOpen)
	end
	if type(ToggleBag) == "function" then
		hooksecurefunc("ToggleBag", onOpen)
	end

	bagOpenHooks = true
end

local function refreshBlizzardBags(visibleOnly)
	forEachContainerFrame(function(frame)
		if visibleOnly and not frame:IsVisible() then
			return
		end
		if frame.EnumerateValidItems then
			pipeModernContainer(frame)
		elseif frame.size then
			pipe(frame)
		end
	end)
end

local function refreshAfterBagUpdate()
	if not _E then
		return
	end

	refreshBlizzardBags(true)
	-- Let Baganator finish moving and reusing its buttons before reading their item data.
	scanExistingBaganatorButtons(true, true)
end

local function BAG_UPDATE_DELAYED()
	if C_Timer and C_Timer.After then
		C_Timer.After(0, refreshAfterBagUpdate)
	else
		refreshAfterBagUpdate()
	end
end

local update = function(self)
	hookModernContainerFrames()
	refreshBlizzardBags()

	-- Option changes (colors/intensity/filter settings) should apply immediately to
	-- currently visible Baganator buttons, even when item links did not change.
	hookBaganatorIfAvailable()
	if not scanExistingBaganatorButtons(true) and Baganator and Baganator.API and Baganator.API.RequestItemButtonsRefresh then
		Baganator.API.RequestItemButtonsRefresh()
		if C_Timer and C_Timer.After then
			C_Timer.After(0, function() scanExistingBaganatorButtons(true) end)
		end
	end
end

local ADDON_LOADED = function(self, event, addon)
	hookModernContainerFrames()
	if addon == "Baganator" then
		hookBaganatorIfAvailable()
		if C_Timer and C_Timer.After then
			C_Timer.After(0, function() scanExistingBaganatorButtons(true) end)
			C_Timer.After(0.2, function() scanExistingBaganatorButtons(true) end)
		else
			scanExistingBaganatorButtons(true)
		end
	end
end

local enable = function(self)
	_E = true

	if(not legacyHooked and type(ContainerFrame_Update) == "function" and hooksecurefunc) then
		hooksecurefunc("ContainerFrame_Update", pipe)
		legacyHooked = true
	end
	hookModernContainerFrames()
	if not modernUpdateAllHooked and type(ContainerFrame_UpdateAll) == "function" and hooksecurefunc then
		hooksecurefunc('ContainerFrame_UpdateAll', hookModernContainerFrames)
		modernUpdateAllHooked = true
	end

	self:RegisterEvent('ADDON_LOADED', ADDON_LOADED)
	self:RegisterEvent('BAG_UPDATE_DELAYED', BAG_UPDATE_DELAYED)
	hookBagOpenFunctions()
	hookBaganatorIfAvailable()
	if baganatorHooked then
		scanExistingBaganatorButtons(true)
	end
end

local disable = function(self)
	_E = nil
	clearExistingBaganatorButtons()
	self:UnregisterEvent('ADDON_LOADED', ADDON_LOADED)
	self:UnregisterEvent('BAG_UPDATE_DELAYED', BAG_UPDATE_DELAYED)
end

oGlowClassic:RegisterPipe('bags', enable, disable, update, 'Bag containers', nil)
