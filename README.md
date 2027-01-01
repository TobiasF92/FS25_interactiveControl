# Interactive Control

'Interactive Control' is a global script mod for Farming Simulator 25.
While this mod is active, you are able to use many other mods that support Interactive Control.
With IC you have the possibility to interactively control many parts of several (prepared) vehicles. to use many other mods that support Interactive Control. With IC you have the possibility to interactively control many parts of several (prepared) vehicles.


## Possibilities

'Interactive Control' provides different possibilities to interact with your vehicles. You can use click icons that appear when you turn on IC or when you are nearby. Another way for interactive handling is a key binding event. The controls are able to use as switch or to force a state.
All interactions are generally possible to use from the inside and the outside of a vehicle.

Using the controls you can steer different things:
* Play animations (e.g. to open/close windows, fold/unfold warning signs, ...)
* Call specific [functions](#FunctionOverview) (e.g. Start/Stop Motor, TurnOn/Off tool, Lift/Lower attacher joints, ...)
* ObjectChanges (to change translation/rotation/visibility/...)

## Thanks goes to:
***Wopster, JoPi, SirJoki80 & Flowsen (for the ui elements) and Face (for the initial idea)***

***& AgrarKadabra for many contributions!***

***VertexDezign & SchnibblModding for testing and providing demo mods!***


## Documentation

The documentation is not finished yet, but should be sufficient for experienced users.


### XML
```xml
<interactiveControl>
    <!-- Loading without configurations -->
    <interactiveControls>
        <!-- The outdoor trigger -->
        <outdoorTrigger ... />

        <!-- Add a new Interactive Control -->
        <interactiveControl ... />
    </interactiveControls>

    <interactiveControlConfigurations>
        <!-- If needed, you can define different configurations -->
        <interactiveControlConfiguration>
            <interactiveControls>
                <!-- The outdoor trigger is important, if you want to use IC from the outside of a vehicle, you can define a trigger node or load a shared trigger at the linkNode -->
                <outdoorTrigger node="node" linkNode="node" filename="SHARED_INTERACTIVE_TRIGGER" rotation="x y z" translation="x y z" width="5" height="3" length="8"/>

                <!-- Add a new Interactive Control -->
                <interactiveControl negText="$l10n_actionIC_deactivate" posText="$l10n_actionIC_activate" analog="false" analogSpeed="0.04" allowsSaving="true" enabled="true">
                    <!-- Add a clickPoint to toggle the event -->
                    <!-- Possible iconTypes: -->
                    <!-- CROSS, IGNITIONKEY, CRUISE_CONTROL, GPS, TURN_ON, ATTACHERJOINTS_LOWER, ATTACHERJOINTS_LIFT, ATTACHERJOINT, LIGHT_HIGH, LIGHT, TURNLIGHT_LEFT, TURNLIGHT_RIGHT, BEACON_LIGHT, ARROW -->
                    <!-- CONVERT INFO: forcedState is now forcedStateValue and type is float -->
                    <clickPoint alignToCamera="true" animMaxLimit="1" animMinLimit="0" animName="string" blinkSpeedScale="1" foldMaxLimit="1" foldMinLimit="0" forcedStateValue="float" direction="1" iconType="CROSS" invertX="false" invertZ="false" node="node" scaleOffset="float" size="0.04" type="UNKNOWN" linkNode="node" rotation="x y z" translation="x y z" showClickIcon="true"/>

                    <!-- Add a button to toggle the event -->
                    <!-- CONVERT INFO: forcedState is now forcedStateValue and type is float -->
                    <button animMaxLimit="1" animMinLimit="0" animName="string" foldMaxLimit="1" foldMinLimit="0" forcedStateValue="float" direction="1" input="string" range="5" refNode="node" type="UNKNOWN"/>

                    <!-- Animation to be played on IC event -->
                    <animation initTime="float" name="string" speedScale="float" />

                    <!-- Add a function to your control, don't forget to add the requirements! -->
                    <!-- CONVERT INFO: some names of the functions changed -->
                    <function name="string">
                        <!-- CONVERT INFO: index and indicies are no longer supported, use indices instead -->
                        <attacherJoint indices="1 2 .. n"/>
                    </function>

                    <!-- This control should not be functional all the time? Add a configuration restriction -->
                    <configurationsRestrictions>
                        <!-- CONVERT INFO: index and indicies are no longer supported, use indices instead -->
                        <restriction indices="1 2 .. n" name="string"/>
                    </configurationsRestrictions>

                    <!-- Add FS25 dashboards directly to this controller. ic_state is a boolean, ic_stateValue ranges from 0 to 1. -->
                    <dashboard displayType="EMITTER" node="indicator" valueType="ic_state" baseColor="WHITE" emitColor="GREEN" intensity="0.5"/>
                    <dashboard displayType="ROT" node="lever" valueType="ic_stateValue" minRot="0 0 0" maxRot="0 0 40"/>

                    <!-- ic_action pulses on activation and/or deactivation. Times are in seconds.
                         raiseTime applies to both travel directions. activeTime sets how long the peak is held. -->
                    <dashboard displayType="ANIMATION" animName="buttonPress" valueType="ic_action" raiseTime="0.1" activeTime="0.2" onICActivate="true" onICDeactivate="true"/>

                    <!-- CONVERT INFO: Replace dependingDashboards with dependingDashboard. Use activeWhenOn / activeWhenOff
                         instead of dashboardActive / dashboardInactive and valueWhenOn / valueWhenOff instead of dashboardValueActive / dashboardValueInactive. -->
                    <!-- Select one existing dashboard target per entry using node, numbers, animName or group.
                         A group selects every display in that group. Original vehicle activation conditions still apply.
                         Both active flags default to true. A false flag uses the display type's native inactive behavior.
                         Omit a value to keep the vehicle's reading. Overrides apply only to active displays (0 = false for booleans). -->
                    <dependingDashboard group="CAB_DISPLAY" activeWhenOff="false"/>
                    <dependingDashboard node="rpmNeedle" valueWhenOff="0"/>
                    <dependingDashboard numbers="numbersSpeed01" activeWhenOff="false"/>
                    <dependingDashboard animName="displayAnimation" valueWhenOn="1" valueWhenOff="0"/>

                    <!-- You can block unused moving parts here -->
                    <dependingMovingPart isInactive="true" node="node"/>

                    <!-- You can block unused moving tools here -->
                    <dependingMovingTool isInactive="true" node="node"/>

                    <!-- You can block depending interactive controls here by current value -->
                    <!-- CONVERT INFO: blocking now happens by use of minLimit and maxLimit of depending control-->
                    <dependingInteractiveControl index="int" minLimit="0.0" maxLimit="1.0"/>

                    <!-- When this control is switched on, close control 2 and wait for its animation to reach 0 -->
                    <dependingInteractiveControl index="2" setStateOn="1" setStateValue="0" waitForAnimation="windowAnimation"/>

                    <!-- Modify sound here, sounds are being modified by volume aswell as lowpassGain -->
                    <!-- The modifier only affects outdoor sounds. Indoor sounds are not modified -->
                    <!-- If you want to exlude a specific sound, use attribute 'excludeFromICSoundModifier'  -->
                    <!-- 'indoorFactor' is the sound percentage factor if control is active -->
                    <!-- 'delayedSoundAnimationTime' is the factor (0.0 - 1.0, not seconds) at which animation time the sound reaches the full outdoor sound level, default '0.5' -->
                    <!-- Use '1.0' to let the sound follow the animation over its whole duration, or a small value to switch as soon as it starts moving -->
                    <!-- 'name': name of the target animation or alternatively first animation -->
                    <soundModifier indoorFactor="float" delayedSoundAnimationTime="float" name="string"/>

                    <objectChange centerOfMassActive="x y z" centerOfMassInactive="x y z" compoundChildActive="boolean" compoundChildInactive="boolean" interpolation="false" interpolationTime="1" massActive="float" massInactive="float" node="node" parentNodeActive="node" parentNodeInactive="node" rigidBodyTypeActive="string" rigidBodyTypeInactive="string" rotationActive="x y z" rotationInactive="x y z" scaleActive="x y z" scaleInactive="x y z" shaderParameter="string" shaderParameterActive="x y z w" shaderParameterInactive="x y z w" sharedShaderParameter="false" translationActive="x y z" translationInactive="x y z" visibilityActive="boolean" visibilityInactive="boolean"/>
                </interactiveControl>
            </interactiveControls>

            <objectChange centerOfMassActive="x y z" centerOfMassInactive="x y z" compoundChildActive="boolean" compoundChildInactive="boolean" interpolation="false" interpolationTime="1" massActive="float" massInactive="float" node="node" parentNodeActive="node" parentNodeInactive="node" rigidBodyTypeActive="string" rigidBodyTypeInactive="string" rotationActive="x y z" rotationInactive="x y z" scaleActive="x y z" scaleInactive="x y z" shaderParameter="string" shaderParameterActive="x y z w" shaderParameterInactive="x y z w" sharedShaderParameter="false" translationActive="x y z" translationInactive="x y z" visibilityActive="boolean" visibilityInactive="boolean"/>
        </interactiveControlConfiguration>
    </interactiveControlConfigurations>

    <!-- If you want to use your own click icon, you easily can register it here -->
    <registers>
        <clickIcon blinkSpeed="float" filename="string" name="string" node="string"/>
    </registers>
</interactiveControl>
```
```xml
<animations>
    <animation>
        <!-- You can block any interactive control using an animation value -->
        <part interactiveControlIndex="integer" interactiveControlBlocked="boolean"/>
    </animation>
</animations>
```


### Sound modifier

The `<soundModifier>` of an interactive control simulates opening of a door or window: While the
animation of the door is playing, the volume and lowpassGain of the outdoor sounds are being modified
like they would in real life. If you close the door, the outdoor sounds become quieter and more muffled.
Similarly, when a door is opened, the outdoor sounds then become louder and clearer.

`indoorFactor` controls the loudness and clarity of the outdoor sounds, when the door is open.
'delayedSoundAnimationTime' is the factor (0.0 - 1.0, not seconds) at which animation time the sound reaches the full outdoor sound level.
Use '1.0' to let the sound follow the animation over its whole duration, or a small value to switch as soon as it starts moving.

The modifier only modifies outdoor sounds, like engine, exhaust, gearbox etc.
Indoor sounds (turn light, interior engine sound, wipers etc.) are not modified.

Besides the volume, the modifier interpolates the `lowpassGain` of an affected sample towards its own
authored `outdoor` value, so with a fully opened door the outdoor sounds sound like they would in the outdoor camera.

If a sample is classified as an outdoor sound but should not be modified, it can be excluded in the
vehicle's sound XML: Use the attribute `excludeFromICSoundModifier` (default `false`) to exclude a sample
from the modifier as a whole, for both the volume and the `lowpassGain` handling:

```xml
<motor template="engineLarge" file="sounds/engine.gls" excludeFromICSoundModifier="true">
    <volume indoor="0.8" outdoor="1.0"/>
</motor>
```

This excludes the sample from the modifier.

This works on any sound sample, not only on `<motor>`, and it can also be set on a shared
`<soundTemplate>` to opt out every sample that inherits from it.


### FunctionOverview:

| Function                                            | Description                                                         | Requirements             |
|-----------------------------------------------------|---------------------------------------------------------------------|--------------------------|
| `MOTOR_START_STOPP`                                 | Toggle vehicle motor start and stop                                 |                          |
| `LIGHTS_TOGGLE`                                     | Toggle lights on and off                                            |                          |
| `LIGHTS_WORKBACK_TOGGLE`                            | Toggle worklights back on and off                                   |                          |
| `LIGHTS_WORKFRONT_TOGGLE`                           | Toggle worklights front on and off                                  |                          |
| `LIGHTS_HIGHBEAM_TOGGLE`                            | Toggle highbeamlights on and off                                    |                          |
| `LIGHTS_TURNLIGHT_HAZARD_TOGGLE`                    | Toggle hazard lights on and off                                     |                          |
| `LIGHTS_TURNLIGHT_LEFT_TOGGLE`                      | Toggle turnlight left on and off                                    |                          |
| `LIGHTS_TURNLIGHT_RIGHT_TOGGLE`                     | Toggle turnlight right on and off                                   |                          |
| `LIGHTS_BEACON_TOGGLE`                              | Toggle beaconlight on and off                                       |                          |
| `LIGHTS_PIPE_TOGGLE`                                | Toggle pipelight on and off                                         |                          |
| `AUTOMATIC_STEERING_TOGGLE`                         | Toggle automatic steering on and off                                |                          |
| `AUTOMATIC_STEERING_LINES_TOGGLE`                   | Show/hide automatic steering lines                                  |                          |
| `CRUISE_CONTROL_TOGGLE`                             | Toggle cruise control on and off                                    |                          |
| `DRIVE_DIRECTION_TOGGLE`                            | Toggle vehicle drive direction                                      |                          |
| `COVER_TOGGLE`                                      | Toggle cover state                                                  |                          |
| `RADIO_TOGGLE`                                      | Toggle radio on/off                                                 |                          |
| `RADIO_CHANNEL_NEXT`                                | Next radio channel                                                  |                          |
| `RADIO_CHANNEL_PREVIOUS`                            | Previous radio channel                                              |                          |
| `RADIO_ITEM_NEXT`                                   | Next radio item                                                     |                          |
| `RADIO_ITEM_PREVIOUS`                               | Previous radio item                                                 |                          |
| `REVERSEDRIVING_TOGGLE`                             | Toggle vehicle reverse driving                                      |                          |
| `ATTACHERJOINTS_LIFT_LOWER`                         | Lift/lower first selected implement in indices                      | ".attacherJoint#indices" |
| `TURN_ON_OFF`                                       | Turn on/off vehicle                                                 |                          |
| `ATTACHERJOINTS_TURN_ON_OFF`                        | Turn on/off first selected implement in indices                     | ".attacherJoint#indices" |
| `FOLDING_TOGGLE`                                    | Fold/unfold vehicle                                                 |                          |
| `ATTACHERJOINTS_FOLDING_TOGGLE`                     | Fold/unfold first selected implement in indices                     | ".attacherJoint#indices" |
| `PIPE_FOLDING_TOGGLE`                               | Fold/unfold pipe                                                    |                          |
| `COMBINE_CHOPPER_TOGGLE`                            | Switch between straw swath (on) and chopping (off) on combines      |                          |
| `DISCHARGE_TOGGLE`                                  | Toggle discharging on vehicle                                       |                          |
| `ATTACHERJOINTS_DISCHARGE_TOGGLE`                   | Toggle discharging on selected attacherJoint if in 'indices'        | ".attacherJoint#indices" |
| `CRABSTEERING_TOGGLE`                               | Toggle crab steering mode to next mode                              |                          |
| `VARIABLE_WORK_WIDTH_LEFT_INCREASE`                 | Increase work width left                                            |                          |
| `VARIABLE_WORK_WIDTH_LEFT_DECREASE`                 | Decrease work width left                                            |                          |
| `ATTACHERJOINTS_VARIABLE_WORK_WIDTH_LEFT_INCREASE`  | Increase work width left on selected attacherJoint if in 'indices'  | ".attacherJoint#indices" |
| `ATTACHERJOINTS_VARIABLE_WORK_WIDTH_LEFT_DECREASE`  | Decrease work width left on selected attacherJoint if in 'indices'  | ".attacherJoint#indices" |
| `VARIABLE_WORK_WIDTH_RIGHT_INCREASE`                | Increase work width right                                           |                          |
| `VARIABLE_WORK_WIDTH_RIGHT_DECREASE`                | Decrease work width right                                           |                          |
| `ATTACHERJOINTS_VARIABLE_WORK_WIDTH_RIGHT_INCREASE` | Increase work width right on selected attacherJoint if in 'indices' | ".attacherJoint#indices" |
| `ATTACHERJOINTS_VARIABLE_WORK_WIDTH_RIGHT_DECREASE` | Decrease work width right on selected attacherJoint if in 'indices' | ".attacherJoint#indices" |
| `VARIABLE_WORK_WIDTH_TOGGLE`                        | Toggle work width                                                   |                          |
| `ATTACHERJOINTS_VARIABLE_WORK_WIDTH_TOGGLE`         | Toggle work width on selected attacherJoint if in 'indices'         | ".attacherJoint#indices" |
| `ATTACHERJOINTS_ATTACH_DETACH`                      | Attach or detach vehicle on attacherJoint if in 'indices'           | ".attacherJoint#indices" |
| `BALER_TOGGLE_SIZE`                                 | Toggle bale size                                                    |                          |
| `BALER_DROP_BALE`                                   | Drop bale from baler                                                |                          |
| `BALER_TOGGLE_AUTOMATIC_DROP`                       | Toggle automatic bale drop from baler                               |                          |
| `BALEWRAPPER_DROP_BALE`                             | Drop bale from bale wrapper                                         |                          |
| `BALEWRAPPER_TOGGLE_AUTOMATIC_DROP`                 | Toggle automatic bale drop from bale wrapper                        |                          |

#### External mods

| Function                         | Description                                                                                 |
|----------------------------------|---------------------------------------------------------------------------------------------|
| `VTP_TIRE_PRESSURE_TOGGLE_FRONT` | Switch the front axle between road and field mode.                                          |
| `VTP_TIRE_PRESSURE_TOGGLE_REAR`  | Switch the rear axle between road and field mode.                                           |
| `VTP_TIRE_PRESSURE_TOGGLE_ALL`   | Switch both axles together. If their modes differ, the first press puts both in field mode. |


## Copyright

Copyright (c) 2025, John Deere 6930. All rights reserved.
