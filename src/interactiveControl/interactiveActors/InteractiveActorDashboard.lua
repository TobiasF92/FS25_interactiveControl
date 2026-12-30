------------------------------------------------------------------------------------------------------------------------
-- InteractiveActorDashboard
------------------------------------------------------------------------------------------------------------------------
-- Purpose: Interactive actor class for dashboard functionality.
--
---@author John Deere 6930 @VertexDezign
------------------------------------------------------------------------------------------------------------------------

---@class InteractiveActorDashboard: InteractiveActor
InteractiveActorDashboard = {}

local interactiveActorDashboard_mt = Class(InteractiveActorDashboard, InteractiveActor)

-- Set input types to vehicle
InteractiveActorDashboard.INPUT_TYPES = { InteractiveController.INPUT_TYPES.VEHICLE }
-- DashboardValueType loads all matching entries below the controller key.
InteractiveActorDashboard.USE_ITERATION = false
local valueTypes = { "ic_state", "ic_stateValue", "ic_action" }

---Register DASHBOARD interactive actor
InteractiveActor.registerInteractiveActor("DASHBOARD", InteractiveActorDashboard)

---Register XMLPaths to XMLSchema
---@param schema XMLSchema Instance of XMLSchema to register path to
---@param basePath string Base path for path registrations
---@param controllerPath string Controller path for path registrations
function InteractiveActorDashboard.registerXMLPaths(schema, basePath, controllerPath)
    InteractiveActorDashboard:superClass().registerXMLPaths(schema, basePath, controllerPath)

    Dashboard.registerDashboardXMLPaths(schema, controllerPath, valueTypes)
    basePath = controllerPath .. ".dashboard(?)"
    schema:register(XMLValueType.TIME, basePath .. "#raiseTime", "(IC) Time to raise dashboard active", 1.0)
    schema:register(XMLValueType.TIME, basePath .. "#activeTime", "(IC) Time to hold dashboard active", 1.0)
    schema:register(XMLValueType.BOOL, basePath .. "#onICActivate", "(IC) Use dashboard on activate ic action", true)
    schema:register(XMLValueType.BOOL, basePath .. "#onICDeactivate", "(IC) Use dashboard on deactivate ic action", true)
end

---Creates new instance of InteractiveActorDashboard
---@param modName string mod name
---@param modDirectory string mod directory
---@param customMt? metatable custom metatable
---@return InteractiveActorDashboard
function InteractiveActorDashboard.new(modName, modDirectory, customMt)
    local self = InteractiveActorDashboard:superClass().new(modName, modDirectory, customMt or interactiveActorDashboard_mt)

    return self
end

---Loads InteractiveActorDashboard data from xmlFile, returns true if loading was successful, false otherwise
---@param xmlFile XMLFile Instance of XMLFile
---@param key string XML key to load from
---@param target any Target vehicle or placeable
---@param interactiveController InteractiveController Instance of InteractiveController
---@return boolean loaded True if loading succeeded, false otherwise
function InteractiveActorDashboard:loadFromXML(xmlFile, key, target, interactiveController)
    if not InteractiveActorDashboard:superClass().loadFromXML(self, xmlFile, key, target, interactiveController) then
        return false
    end

    if not target.isClient or not interactiveController:isEnabled() or not xmlFile:hasProperty(key .. ".dashboard") then
        return true
    end

    if target.registerDashboardValueType == nil then
        Logging.xmlWarning(xmlFile, "Vehicle does not support dashboards at '%s'", key)
        return false
    end

    self.controllerKey = key
    return true
end

---Register once per value type and controller before FS25 loads the vehicle dashboards.
function InteractiveActorDashboard:postLoad(savegame)
    if self.controllerKey == nil then
        return
    end

    local controller = self.interactiveController
    local used = {}
    self.xmlFile:iterate(self.controllerKey .. ".dashboard", function(_, key)
        local name = self.xmlFile:getValue(key .. "#valueType")
        if name == "ic_state" or name == "ic_stateValue" or name == "ic_action" then
            used[name] = true
        else
            Logging.xmlWarning(self.xmlFile, "Unknown IC dashboard valueType '%s' at '%s'", tostring(name), key)
        end
    end)

    for _, name in ipairs(valueTypes) do
        if used[name] then
            local valueType = DashboardValueType.new("interactiveControl" .. controller.index, name)
            valueType:setXMLKey(self.controllerKey)
            if name == "ic_state" then
                valueType:setValue(controller, InteractiveController.getStateBool)
            elseif name == "ic_stateValue" then
                valueType:setValue(controller, InteractiveController.getStateValue)
                valueType:setRange(0, 1)
            else
                valueType:setValue(self, InteractiveActorDashboard.getInteractiveControlDashboardValue)
                valueType:setRange(0, 1)
                valueType:setAdditionalFunctions(function(_, xmlFile, key, dashboard)
                    return self:interactiveControlDashboardAttributes(xmlFile, key, dashboard)
                end)
            end
            self.target:registerDashboardValueType(valueType)
        end
    end
end

function InteractiveActorDashboard:updateState(stateValue, forced, noEventSend)
    if self.controllerKey == nil then
        return
    end

    if self.actionDuration ~= nil and not forced and not self.interactiveController.readingInitialState then
        self.actionStartTime = g_currentMission.time
        self.target:setVehicleMaxUpdateTime(self.actionStartTime + self.actionDuration)
    end
    self.target:setDashboardsDirty()
end

function InteractiveActorDashboard:interactiveControlDashboardAttributes(xmlFile, key, dashboard)
    dashboard.raiseTime = math.max(0, xmlFile:getValue(key .. "#raiseTime") or 1000)
    dashboard.activeTime = math.max(0, xmlFile:getValue(key .. "#activeTime") or 1000)
    dashboard.onICActivate = xmlFile:getValue(key .. "#onICActivate", true)
    dashboard.onICDeactivate = xmlFile:getValue(key .. "#onICDeactivate", true)
    self.actionDuration = math.max(self.actionDuration or 0, 2 * dashboard.raiseTime + dashboard.activeTime)
    return true
end

---Animate a momentary control from its idle position and back.
function InteractiveActorDashboard:getInteractiveControlDashboardValue(dashboard)
    local idle = dashboard.idleValue or 0
    local state = self.interactiveController:getStateBool()
    if self.actionStartTime == nil or (state and not dashboard.onICActivate) or (not state and not dashboard.onICDeactivate) then
        return idle
    end

    local elapsed = g_currentMission.time - self.actionStartTime
    local rise = dashboard.raiseTime
    local endTime = 2 * rise + dashboard.activeTime
    if elapsed < 0 or elapsed >= endTime then
        return idle
    end

    local progress = 1
    if rise > 0 then
        progress = math.min(1, elapsed / rise, (endTime - elapsed) / rise)
    end

    local peak = 1
    if not state and idle > 0 then
        peak = 0
    end
    return idle + (peak - idle) * progress
end
