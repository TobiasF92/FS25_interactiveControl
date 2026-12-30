------------------------------------------------------------------------------------------------------------------------
-- InteractiveActorDependingDashboard
------------------------------------------------------------------------------------------------------------------------
-- Purpose: Controls existing vehicle dashboards through an additional activation group.
--
---@author John Deere 6930 @VertexDezign
------------------------------------------------------------------------------------------------------------------------

---@class InteractiveActorDependingDashboard: InteractiveActor
---@field public dashboards table[] Dashboard entries bound to this actor
---@field public activationGroup { isActive: boolean } Additional activation condition for the selected dashboards
---@field public selector? "node"|"numbers"|"animName"|"group" XML attribute used to select dashboards
---@field public identifier? number|string Resolved node ID, animation name or group name
---@field public activeWhenOn? boolean Allow activation while the controller is on
---@field public activeWhenOff? boolean Allow activation while the controller is off
---@field public valueWhenOn? number Display override while the controller is on
---@field public valueWhenOff? number Display override while the controller is off
---@field public displayValue? number Current override, or nil to use the vehicle's value
InteractiveActorDependingDashboard = {}

local interactiveActorDependingDashboard_mt = Class(InteractiveActorDependingDashboard, InteractiveActor)

-- Set input types to vehicle
InteractiveActorDependingDashboard.INPUT_TYPES = { InteractiveController.INPUT_TYPES.VEHICLE }
InteractiveActorDependingDashboard.KEY_NAME = "dependingDashboard"

---Register DEPENDING_DASHBOARD interactive actor
InteractiveActor.registerInteractiveActor("DEPENDING_DASHBOARD", InteractiveActorDependingDashboard)

---Register dashboard selectors and state overrides in the XML schema
---@param schema XMLSchema Schema to register the paths with
---@param basePath string XML path of the dependingDashboard entry
---@param controllerPath string XML path of the owning interactive controller
function InteractiveActorDependingDashboard.registerXMLPaths(schema, basePath, controllerPath)
    InteractiveActorDependingDashboard:superClass().registerXMLPaths(schema, basePath, controllerPath)

    schema:register(XMLValueType.NODE_INDEX, basePath .. "#node", "Dashboard node")
    schema:register(XMLValueType.NODE_INDEX, basePath .. "#numbers", "Dashboard numbers node")
    schema:register(XMLValueType.STRING, basePath .. "#animName", "Dashboard animation name")
    schema:register(XMLValueType.STRING, basePath .. "#group", "Dashboard group name")
    schema:register(XMLValueType.BOOL, basePath .. "#activeWhenOn", "Allow dashboard while the control is on", true)
    schema:register(XMLValueType.BOOL, basePath .. "#activeWhenOff", "Allow dashboard while the control is off", true)
    schema:register(XMLValueType.FLOAT, basePath .. "#valueWhenOn", "Display value while the control is on")
    schema:register(XMLValueType.FLOAT, basePath .. "#valueWhenOff", "Display value while the control is off")
end

---Creates a new instance of InteractiveActorDependingDashboard
---@param modName string Mod name
---@param modDirectory string Mod directory
---@param customMt? metatable Custom metatable
---@return InteractiveActorDependingDashboard
function InteractiveActorDependingDashboard.new(modName, modDirectory, customMt)
    local self = InteractiveActorDependingDashboard:superClass().new(modName, modDirectory, customMt or interactiveActorDependingDashboard_mt)
    self.dashboards = {}
    self.activationGroup = { isActive = true }
    return self
end

---Loads one dashboard selector and its overrides on clients with an enabled controller
---@param xmlFile XMLFile Vehicle XML file
---@param key string XML key of the dependingDashboard entry
---@param target Vehicle Target vehicle
---@param interactiveController InteractiveController Controller that supplies the dashboard state
---@return boolean loaded False if the dashboard configuration is invalid
function InteractiveActorDependingDashboard:loadFromXML(xmlFile, key, target, interactiveController)
    if not InteractiveActorDependingDashboard:superClass().loadFromXML(self, xmlFile, key, target, interactiveController) then
        return false
    end

    if not target.isClient or not interactiveController:isEnabled() then
        return true
    end

    for _, selector in ipairs({ "node", "numbers", "animName", "group" }) do
        if xmlFile:hasProperty(key .. "#" .. selector) then
            if self.selector ~= nil then
                Logging.xmlWarning(xmlFile, "Specify only one dashboard selector in '%s'", key)
                return false
            end
            self.selector = selector
        end
    end

    if self.selector == "node" or self.selector == "numbers" then
        self.identifier = xmlFile:getValue(key .. "#" .. self.selector, nil, target.components, target.i3dMappings)
    elseif self.selector ~= nil then
        self.identifier = xmlFile:getValue(key .. "#" .. self.selector)
    end

    if self.identifier == nil or self.identifier == "" or target.updateDashboards == nil then
        Logging.xmlWarning(xmlFile, "Missing or invalid dashboard target in '%s'", key)
        return false
    end

    self.activeWhenOn = xmlFile:getValue(key .. "#activeWhenOn", true)
    self.activeWhenOff = xmlFile:getValue(key .. "#activeWhenOff", true)
    self.valueWhenOn = xmlFile:getValue(key .. "#valueWhenOn")
    self.valueWhenOff = xmlFile:getValue(key .. "#valueWhenOff")
    return true
end

---Registers the actor before FS25 loads vehicle dashboards and external compounds
---@param savegame? table Savegame data
function InteractiveActorDependingDashboard:postLoad(savegame)
    if self.identifier == nil then
        return
    end

    self:updateState()
    local spec = self.target.spec_interactiveControl
    if self.selector == "group" then
        spec.dashboardGroupActors = spec.dashboardGroupActors or {}

        local groups = spec.dashboardGroupActors
        groups[self.identifier] = groups[self.identifier] or {}

        table.insert(groups[self.identifier], self)

        -- Group activation is handled by getIsDashboardGroupActive. Only value overrides need individual bindings.
        if self.valueWhenOn == nil and self.valueWhenOff == nil then
            return
        end
    end

    spec.dashboardActors = spec.dashboardActors or {}
    table.insert(spec.dashboardActors, self)
end

---Checks whether a loaded dashboard matches the configured selector
---@param dashboard table Loaded dashboard entry
---@param xmlFile XMLFile Vehicle or dashboard compound XML file
---@param key string XML key of the dashboard entry
---@param components table Components used to resolve node indices
---@param i3dMappings? table Named I3D node mappings
---@return boolean matches True if the actor controls this dashboard
function InteractiveActorDependingDashboard:matchesDashboard(dashboard, xmlFile, key, components, i3dMappings)
    if self.selector == "group" then
        for _, group in ipairs(dashboard.groups) do
            if group.name == self.identifier then
                return true
            end
        end
        return false
    end

    if self.selector == "animName" then
        return dashboard.animName == self.identifier or xmlFile:getString(key .. "#animName") == self.identifier
    end

    if dashboard[self.selector] == self.identifier then
        return true
    end

    -- Some display types store a renderer instead of the original node.
    local path = key .. "#" .. self.selector
    return xmlFile:hasProperty(path) and xmlFile:getValue(path, nil, components, i3dMappings) == self.identifier
end

---Binds a matching dashboard and preserves its original state function for rendering
---@param dashboard table Loaded dashboard entry
function InteractiveActorDependingDashboard:bindDashboard(dashboard)
    table.insert(self.dashboards, dashboard)
    if self.selector ~= "group" then
        table.insert(dashboard.groups, self.activationGroup)
    end

    if self.valueWhenOn ~= nil or self.valueWhenOff ~= nil then
        ---Applies the override only when the vehicle's activation conditions are met
        ---@param vehicle Vehicle Target vehicle
        ---@param superFunc function Previous dashboard state function
        ---@param entry table Dashboard entry being updated
        ---@param value any Original display value
        ---@param minValue? number Lower display limit
        ---@param maxValue? number Upper display limit
        ---@param isActive boolean Current dashboard activation state
        local function setDashboardState(vehicle, superFunc, entry, value, minValue, maxValue, isActive)
            if isActive and self.displayValue ~= nil then
                if type(value) == "boolean" then
                    value = self.displayValue ~= 0
                elseif type(value) == "number" then
                    value = self.displayValue
                end
            end
            return superFunc(vehicle, entry, value, minValue, maxValue, isActive)
        end

        dashboard.stateFunc = Utils.overwrittenFunction(dashboard.stateFunc, setDashboardState)
    end
end

---Reads the controller state and refreshes the affected group or individual dashboards
function InteractiveActorDependingDashboard:updateState()
    if self.identifier == nil then
        return
    end

    if self.interactiveController:getStateBool() then
        self.activationGroup.isActive = self.activeWhenOn
        self.displayValue = self.valueWhenOn
    else
        self.activationGroup.isActive = self.activeWhenOff
        self.displayValue = self.valueWhenOff
    end

    if self.selector == "group" then
        self.target:setDashboardsDirty()
    end

    if #self.dashboards > 0 then
        self.target:updateDashboards(self.dashboards, 0, true)
    end
end
