import Vedder.vesc.vescinterface 1.0;import "qrc:/mobile";import QtQuick 2.7
import QtQuick.Controls 2.2
import QtQuick.Layouts 1.3
import Qt.labs.settings 1.0
import Vedder.vesc.vescinterface 1.0
import Vedder.vesc.commands 1.0
import Vedder.vesc.configparams 1.0

Item {
    id: root
    anchors.fill: parent
    property string brandTitle: "FALL'N // APPLE"

    Settings {
        id: appStorage
        property int activeRiderSlot: 0
        property string r1Name: ""; property bool r1Configured: false; property int r1ThemeIndex: 0
        property int r1SpeedLearn: 8; property int r1SpeedStreet: 14; property int r1SpeedRace: 22
        property real r1AmpsLearn: 8.5; property real r1AmpsStreet: 11.0; property real r1AmpsRace: 14.0
        property real r1RampLearn: 0.7; property real r1RampStreet: 0.45; property real r1RampRace: 0.3
        property int r1DeadbandPct: 10; property int r1CurvePct: 35
        property real r1RewardMeters: 0.0; property int r1BadgesMask: 0
        property string r1Prize0: "Choose a Movie"; property string r1Prize1: "Pick a Lollie"
        property string r1Prize2: "Ice Cream Trip"; property string r1Prize3: "Stay Up 30m Late"; property string r1Prize4: "New Bike Sticker Pack"

        property string r2Name: ""; property bool r2Configured: false; property int r2ThemeIndex: 2
        property int r2SpeedLearn: 8; property int r2SpeedStreet: 14; property int r2SpeedRace: 22
        property real r2AmpsLearn: 8.5; property real r2AmpsStreet: 11.0; property real r2AmpsRace: 14.0
        property real r2RampLearn: 0.7; property real r2RampStreet: 0.45; property real r2RampRace: 0.3
        property int r2DeadbandPct: 10; property int r2CurvePct: 35
        property real r2RewardMeters: 0.0; property int r2BadgesMask: 0
        property string r2Prize0: "Choose a Movie"; property string r2Prize1: "Pick a Lollie"
        property string r2Prize2: "Ice Cream Trip"; property string r2Prize3: "Stay Up 30m Late"; property string r2Prize4: "New Bike Sticker Pack"

        property string savedPin: ""; property bool pinConfigured: false; property bool limpHomeEnabled: true
        property real homeLat: -38.1050; property real homeLon: 145.2830; property int mapZoom: 18
        property int geofenceRadiusM: 50; property bool geofenceLockEnabled: false
        property bool btDisconnectLockEnabled: true; property bool sessionTimerLockEnabled: false; property int sessionLimitMinutes: 15

        property real totalOdoKm: 0.0; property real lastVescTachoKm: 0.0
        property real lifetimeRideHours: 0.0; property real lifetimeOnHours: 0.0
        property real peakFetTempC: 0.0; property real peakMotorTempC: 0.0
        property real peakMotorAmps: 0.0; property real peakBattAmps: 0.0
        property real minPackVolts: 99.9; property string faultHistoryLog: ""

        property real maintTiresLastKm: 0.0; property real maintBrakesLastKm: 0.0
        property real maintChainLastKm: 0.0; property real maintBoltsLastKm: 0.0; property real maintPlugLastKm: 0.0
    }

    property bool isR2: appStorage.activeRiderSlot === 1
    property string activeRiderName: isR2 ? appStorage.r2Name : appStorage.r1Name
    property int activeThemeIndex: isR2 ? appStorage.r2ThemeIndex : appStorage.r1ThemeIndex
    property real activeRewardMeters: isR2 ? appStorage.r2RewardMeters : appStorage.r1RewardMeters
    property int activeBadgesMask: isR2 ? appStorage.r2BadgesMask : appStorage.r1BadgesMask

    property var themeNames: ["NEON PINK", "ELECTRIC PURPLE", "CYAN PULSE", "RACING GREEN"]
    property var themePrimary:   ["#FF4DB8", "#C084FC", "#2CE6FF", "#00E676"]
    property var themeSecondary: ["#FF9CE3", "#E9D5FF", "#A6FF00", "#B9F6CA"]
    property var themeBattMid:   ["#FF85C0", "#D8B4FE", "#38BDF8", "#84CC16"]
    property color accentColor: themePrimary[activeThemeIndex]
    property color secondaryColor: themeSecondary[activeThemeIndex]
    property color battMidColor: themeBattMid[activeThemeIndex]

    property Commands mCommands: VescIf.commands()
    property ConfigParams mMcConf: VescIf.mcConfig()
    property ConfigParams mAppConf: VescIf.appConfig()

    property int activeTab: 0
    property real speedKmh: 0.0; property real maxSpeedKmh: 0.0; property real avgSpeedKmh: 0.0
    property real tripKm: 0.0; property real odoKm: appStorage.totalOdoKm
    property real dutyPct: 0.0; property real battVolts: 25.2; property int battPct: 80
    property int rideSeconds: 0; property real speedSum: 0.0; property int speedSamples: 0
    property bool limpHomeActive: false

    property real riderLat: appStorage.homeLat; property real riderLon: appStorage.homeLon
    property bool hasLiveGps: false; property var gpsSourceObj: null
    property real homeDistanceM: 0.0; property real radarAngleRad: 0.0
    property bool wasBtConnected: false; property string safetyAlertText: ""
    property int headerTapCount: 0

    property var badgeTargetsM: [10, 50, 100, 500, 1000]
    property var badgeLabels: ["10m", "50m", "100m", "500m", "1km"]
    property string newlyUnlockedTitle: ""; property string newlyUnlockedDist: ""

    property var modeNames: ["STOP", "LEARN", "STREET", "RACE"]
    property var modeShort: ["LOCK (N)", "KID (L)", "MID (M)", "PRO (H)"]
    property var modeSpeeds: [0, 8, 14, 22]
    property var modeAmps: [0.0, 8.5, 11.0, 14.0]
    property var modeRamps: [0.8, 0.7, 0.45, 0.3]

    property int currentMode: 0; property int pendingMode: 1; property int pinAction: 0
    property string enteredPin: ""; property string firstPinEntry: ""
    property int setupStep: 0; property bool pinError: false; property bool isScanning: false
    property int lastLoggedFaultCode: 0

    property int settingsTab: 1; property int editSpeed: 8; property real editAmps: 8.5
    property real editRamp: 0.7; property int editDeadband: 10; property int editCurve: 35
    property string editRiderName: ""
    property string editPrize0: ""; property string editPrize1: ""; property string editPrize2: ""; property string editPrize3: ""; property string editPrize4: ""

    Component.onCompleted: { initOptionalGps(); reloadActiveRiderModes(); runStartupWizard() }

    function reloadActiveRiderModes() {
        var r2 = appStorage.activeRiderSlot === 1
        modeSpeeds = [0, r2 ? appStorage.r2SpeedLearn : appStorage.r1SpeedLearn, r2 ? appStorage.r2SpeedStreet : appStorage.r1SpeedStreet, r2 ? appStorage.r2SpeedRace : appStorage.r1SpeedRace]
        modeAmps = [0.0, r2 ? appStorage.r2AmpsLearn : appStorage.r1AmpsLearn, r2 ? appStorage.r2AmpsStreet : appStorage.r1AmpsStreet, r2 ? appStorage.r2AmpsRace : appStorage.r1AmpsRace]
        modeRamps = [0.8, r2 ? appStorage.r2RampLearn : appStorage.r1RampLearn, r2 ? appStorage.r2RampStreet : appStorage.r1RampStreet, r2 ? appStorage.r2RampRace : appStorage.r1RampRace]
        leftArcCanvas.requestPaint(); rightArcCanvas.requestPaint()
    }

    function getPrizeTitle(idx) {
        var r2 = appStorage.activeRiderSlot === 1
        if (idx === 0) return r2 ? appStorage.r2Prize0 : appStorage.r1Prize0
        if (idx === 1) return r2 ? appStorage.r2Prize1 : appStorage.r1Prize1
        if (idx === 2) return r2 ? appStorage.r2Prize2 : appStorage.r1Prize2
        if (idx === 3) return r2 ? appStorage.r2Prize3 : appStorage.r1Prize3
        return r2 ? appStorage.r2Prize4 : appStorage.r1Prize4
    }

    function initOptionalGps() {
        try {
            var qmlStr = 'import QtQuick 2.7; import QtPositioning 5.2; PositionSource { active: true; updateInterval: 1000 }'
            var src = Qt.createQmlObject(qmlStr, root, "optionalGps")
            if (src) {
                gpsSourceObj = src
                src.positionChanged.connect(function() {
                    if (src.position && src.position.coordinate && src.position.coordinate.isValid) {
                        riderLat = src.position.coordinate.latitude; riderLon = src.position.coordinate.longitude
                        if (!hasLiveGps) { hasLiveGps = true; appStorage.homeLat = riderLat; appStorage.homeLon = riderLon }
                        homeDistanceM = calcHaversineMeters(appStorage.homeLat, appStorage.homeLon, riderLat, riderLon)
                        if (activeTab === 1) satOverlayCanvas.requestPaint()
                    }
                })
            }
        } catch (e) { hasLiveGps = false }
    }

    function lonToTileX(lon, zoom) { return Math.floor((lon + 180.0) / 360.0 * Math.pow(2, zoom)) }
    function latToTileY(lat, zoom) { var r = lat * Math.PI / 180.0; return Math.floor((1.0 - Math.log(Math.tan(r) + 1.0 / Math.cos(r)) / Math.PI) / 2.0 * Math.pow(2, zoom)) }
    function lonToTileFracX(lon, zoom) { var f = (lon + 180.0) / 360.0 * Math.pow(2, zoom); return f - Math.floor(f) }
    function latToTileFracY(lat, zoom) { var r = lat * Math.PI / 180.0; var f = (1.0 - Math.log(Math.tan(r) + 1.0 / Math.cos(r)) / Math.PI) / 2.0 * Math.pow(2, zoom); return f - Math.floor(f) }
    function metersPerPixel(lat, zoom) { return 156543.03392 * Math.cos(lat * Math.PI / 180.0) / Math.pow(2, zoom) }
    function calcHaversineMeters(lat1, lon1, lat2, lon2) {
        var R = 6371000.0; var dLat = (lat2 - lat1) * Math.PI / 180.0; var dLon = (lon2 - lon1) * Math.PI / 180.0
        var a = Math.sin(dLat/2)*Math.sin(dLat/2) + Math.cos(lat1*Math.PI/180.0)*Math.cos(lat2*Math.PI/180.0)*Math.sin(dLon/2)*Math.sin(dLon/2)
        return R * 2.0 * Math.atan2(Math.sqrt(a), Math.sqrt(1.0 - a))
    }

    function runStartupWizard() {
        if (!appStorage.r1Configured || appStorage.r1Name.trim().length === 0) { riderNameInput.text = appStorage.r1Name; childSetupPopup.open() }
        else if (!appStorage.pinConfigured || appStorage.savedPin.length !== 4) { startCreatePin() }
    }
    function startCreatePin() { setupStep = 0; enteredPin = ""; firstPinEntry = ""; pinError = false; createPinPopup.open() }
    function isBadgeUnlocked(idx) { return (activeBadgesMask & (1 << idx)) !== 0 }
    function hasAnyBadgeUnlocked() { return activeBadgesMask > 0 }

    function checkRewardMilestones() {
        for (var i = 0; i < badgeTargetsM.length; i++) {
            if (!isBadgeUnlocked(i) && activeRewardMeters >= badgeTargetsM[i]) {
                if (isR2) appStorage.r2BadgesMask = appStorage.r2BadgesMask | (1 << i)
                else appStorage.r1BadgesMask = appStorage.r1BadgesMask | (1 << i)
                newlyUnlockedTitle = getPrizeTitle(i); newlyUnlockedDist = badgeLabels[i]; rewardPopup.open(); break
            }
        }
    }

    function executeEmergencyStop(reason) {
        if (VescIf.isPortConnected()) { mCommands.setCurrent(0.0); mCommands.setDutyCycle(0.0) }
        applyMode(0); safetyAlertText = reason
    }

    function decodeFaultName(code) {
        var f = ["NONE","OVER_VOLTAGE","UNDER_VOLTAGE","DRV_FAULT","ABS_OVER_CURRENT","OVER_TEMP_FET","OVER_TEMP_MOTOR","GATE_DRV_OV","GATE_DRV_UV","MCU_UV","WATCHDOG","ENCODER_SPI","SINCOS_MIN","SINCOS_MAX","FLASH_CORRUPT","OFFSET_1","OFFSET_2","OFFSET_3","UNBALANCED"]
        return (code >= 0 && code < f.length) ? f[code] : "FAULT_" + code
    }

    Timer { id: headerTapResetTimer; interval: 2200; repeat: false; onTriggered: headerTapCount = 0 }

    Timer {
        interval: 150; running: true; repeat: true
        onTriggered: {
            if (VescIf.isPortConnected()) { isScanning = false; wasBtConnected = true; mCommands.getValues() }
            else { if (wasBtConnected && appStorage.btDisconnectLockEnabled) executeEmergencyStop("AUTO-LOCK: BLUETOOTH DISCONNECTED"); wasBtConnected = false }
        }
    }

    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            if (VescIf.isPortConnected()) appStorage.lifetimeOnHours += (1.0 / 3600.0)
            if (speedKmh > 0.5) {
                rideSeconds += 1
                var deltaKm = speedKmh / 3600.0; var deltaM = deltaKm * 1000.0
                tripKm += deltaKm; odoKm += deltaKm; appStorage.totalOdoKm = odoKm
                appStorage.lifetimeRideHours += (1.0 / 3600.0)
                if (isR2) appStorage.r2RewardMeters += deltaM; else appStorage.r1RewardMeters += deltaM
                checkRewardMilestones()
                speedSum += speedKmh; speedSamples += 1; avgSpeedKmh = speedSum / speedSamples
                if (!hasLiveGps) { homeDistanceM += deltaM; radarAngleRad = (radarAngleRad + 0.14) % (Math.PI * 2) }
                if (activeTab === 1) satOverlayCanvas.requestPaint()
                if (appStorage.geofenceLockEnabled && homeDistanceM > appStorage.geofenceRadiusM) executeEmergencyStop("AUTO-LOCK: GEOFENCE LIMIT (" + appStorage.geofenceRadiusM + "m)")
                if (appStorage.sessionTimerLockEnabled && rideSeconds >= (appStorage.sessionLimitMinutes * 60)) executeEmergencyStop("AUTO-LOCK: SESSION TIMER (" + appStorage.sessionLimitMinutes + "m)")
            }
        }
    }

    Connections {
        target: mCommands
        function onValuesReceived(values, mask) {
            var wheelRpm = values.rpm / 10.0
            speedKmh = Math.abs((wheelRpm * 0.9959 * 60.0) / 1000.0)
            if (speedKmh > maxSpeedKmh) maxSpeedKmh = speedKmh
            dutyPct = values.duty_now * 100.0; battVolts = values.v_in
            battPct = Math.max(0, Math.min(100, Math.round(((battVolts - 22.0) / (29.4 - 22.0)) * 100)))

            var vescTachoKm = (Math.abs(values.tachometer_abs) / 60.0) * 0.9959 / 1000.0
            if (vescTachoKm > appStorage.lastVescTachoKm) {
                var offlineDelta = vescTachoKm - appStorage.lastVescTachoKm
                if (offlineDelta > 0.02 && speedKmh < 0.5) { odoKm += offlineDelta; appStorage.totalOdoKm = odoKm }
            }
            appStorage.lastVescTachoKm = vescTachoKm

            if (values.temp_mos > appStorage.peakFetTempC) appStorage.peakFetTempC = values.temp_mos
            if (values.temp_motor > appStorage.peakMotorTempC) appStorage.peakMotorTempC = values.temp_motor
            if (Math.abs(values.current_motor) > appStorage.peakMotorAmps) appStorage.peakMotorAmps = Math.abs(values.current_motor)
            if (Math.abs(values.current_in) > appStorage.peakBattAmps) appStorage.peakBattAmps = Math.abs(values.current_in)
            if (battVolts > 10.0 && battVolts < appStorage.minPackVolts) appStorage.minPackVolts = battVolts

            if (values.fault_code !== 0 && values.fault_code !== lastLoggedFaultCode) {
                lastLoggedFaultCode = values.fault_code
                appStorage.faultHistoryLog = "[" + odoKm.toFixed(1) + "km | " + appStorage.lifetimeRideHours.toFixed(1) + "h] " + decodeFaultName(values.fault_code) + "\n" + appStorage.faultHistoryLog
            } else if (values.fault_code === 0) { lastLoggedFaultCode = 0 }

            if (appStorage.limpHomeEnabled && battPct <= 20 && currentMode > 1 && !limpHomeActive) {
                limpHomeActive = true; applyMode(currentMode); safetyAlertText = "LIMP HOME ACTIVE (<=20% BATT): MAX 6 KM/H"
            } else if ((!appStorage.limpHomeEnabled || battPct > 23) && limpHomeActive) {
                limpHomeActive = false; if (currentMode !== 0) { applyMode(currentMode); safetyAlertText = "" }
            }
            if (activeTab === 0) { leftArcCanvas.requestPaint(); rightArcCanvas.requestPaint() }
        }
    }

    function connectToBike() { if (!VescIf.isPortConnected()) { isScanning = true; VescIf.autoconnect() } }
    function requestModeSwitch(modeIndex) {
        if (modeIndex === 0) applyMode(0)
        else if (modeIndex !== currentMode) { pinAction = 0; pendingMode = modeIndex; enteredPin = ""; pinError = false; pinPopup.open() }
    }
    function requestProfileSettings() { pinAction = 1; enteredPin = ""; pinError = false; pinPopup.open() }

    function loadSettingsTab(tabIdx) {
        settingsTab = tabIdx; editSpeed = modeSpeeds[tabIdx]; editAmps = modeAmps[tabIdx]; editRamp = modeRamps[tabIdx]
        editDeadband = isR2 ? appStorage.r2DeadbandPct : appStorage.r1DeadbandPct
        editCurve = isR2 ? appStorage.r2CurvePct : appStorage.r1CurvePct
        editRiderName = activeRiderName
        editPrize0 = getPrizeTitle(0); editPrize1 = getPrizeTitle(1); editPrize2 = getPrizeTitle(2); editPrize3 = getPrizeTitle(3); editPrize4 = getPrizeTitle(4)
    }

    function applyMode(modeIndex) {
        currentMode = modeIndex; maxSpeedKmh = 0.0
        if (modeIndex !== 0 && !limpHomeActive) safetyAlertText = ""
        var tSpeed = modeSpeeds[modeIndex]; var tAmps = modeAmps[modeIndex]
        if (limpHomeActive && modeIndex > 0) { tSpeed = Math.min(tSpeed, 6); tAmps = Math.min(tAmps, 6.0) }
        var dutyLimit = modeIndex === 0 ? 0.0 : Math.min(0.95, Math.max(0.10, tSpeed / 27.0))
        var dbVal = (isR2 ? appStorage.r2DeadbandPct : appStorage.r1DeadbandPct) / 100.0
        var cvVal = ((isR2 ? appStorage.r2CurvePct : appStorage.r1CurvePct) / 100.0) * 5.0

        mMcConf.updateParamDouble("l_max_duty", dutyLimit)
        mMcConf.updateParamDouble("l_current_max", modeIndex === 0 ? 0.0 : tAmps)
        mMcConf.updateParamDouble("l_min_erpm", 0.0)
        mCommands.setMcconf(false)

        mAppConf.updateParamDouble("app_adc_conf.hyst", dbVal)
        mAppConf.updateParamDouble("app_adc_conf.thrott_exp", cvVal)
        mAppConf.updateParamDouble("app_adc_conf.ramp_time_pos", modeRamps[modeIndex])
        mCommands.setAppConf()
    }

    function formatTime(sec) {
        var h = Math.floor(sec / 3600); var m = Math.floor((sec % 3600) / 60); var s = sec % 60
        return (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s
    }

    Rectangle {
        anchors.fill: parent; color: "#000000"
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 12; spacing: 8

            // TOP BAR
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 34; color: "transparent"
                RowLayout {
                    anchors.fill: parent; spacing: 6
                    Text {
                        text: brandTitle; color: "#FFFFFF"; font.pixelSize: 15; font.bold: true
                        MouseArea { anchors.fill: parent; onClicked: { headerTapCount += 1; headerTapResetTimer.restart(); if (headerTapCount >= 5) { headerTapCount = 0; techLogPopup.open() } } }
                    }
                    Rectangle {
                        Layout.preferredHeight: 24; Layout.preferredWidth: riderPillRow.implicitWidth + 14; radius: 12
                        color: "#141822"; border.color: accentColor; border.width: 1
                        RowLayout {
                            id: riderPillRow; anchors.centerIn: parent; spacing: 4
                            Text { visible: hasAnyBadgeUnlocked(); text: "★"; color: "#FACC15"; font.pixelSize: 11; font.bold: true }
                            Text { text: (activeRiderName.length > 0 ? activeRiderName.toUpperCase() : "RIDER " + (appStorage.activeRiderSlot + 1)) + " ⇄"; color: "#FFFFFF"; font.pixelSize: 9; font.bold: true }
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if (appStorage.activeRiderSlot === 0 && !appStorage.r2Configured) { appStorage.activeRiderSlot = 1; riderNameInput.text = appStorage.r2Name; childSetupPopup.open() }
                                else { appStorage.activeRiderSlot = appStorage.activeRiderSlot === 0 ? 1 : 0; reloadActiveRiderModes(); if (currentMode !== 0) applyMode(currentMode) }
                            }
                        }
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        visible: !VescIf.isPortConnected(); Layout.preferredHeight: 24; Layout.preferredWidth: 82
                        text: isScanning ? "LINKING..." : "CONNECT BT"; onClicked: connectToBike()
                        background: Rectangle { radius: 6; color: "#2A0E12"; border.color: "#EF4444"; border.width: 1.5 }
                        contentItem: Text { text: parent.text; color: "#FCA5A5"; font.pixelSize: 9; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    }
                    Rectangle {
                        visible: VescIf.isPortConnected(); Layout.preferredHeight: 24; Layout.preferredWidth: 68; radius: 6; color: "#0B2615"; border.color: "#22C55E"; border.width: 1
                        Text { anchors.centerIn: parent; text: "BT LINKED"; color: "#4ADE80"; font.pixelSize: 9; font.bold: true }
                    }
                    Text { text: battVolts.toFixed(1) + "V"; color: "#E5E7EB"; font.pixelSize: 12; font.bold: true }
                }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#1F242D" }
            }

            // ALERT BANNER
            Rectangle {
                visible: safetyAlertText.length > 0; Layout.fillWidth: true; Layout.preferredHeight: 26; radius: 6
                color: currentMode === 0 ? "#2A0E12" : "#2D1E07"; border.color: currentMode === 0 ? "#EF4444" : "#F59E0B"; border.width: 1
                Text { anchors.centerIn: parent; text: safetyAlertText; color: currentMode === 0 ? "#FCA5A5" : "#FCD34D"; font.pixelSize: 10; font.bold: true }
            }

            // TAB 0: RIDE
            ColumnLayout {
                visible: activeTab === 0; Layout.fillWidth: true; Layout.fillHeight: true; spacing: 8
                Item {
                    Layout.fillWidth: true; Layout.preferredHeight: 196
                    Canvas {
                        id: leftArcCanvas; anchors.fill: parent
                        onPaint: {
                            var ctx = getContext("2d"); ctx.reset(); var cx = width/2; var cy = height/2; var r = 90
                            ctx.beginPath(); ctx.arc(cx, cy, r, Math.PI*0.72, Math.PI*1.28, false); ctx.lineWidth = 8; ctx.lineCap = "round"; ctx.strokeStyle = "#161922"; ctx.stroke()
                            var g = ctx.createLinearGradient(cx-r, cy+r*0.75, cx-r*0.65, cy-r*0.75); g.addColorStop(0.0, "#EF4444"); g.addColorStop(0.48, battMidColor); g.addColorStop(1.0, "#22C55E")
                            var endA = Math.PI*1.28 - (Math.PI*0.56*(1.0 - battPct/100.0))
                            ctx.beginPath(); ctx.arc(cx, cy, r, Math.PI*0.72, endA, false); ctx.lineWidth = 8; ctx.lineCap = "round"; ctx.strokeStyle = g; ctx.stroke()
                        }
                    }
                    Canvas {
                        id: rightArcCanvas; anchors.fill: parent
                        onPaint: {
                            var ctx = getContext("2d"); ctx.reset(); var cx = width/2; var cy = height/2; var r = 90
                            ctx.beginPath(); ctx.arc(cx, cy, r, -Math.PI*0.28, Math.PI*0.28, false); ctx.lineWidth = 8; ctx.lineCap = "round"; ctx.strokeStyle = "#161922"; ctx.stroke()
                            var dg = ctx.createLinearGradient(cx+r*0.65, cy+r*0.75, cx+r, cy-r*0.75); dg.addColorStop(0.0, accentColor); dg.addColorStop(1.0, secondaryColor)
                            var sA = Math.PI*0.28 - (Math.PI*0.56*Math.min(1.0, Math.abs(dutyPct)/100.0))
                            ctx.beginPath(); ctx.arc(cx, cy, r, sA, Math.PI*0.28, false); ctx.lineWidth = 8; ctx.lineCap = "round"; ctx.strokeStyle = dutyPct >= 0 ? dg : "#22C55E"; ctx.stroke()
                        }
                    }
                    Text { text: battPct + "%"; color: battPct > 55 ? "#4ADE80" : (battPct > 25 ? battMidColor : "#F87171"); font.pixelSize: 12; font.bold: true; anchors.left: parent.left; anchors.top: parent.top; anchors.topMargin: 6 }
                    Text { text: "CHG"; color: "#EF4444"; font.pixelSize: 10; font.bold: true; anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.bottomMargin: 4 }
                    Text { text: "100%"; color: "#6B7280"; font.pixelSize: 11; font.bold: true; anchors.right: parent.right; anchors.top: parent.top; anchors.topMargin: 6 }
                    Text { text: "POWER"; color: accentColor; font.pixelSize: 10; font.bold: true; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.bottomMargin: 4 }

                    Rectangle {
                        width: 154; height: 154; radius: 77; anchors.centerIn: parent; color: "#090B10"; border.color: currentMode === 0 ? "#EF4444" : accentColor; border.width: 3.5
                        ColumnLayout {
                            anchors.centerIn: parent; spacing: 1
                            RowLayout {
                                Layout.alignment: Qt.AlignHCenter; spacing: 4
                                Repeater { model: modeNames; Text { text: modelData; color: currentMode === index ? (index === 0 ? "#EF4444" : accentColor) : "#4B5563"; font.pixelSize: 8; font.bold: true; MouseArea { anchors.fill: parent; anchors.margins: -3; onClicked: requestModeSwitch(index) } } }
                            }
                            Text { text: (speedKmh < 10 ? "0" : "") + Math.round(speedKmh); color: "#FFFFFF"; font.pixelSize: 46; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                            Text { text: "KM/H"; color: "#9CA3AF"; font.pixelSize: 11; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                            Text { text: "ODO " + odoKm.toFixed(1) + " km"; color: "#6B7280"; font.pixelSize: 10; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                        }
                    }
                }

                // ACCIDENT-PROOF SLIDE-TO-KILL EMERGENCY STOP BAR (SLIDE ACROSS OR DOUBLE-TAP THUMB)
                Rectangle {
                    id: estopTrack; Layout.fillWidth: true; Layout.preferredHeight: 40; radius: 10
                    color: currentMode === 0 ? "#180A0C" : "#2A080C"; border.color: currentMode === 0 ? "#4B1D24" : "#EF4444"; border.width: 1.5; clip: true
                    Rectangle { height: parent.height; width: estopThumb.x + estopThumb.width/2; radius: 10; color: "#991B1B"; opacity: 0.65 }
                    Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: 16; text: currentMode === 0 ? "BIKE LOCKED IN STOP (PIN TO UNLOCK)" : "SLIDE FOR EMERGENCY STOP  >>>"; color: currentMode === 0 ? "#9CA3AF" : "#FCA5A5"; font.pixelSize: 11; font.bold: true }
                    Rectangle {
                        id: estopThumb; width: 48; height: 32; radius: 8; y: 4; x: 4
                        color: currentMode === 0 ? "#374151" : "#EF4444"; border.color: "#FFFFFF"; border.width: currentMode === 0 ? 0 : 1
                        Text { anchors.centerIn: parent; text: "STOP"; color: "#FFFFFF"; font.pixelSize: 10; font.bold: true }
                        MouseArea {
                            anchors.fill: parent; enabled: currentMode !== 0
                            drag.target: estopThumb; drag.axis: Drag.XAxis; drag.minimumX: 4; drag.maximumX: estopTrack.width - estopThumb.width - 4
                            onPositionChanged: { if (estopThumb.x >= estopTrack.width - estopThumb.width - 14) { estopThumb.x = 4; executeEmergencyStop("EMERGENCY STOP ACTIVATED!") } }
                            onReleased: { if (estopThumb.x < estopTrack.width - estopThumb.width - 14) estopThumb.x = 4 }
                            onDoubleClicked: { estopThumb.x = 4; executeEmergencyStop("EMERGENCY STOP ACTIVATED!") }
                        }
                    }
                }

                // 2x2 TELEMETRY CARDS
                GridLayout {
                    Layout.fillWidth: true; columns: 2; rowSpacing: 6; columnSpacing: 6
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 50; radius: 9; color: "#111318"; border.color: "#222630"; border.width: 1
                        ColumnLayout { anchors.fill: parent; anchors.margins: 8; spacing: 1; Text { text: "MAX SPEED"; color: "#6B7280"; font.pixelSize: 9; font.bold: true } Text { text: maxSpeedKmh.toFixed(1) + " km/h"; color: "#FFFFFF"; font.pixelSize: 15; font.bold: true; Layout.alignment: Qt.AlignRight } } }
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 50; radius: 9; color: "#111318"; border.color: "#222630"; border.width: 1
                        ColumnLayout { anchors.fill: parent; anchors.margins: 8; spacing: 1; Text { text: "AVG SPEED"; color: "#6B7280"; font.pixelSize: 9; font.bold: true } Text { text: avgSpeedKmh.toFixed(1) + " km/h"; color: "#FFFFFF"; font.pixelSize: 15; font.bold: true; Layout.alignment: Qt.AlignRight } } }
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 50; radius: 9; color: "#111318"; border.color: "#222630"; border.width: 1
                        ColumnLayout { anchors.fill: parent; anchors.margins: 8; spacing: 1; Text { text: "TRIP (TAP RESET)"; color: "#6B7280"; font.pixelSize: 9; font.bold: true } Text { text: tripKm.toFixed(2) + " km"; color: "#FFFFFF"; font.pixelSize: 15; font.bold: true; Layout.alignment: Qt.AlignRight } }
                        MouseArea { anchors.fill: parent; onClicked: { tripKm = 0.0; maxSpeedKmh = 0.0; avgSpeedKmh = 0.0; speedSum = 0.0; speedSamples = 0; rideSeconds = 0 } } }
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 50; radius: 9; color: "#111318"; border.color: "#222630"; border.width: 1
                        ColumnLayout { anchors.fill: parent; anchors.margins: 8; spacing: 1; Text { text: "RIDING TIME"; color: "#6B7280"; font.pixelSize: 9; font.bold: true } Text { text: formatTime(rideSeconds); color: "#FFFFFF"; font.pixelSize: 15; font.bold: true; Layout.alignment: Qt.AlignRight } } }
                }

                // MODE BAR
                RowLayout {
                    Layout.fillWidth: true; spacing: 6
                    Repeater {
                        model: 4
                        Button {
                            Layout.fillWidth: true; Layout.preferredHeight: 42; onClicked: requestModeSwitch(index)
                            background: Rectangle { radius: 8; color: currentMode === index ? "#171B24" : "#0D0F14"; border.color: currentMode === index ? "#374151" : "#1C2029"; border.width: 1
                                Rectangle { visible: currentMode === index; width: parent.width - 14; height: 3; radius: 1.5; color: index === 0 ? "#EF4444" : accentColor; anchors.top: parent.top; anchors.topMargin: 3; anchors.horizontalCenter: parent.horizontalCenter } }
                            contentItem: ColumnLayout { spacing: 1
                                Text { text: modeShort[index]; color: currentMode === index ? "#FFFFFF" : "#9CA3AF"; font.pixelSize: 10; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                                Text { text: modeSpeeds[index] + " km/h"; color: currentMode === index ? (index === 0 ? "#F87171" : accentColor) : "#6B7280"; font.pixelSize: 9; font.bold: currentMode === index; Layout.alignment: Qt.AlignHCenter } }
                        }
                    }
                }

                Button {
                    Layout.fillWidth: true; Layout.preferredHeight: 34; text: "PARENTAL SETTINGS  (PIN)"; onClicked: requestProfileSettings()
                    background: Rectangle { radius: 8; color: "#0D0F14"; border.color: "#222630"; border.width: 1 }
                    contentItem: Text { text: parent.text; color: "#9CA3AF"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }
                Item { Layout.fillHeight: true }
            }

            // TAB 1: SATELLITE MINI-MAP & AUTO-LOCKS
            ColumnLayout {
                visible: activeTab === 1; Layout.fillWidth: true; Layout.fillHeight: true; spacing: 8
                Rectangle {
                    id: satMapCard; Layout.fillWidth: true; Layout.preferredHeight: 185; radius: 12; color: "#090B10"
                    border.color: homeDistanceM > appStorage.geofenceRadiusM ? "#EF4444" : accentColor; border.width: 1.5; clip: true
                    property int centerTileX: lonToTileX(appStorage.homeLon, appStorage.mapZoom)
                    property int centerTileY: latToTileY(appStorage.homeLat, appStorage.mapZoom)
                    property real offsetPxX: (0.5 - lonToTileFracX(appStorage.homeLon, appStorage.mapZoom)) * 256
                    property real offsetPxY: (0.5 - latToTileFracY(appStorage.homeLat, appStorage.mapZoom)) * 256

                    Item {
                        width: 768; height: 768; x: (satMapCard.width/2) - 384 + satMapCard.offsetPxX; y: (satMapCard.height/2) - 384 + satMapCard.offsetPxY
                        Repeater { model: 9; Image { property int dx: (index % 3) - 1; property int dy: Math.floor(index / 3) - 1; x: (dx+1)*256; y: (dy+1)*256; width: 256; height: 256; asynchronous: true; cache: true
                            source: "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/" + appStorage.mapZoom + "/" + (satMapCard.centerTileY + dy) + "/" + (satMapCard.centerTileX + dx) } }
                    }
                    Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.22 }
                    Canvas {
                        id: satOverlayCanvas; anchors.fill: parent
                        onPaint: {
                            var ctx = getContext("2d"); ctx.reset(); var cx = width/2; var cy = height/2
                            var mpp = metersPerPixel(appStorage.homeLat, appStorage.mapZoom)
                            var fencePx = Math.max(18, Math.min(Math.min(cx, cy) - 10, appStorage.geofenceRadiusM / mpp))
                            var isOut = homeDistanceM > appStorage.geofenceRadiusM
                            ctx.beginPath(); ctx.arc(cx, cy, fencePx, 0, Math.PI*2); ctx.fillStyle = isOut ? "rgba(239,68,68,0.16)" : "rgba(44,230,255,0.10)"; ctx.fill()
                            ctx.strokeStyle = isOut ? "#EF4444" : accentColor; ctx.lineWidth = 2; ctx.stroke()
                            ctx.beginPath(); ctx.arc(cx, cy, 4.5, 0, Math.PI*2); ctx.fillStyle = "#22C55E"; ctx.fill(); ctx.strokeStyle = "#000000"; ctx.lineWidth = 1.5; ctx.stroke()
                            var rx = cx; var ry = cy
                            if (hasLiveGps) { rx = cx + ((riderLon - appStorage.homeLon)*111320.0*Math.cos(appStorage.homeLat*Math.PI/180.0))/mpp; ry = cy - ((riderLat - appStorage.homeLat)*111320.0)/mpp }
                            else { var dp = homeDistanceM/mpp; rx = cx + Math.cos(radarAngleRad)*dp; ry = cy + Math.sin(radarAngleRad)*dp }
                            rx = Math.max(10, Math.min(width - 10, rx)); ry = Math.max(10, Math.min(height - 10, ry))
                            ctx.beginPath(); ctx.moveTo(cx, cy); ctx.lineTo(rx, ry); ctx.strokeStyle = isOut ? "#EF4444" : "#FFFFFF"; ctx.lineWidth = 1.5; ctx.stroke()
                            ctx.beginPath(); ctx.arc(rx, ry, 6.5, 0, Math.PI*2); ctx.fillStyle = isOut ? "#EF4444" : accentColor; ctx.fill(); ctx.strokeStyle = "#FFFFFF"; ctx.lineWidth = 2; ctx.stroke()
                        }
                    }
                    Rectangle { anchors.top: parent.top; anchors.left: parent.left; anchors.margins: 8; width: gpsT.implicitWidth + 12; height: 20; radius: 6; color: "#CC090B10"; border.color: hasLiveGps ? "#22C55E" : "#374151"; border.width: 1
                        Text { id: gpsT; anchors.centerIn: parent; text: hasLiveGps ? "SAT GPS LIVE" : "SAT VIEW (WHEEL DIST)"; color: hasLiveGps ? "#4ADE80" : "#E5E7EB"; font.pixelSize: 9; font.bold: true } }
                    Rectangle { anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 8; width: dstT.implicitWidth + 12; height: 20; radius: 6; color: "#CC090B10"; border.color: homeDistanceM > appStorage.geofenceRadiusM ? "#EF4444" : accentColor; border.width: 1
                        Text { id: dstT; anchors.centerIn: parent; text: Math.round(homeDistanceM) + "m / " + appStorage.geofenceRadiusM + "m"; color: homeDistanceM > appStorage.geofenceRadiusM ? "#FCA5A5" : "#FFFFFF"; font.pixelSize: 10; font.bold: true } }
                    RowLayout {
                        anchors.bottom: parent.bottom; anchors.right: parent.right; anchors.margins: 8; spacing: 4
                        Button { Layout.preferredWidth: 28; Layout.preferredHeight: 26; text: "-"; onClicked: { appStorage.mapZoom = Math.max(15, appStorage.mapZoom - 1); satOverlayCanvas.requestPaint() } background: Rectangle { radius: 6; color: "#DD0D0F14"; border.color: "#374151"; border.width: 1 } contentItem: Text { text: "-"; color: "#FFFFFF"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                        Button { Layout.preferredWidth: 28; Layout.preferredHeight: 26; text: "+"; onClicked: { appStorage.mapZoom = Math.min(19, appStorage.mapZoom + 1); satOverlayCanvas.requestPaint() } background: Rectangle { radius: 6; color: "#DD0D0F14"; border.color: "#374151"; border.width: 1 } contentItem: Text { text: "+"; color: "#FFFFFF"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                    }
                }
                RowLayout {
                    Layout.fillWidth: true; spacing: 6
                    Button { Layout.fillWidth: true; Layout.preferredHeight: 36; text: "SET HOME CENTER"; onClicked: { if (hasLiveGps) { appStorage.homeLat = riderLat; appStorage.homeLon = riderLon } homeDistanceM = 0.0; radarAngleRad = 0.0; satOverlayCanvas.requestPaint() }
                        background: Rectangle { radius: 8; color: "#111318"; border.color: accentColor; border.width: 1 } contentItem: Text { text: parent.text; color: "#FFFFFF"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                    Button { Layout.preferredWidth: 52; Layout.preferredHeight: 36; text: "-10m"; onClicked: { appStorage.geofenceRadiusM = Math.max(10, appStorage.geofenceRadiusM - 10); satOverlayCanvas.requestPaint() } background: Rectangle { radius: 8; color: "#111318"; border.color: "#222630"; border.width: 1 } contentItem: Text { text: "-10m"; color: "#FFFFFF"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                    Button { Layout.preferredWidth: 52; Layout.preferredHeight: 36; text: "+10m"; onClicked: { appStorage.geofenceRadiusM = Math.min(1000, appStorage.geofenceRadiusM + 10); satOverlayCanvas.requestPaint() } background: Rectangle { radius: 8; color: "#111318"; border.color: "#222630"; border.width: 1 } contentItem: Text { text: "+10m"; color: "#FFFFFF"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                }
                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 42; radius: 9; color: "#111318"; border.color: appStorage.geofenceLockEnabled ? accentColor : "#222630"; border.width: 1
                    RowLayout { anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; Text { text: "Geofence Out-of-Bounds Lock (" + appStorage.geofenceRadiusM + "m)"; color: "#FFFFFF"; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true } Switch { checked: appStorage.geofenceLockEnabled; onToggled: appStorage.geofenceLockEnabled = checked } } }
                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 42; radius: 9; color: "#111318"; border.color: appStorage.btDisconnectLockEnabled ? accentColor : "#222630"; border.width: 1
                    RowLayout { anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; Text { text: "Bluetooth Range Disconnect Lock"; color: "#FFFFFF"; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true } Switch { checked: appStorage.btDisconnectLockEnabled; onToggled: appStorage.btDisconnectLockEnabled = checked } } }
                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 46; radius: 9; color: "#111318"; border.color: appStorage.sessionTimerLockEnabled ? accentColor : "#222630"; border.width: 1
                    RowLayout { anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 6
                        Text { text: "Session Timer (" + appStorage.sessionLimitMinutes + "m)"; color: "#FFFFFF"; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true }
                        Button { Layout.preferredWidth: 28; Layout.preferredHeight: 28; text: "-"; onClicked: appStorage.sessionLimitMinutes = Math.max(5, appStorage.sessionLimitMinutes - 5); background: Rectangle { radius: 6; color: "#1A1E29" } contentItem: Text { text: "-"; color: "#FFFFFF"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                        Button { Layout.preferredWidth: 28; Layout.preferredHeight: 28; text: "+"; onClicked: appStorage.sessionLimitMinutes = Math.min(120, appStorage.sessionLimitMinutes + 5); background: Rectangle { radius: 6; color: "#1A1E29" } contentItem: Text { text: "+"; color: "#FFFFFF"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                        Switch { checked: appStorage.sessionTimerLockEnabled; onToggled: appStorage.sessionTimerLockEnabled = checked } } }
                Item { Layout.fillHeight: true }
            }

            // TAB 2: REWARDS
            ColumnLayout {
                visible: activeTab === 2; Layout.fillWidth: true; Layout.fillHeight: true; spacing: 8
                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 88; radius: 12; color: "#111318"; border.color: accentColor; border.width: 1.5
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 10; spacing: 5
                        RowLayout { Layout.fillWidth: true; Text { text: (activeRiderName.length > 0 ? activeRiderName.toUpperCase() + "'S " : "") + "REWARDS"; color: "#FFFFFF"; font.pixelSize: 12; font.bold: true; Layout.fillWidth: true } Text { text: Math.floor(activeRewardMeters) + " m TOTAL"; color: accentColor; font.pixelSize: 12; font.bold: true } }
                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 10; radius: 5; color: "#1B202C"; Rectangle { width: parent.width * Math.min(1.0, activeRewardMeters / 1000.0); height: parent.height; radius: 5; color: accentColor } }
                        RowLayout { Layout.fillWidth: true; Text { text: activeRewardMeters >= 1000 ? "ALL REWARDS EARNED!" : "Ride further to unlock parent rewards!"; color: "#9CA3AF"; font.pixelSize: 10; Layout.fillWidth: true }
                            Text { text: "EDIT PRIZES ⚙"; color: accentColor; font.pixelSize: 10; font.bold: true; MouseArea { anchors.fill: parent; onClicked: requestProfileSettings() } } }
                    }
                }
                Repeater {
                    model: 5
                    Rectangle {
                        property bool unlocked: isBadgeUnlocked(index); Layout.fillWidth: true; Layout.preferredHeight: 48; radius: 10
                        color: unlocked ? "#141A24" : "#0D0F14"; border.color: unlocked ? accentColor : "#1F242D"; border.width: unlocked ? 1.5 : 1
                        RowLayout {
                            anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10
                            Rectangle { width: 30; height: 30; radius: 15; color: unlocked ? accentColor : "#1A1E29"; Text { anchors.centerIn: parent; text: unlocked ? "★" : "🔒"; color: unlocked ? "#000000" : "#6B7280"; font.pixelSize: 13; font.bold: true } }
                            ColumnLayout { Layout.fillWidth: true; spacing: 1; Text { text: getPrizeTitle(index); color: unlocked ? "#FFFFFF" : "#9CA3AF"; font.pixelSize: 12; font.bold: true; elide: Text.ElideRight; Layout.fillWidth: true } Text { text: "Goal: " + badgeLabels[index] + " ridden"; color: unlocked ? secondaryColor : "#4B5563"; font.pixelSize: 10 } }
                            Text { text: unlocked ? "EARNED!" : Math.min(100, Math.round((activeRewardMeters / badgeTargetsM[index]) * 100)) + "%"; color: unlocked ? "#4ADE80" : "#6B7280"; font.pixelSize: 10; font.bold: true }
                        }
                    }
                }
                Item { Layout.fillHeight: true }
            }

            // TAB 3: MAINTENANCE CHECKLIST
            ColumnLayout {
                visible: activeTab === 3; Layout.fillWidth: true; Layout.fillHeight: true; spacing: 8
                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 54; radius: 10; color: "#111318"; border.color: accentColor; border.width: 1
                    RowLayout { anchors.fill: parent; anchors.margins: 12; ColumnLayout { Layout.fillWidth: true; spacing: 2; Text { text: "BIKE MAINTENANCE CHECKLIST"; color: "#FFFFFF"; font.pixelSize: 12; font.bold: true } Text { text: "Tap CHECKED after inspecting each item"; color: "#9CA3AF"; font.pixelSize: 10 } } Text { text: "ODO: " + odoKm.toFixed(1) + " km"; color: accentColor; font.pixelSize: 11; font.bold: true } }
                }
                Repeater {
                    model: [
                        { title: "Tire Pressure & Tread", intervalKm: 15.0, lastKm: appStorage.maintTiresLastKm, slot: 0 },
                        { title: "Brake Pads & Lever Tension", intervalKm: 20.0, lastKm: appStorage.maintBrakesLastKm, slot: 1 },
                        { title: "Chain / Belt Tension & Lube", intervalKm: 25.0, lastKm: appStorage.maintChainLastKm, slot: 2 },
                        { title: "Axle Nuts, Bars & Stem Bolts", intervalKm: 30.0, lastKm: appStorage.maintBoltsLastKm, slot: 3 },
                        { title: "Throttle Return & Battery Plug", intervalKm: 10.0, lastKm: appStorage.maintPlugLastKm, slot: 4 }
                    ]
                    Rectangle {
                        property real kmSince: Math.max(0.0, odoKm - modelData.lastKm); property bool isDue: kmSince >= modelData.intervalKm
                        Layout.fillWidth: true; Layout.preferredHeight: 52; radius: 10; color: "#111318"; border.color: isDue ? "#EF4444" : "#222630"; border.width: 1
                        RowLayout {
                            anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 10; spacing: 8
                            ColumnLayout { Layout.fillWidth: true; spacing: 2; Text { text: modelData.title; color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                                Text { text: isDue ? "DUE NOW (" + kmSince.toFixed(1) + " / " + modelData.intervalKm.toFixed(0) + " km)" : "OK (" + kmSince.toFixed(1) + " / " + modelData.intervalKm.toFixed(0) + " km)"; color: isDue ? "#FCA5A5" : "#4ADE80"; font.pixelSize: 10; font.bold: isDue } }
                            Button {
                                Layout.preferredWidth: 74; Layout.preferredHeight: 30; text: "CHECKED"
                                onClicked: { if (modelData.slot === 0) appStorage.maintTiresLastKm = odoKm; else if (modelData.slot === 1) appStorage.maintBrakesLastKm = odoKm; else if (modelData.slot === 2) appStorage.maintChainLastKm = odoKm; else if (modelData.slot === 3) appStorage.maintBoltsLastKm = odoKm; else if (modelData.slot === 4) appStorage.maintPlugLastKm = odoKm }
                                background: Rectangle { radius: 7; color: isDue ? "#166534" : "#1A1E29"; border.color: isDue ? "#22C55E" : "#374151"; border.width: 1 }
                                contentItem: Text { text: parent.text; color: "#FFFFFF"; font.pixelSize: 9; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                            }
                        }
                    }
                }
                Item { Layout.fillHeight: true }
            }

            // BOTTOM NAV BAR
            RowLayout {
                Layout.fillWidth: true; spacing: 5
                Repeater {
                    model: ["RIDE", "MAP / GEO", "REWARDS", "MAINT"]
                    Button {
                        Layout.fillWidth: true; Layout.preferredHeight: 36; text: modelData
                        onClicked: { activeTab = index; if (index === 0) { leftArcCanvas.requestPaint(); rightArcCanvas.requestPaint() } else if (index === 1) satOverlayCanvas.requestPaint() }
                        background: Rectangle { radius: 8; color: activeTab === index ? "#171B24" : "#0A0C10"; border.color: activeTab === index ? accentColor : "#1F242D"; border.width: activeTab === index ? 1.5 : 1 }
                        contentItem: Text { text: parent.text; color: activeTab === index ? "#FFFFFF" : "#6B7280"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    }
                }
            }
        }

        // POPUP 1: RIDER NAME SETUP
        Popup {
            id: childSetupPopup; anchors.centerIn: parent; width: 290; height: 245; modal: true; focus: true; closePolicy: Popup.NoAutoClose
            background: Rectangle { color: "#0D0F14"; radius: 14; border.color: "#2D3340"; border.width: 1.5 }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 16; spacing: 12
                Text { text: brandTitle + " — RIDER " + (appStorage.activeRiderSlot + 1); color: accentColor; font.pixelSize: 11; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                Text { text: "ENTER RIDER'S NAME"; color: "#FFFFFF"; font.pixelSize: 16; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                TextField { id: riderNameInput; Layout.fillWidth: true; Layout.preferredHeight: 42; placeholderText: "e.g. Lottie, Mia, Leo..."; color: "#FFFFFF"; font.pixelSize: 14; font.bold: true; horizontalAlignment: Text.AlignHCenter
                    background: Rectangle { radius: 8; color: "#141822"; border.color: accentColor; border.width: 1.5 } }
                Button { Layout.fillWidth: true; Layout.preferredHeight: 42; text: "SAVE & PICK THEME"
                    onClicked: { var t = riderNameInput.text.trim(); if (t.length > 0) { if (appStorage.activeRiderSlot === 1) { appStorage.r2Name = t; appStorage.r2Configured = true } else { appStorage.r1Name = t; appStorage.r1Configured = true } childSetupPopup.close(); themePopup.open() } }
                    background: Rectangle { radius: 10; color: "#166534"; border.color: "#22C55E"; border.width: 1 }
                    contentItem: Text { text: parent.text; color: "#FFFFFF"; font.pixelSize: 13; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
            }
        }

        // POPUP 2: THEME CHOOSER
        Popup {
            id: themePopup; anchors.centerIn: parent; width: 290; height: 350; modal: true; focus: true; closePolicy: Popup.NoAutoClose
            background: Rectangle { color: "#0D0F14"; radius: 14; border.color: "#2D3340"; border.width: 1.5 }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 16; spacing: 10
                Text { text: "SELECT RIDER THEME"; color: "#FFFFFF"; font.pixelSize: 16; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                Text { text: "Choose accent palette on pure black"; color: "#6B7280"; font.pixelSize: 11; Layout.alignment: Qt.AlignHCenter }
                Repeater {
                    model: 4
                    Button { Layout.fillWidth: true; Layout.preferredHeight: 46
                        onClicked: { if (appStorage.activeRiderSlot === 1) appStorage.r2ThemeIndex = index; else appStorage.r1ThemeIndex = index; reloadActiveRiderModes(); satOverlayCanvas.requestPaint(); themePopup.close(); runStartupWizard() }
                        background: Rectangle { radius: 10; color: "#14171F"; border.color: themePrimary[index]; border.width: 1.5 }
                        contentItem: RowLayout { anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; Rectangle { width: 14; height: 14; radius: 7; color: themePrimary[index] } Text { text: themeNames[index]; color: "#FFFFFF"; font.pixelSize: 12; font.bold: true; Layout.fillWidth: true } } }
                }
            }
        }

        // POPUP 3: CREATE PIN
        Popup {
            id: createPinPopup; anchors.centerIn: parent; width: 280; height: 350; modal: true; focus: true; closePolicy: Popup.NoAutoClose
            background: Rectangle { color: "#0D0F14"; radius: 14; border.color: "#2D3340"; border.width: 1.5 }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 14; spacing: 10
                Text { text: setupStep === 0 ? "CREATE 4-DIGIT PARENT PIN" : "CONFIRM YOUR NEW PIN"; color: "#FFFFFF"; font.pixelSize: 14; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                Text { text: pinError ? "PINS DID NOT MATCH - RETRY" : "*".repeat(enteredPin.length) + "-".repeat(4 - enteredPin.length); color: pinError ? "#EF4444" : accentColor; font.pixelSize: 20; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                GridLayout {
                    Layout.fillWidth: true; columns: 3; rowSpacing: 6; columnSpacing: 6
                    Repeater {
                        model: ["1","2","3","4","5","6","7","8","9","CLR","0","NEXT"]
                        Button { Layout.fillWidth: true; Layout.preferredHeight: 42; text: modelData
                            onClicked: {
                                if (modelData === "CLR") { enteredPin = ""; pinError = false }
                                else if (modelData === "NEXT") { if (enteredPin.length === 4) { if (setupStep === 0) { firstPinEntry = enteredPin; enteredPin = ""; setupStep = 1; pinError = false } else { if (enteredPin === firstPinEntry) { appStorage.savedPin = enteredPin; appStorage.pinConfigured = true; createPinPopup.close() } else { pinError = true; setupStep = 0; enteredPin = ""; firstPinEntry = "" } } } }
                                else if (enteredPin.length < 4) { pinError = false; enteredPin += modelData }
                            }
                            background: Rectangle { radius: 8; color: modelData === "NEXT" ? "#166534" : "#171B24" }
                            contentItem: Text { text: parent.text; color: "#FFFFFF"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                    }
                }
            }
        }

        // POPUP 4: ENTER PIN
        Popup {
            id: pinPopup; anchors.centerIn: parent; width: 270; height: 330; modal: true; focus: true; closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
            background: Rectangle { color: "#0D0F14"; radius: 14; border.color: "#2D3340"; border.width: 1.5 }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 14; spacing: 10
                Text { text: pinAction === 1 ? "PIN FOR PARENTAL SETTINGS" : "PIN FOR " + modeNames[pendingMode]; color: "#FFFFFF"; font.pixelSize: 13; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                Text { text: pinError ? "WRONG PIN - TRY AGAIN" : "*".repeat(enteredPin.length) + "-".repeat(4 - enteredPin.length); color: pinError ? "#EF4444" : accentColor; font.pixelSize: 20; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                GridLayout {
                    Layout.fillWidth: true; columns: 3; rowSpacing: 6; columnSpacing: 6
                    Repeater {
                        model: ["1","2","3","4","5","6","7","8","9","CLR","0","OK"]
                        Button { Layout.fillWidth: true; Layout.preferredHeight: 42; text: modelData
                            onClicked: {
                                if (modelData === "CLR") { enteredPin = ""; pinError = false }
                                else if (modelData === "OK") { if (enteredPin === appStorage.savedPin) { pinPopup.close(); if (pinAction === 0) applyMode(pendingMode); else { loadSettingsTab(currentMode === 0 ? 1 : currentMode); settingsPopup.open() } } else { pinError = true; enteredPin = "" } }
                                else if (enteredPin.length < 4) { pinError = false; enteredPin += modelData; if (enteredPin.length === 4 && enteredPin === appStorage.savedPin) { pinPopup.close(); if (pinAction === 0) applyMode(pendingMode); else { loadSettingsTab(currentMode === 0 ? 1 : currentMode); settingsPopup.open() } } }
                            }
                            background: Rectangle { radius: 8; color: modelData === "OK" ? "#166534" : "#171B24" }
                            contentItem: Text { text: parent.text; color: "#FFFFFF"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                    }
                }
            }
        }

        // POPUP 5: PARENTAL SETTINGS
        Popup {
            id: settingsPopup; anchors.centerIn: parent; width: 315; height: 495; modal: true; focus: true; closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
            background: Rectangle { color: "#0D0F14"; radius: 14; border.color: "#2D3340"; border.width: 1.5 }
            Flickable {
                anchors.fill: parent; anchors.margins: 12; contentHeight: settingsCol.implicitHeight + 10; clip: true
                ColumnLayout {
                    id: settingsCol; width: parent.width; spacing: 8
                    Text { text: "PARENTAL SETTINGS"; color: "#FFFFFF"; font.pixelSize: 15; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                    RowLayout {
                        Layout.fillWidth: true; spacing: 6
                        Repeater {
                            model: ["RIDER 1", "RIDER 2"]
                            Button { Layout.fillWidth: true; Layout.preferredHeight: 30
                                text: modelData + (index === 0 && appStorage.r1Name.length > 0 ? " (" + appStorage.r1Name + ")" : (index === 1 && appStorage.r2Name.length > 0 ? " (" + appStorage.r2Name + ")" : ""))
                                onClicked: { appStorage.activeRiderSlot = index; reloadActiveRiderModes(); loadSettingsTab(settingsTab) }
                                background: Rectangle { radius: 7; color: appStorage.activeRiderSlot === index ? "#1B202C" : "#12151C"; border.color: appStorage.activeRiderSlot === index ? accentColor : "#262B36"; border.width: 1.5 }
                                contentItem: Text { text: parent.text; color: appStorage.activeRiderSlot === index ? "#FFFFFF" : "#9CA3AF"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight } }
                        }
                    }
                    RowLayout { Layout.fillWidth: true; spacing: 6; Text { text: "Name:"; color: "#D1D5DB"; font.pixelSize: 11; font.bold: true }
                        TextField { Layout.fillWidth: true; Layout.preferredHeight: 30; text: editRiderName; onTextChanged: editRiderName = text; color: "#FFFFFF"; font.pixelSize: 12; font.bold: true; background: Rectangle { radius: 6; color: "#141822"; border.color: "#2D3340"; border.width: 1 } } }
                    RowLayout {
                        Layout.fillWidth: true; spacing: 6
                        Repeater {
                            model: [1, 2, 3]
                            Button { Layout.fillWidth: true; Layout.preferredHeight: 30; text: modeNames[modelData]; onClicked: loadSettingsTab(modelData)
                                background: Rectangle { radius: 8; color: settingsTab === modelData ? "#1B202C" : "#12151C"; border.color: settingsTab === modelData ? accentColor : "#262B36"; border.width: 1.5 }
                                contentItem: Text { text: parent.text; color: settingsTab === modelData ? accentColor : "#9CA3AF"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                        }
                    }
                    RowLayout { Layout.fillWidth: true; Text { text: "Top Speed:"; color: "#D1D5DB"; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true }
                        Button { text: "-"; Layout.preferredWidth: 34; Layout.preferredHeight: 30; onClicked: editSpeed = Math.max(3, editSpeed - 1) }
                        Text { text: editSpeed + " km/h"; color: "#FFFFFF"; font.pixelSize: 12; font.bold: true; Layout.preferredWidth: 62; horizontalAlignment: Text.AlignHCenter }
                        Button { text: "+"; Layout.preferredWidth: 34; Layout.preferredHeight: 30; onClicked: editSpeed = Math.min(27, editSpeed + 1) } }
                    RowLayout { Layout.fillWidth: true; Text { text: "Torque (Amps):"; color: "#D1D5DB"; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true }
                        Button { text: "-"; Layout.preferredWidth: 34; Layout.preferredHeight: 30; onClicked: editAmps = Math.max(4.0, Math.round((editAmps - 0.5)*10)/10) }
                        Text { text: editAmps.toFixed(1) + " A"; color: "#FFFFFF"; font.pixelSize: 12; font.bold: true; Layout.preferredWidth: 62; horizontalAlignment: Text.AlignHCenter }
                        Button { text: "+"; Layout.preferredWidth: 34; Layout.preferredHeight: 30; onClicked: editAmps = Math.min(20.0, Math.round((editAmps + 0.5)*10)/10) } }
                    RowLayout { Layout.fillWidth: true; Text { text: "Launch Ramp:"; color: "#D1D5DB"; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true }
                        Button { text: "-"; Layout.preferredWidth: 34; Layout.preferredHeight: 30; onClicked: editRamp = Math.max(0.1, Math.round((editRamp - 0.1)*10)/10) }
                        Text { text: editRamp.toFixed(1) + " s"; color: "#FFFFFF"; font.pixelSize: 12; font.bold: true; Layout.preferredWidth: 62; horizontalAlignment: Text.AlignHCenter }
                        Button { text: "+"; Layout.preferredWidth: 34; Layout.preferredHeight: 30; onClicked: editRamp = Math.min(1.5, Math.round((editRamp + 0.1)*10)/10) } }

                    Button { Layout.fillWidth: true; Layout.preferredHeight: 36; text: "DEADBAND (" + editDeadband + "%) & CURVE (" + editCurve + "%) GRAPH ▸"
                        onClicked: { curveGraphPopup.open(); throttleCurveCanvas.requestPaint() }
                        background: Rectangle { radius: 8; color: "#141822"; border.color: accentColor; border.width: 1 }
                        contentItem: Text { text: parent.text; color: accentColor; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }

                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 38; radius: 8; color: "#141822"; border.color: appStorage.limpHomeEnabled ? "#F59E0B" : "#262B36"; border.width: 1
                        RowLayout { anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; Text { text: "Limp Home Mode (<=20% Batt -> 6 km/h)"; color: "#FFFFFF"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true } Switch { checked: appStorage.limpHomeEnabled; onToggled: appStorage.limpHomeEnabled = checked } } }

                    Text { text: "CUSTOMIZE MILESTONE REWARDS"; color: accentColor; font.pixelSize: 10; font.bold: true }
                    RowLayout { Layout.fillWidth: true; Text { text: "10m:"; color: "#9CA3AF"; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 38 } TextField { Layout.fillWidth: true; Layout.preferredHeight: 28; text: editPrize0; onTextChanged: editPrize0 = text; color: "#FFFFFF"; font.pixelSize: 11; background: Rectangle { radius: 6; color: "#141822"; border.color: "#2D3340"; border.width: 1 } } }
                    RowLayout { Layout.fillWidth: true; Text { text: "50m:"; color: "#9CA3AF"; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 38 } TextField { Layout.fillWidth: true; Layout.preferredHeight: 28; text: editPrize1; onTextChanged: editPrize1 = text; color: "#FFFFFF"; font.pixelSize: 11; background: Rectangle { radius: 6; color: "#141822"; border.color: "#2D3340"; border.width: 1 } } }
                    RowLayout { Layout.fillWidth: true; Text { text: "100m:"; color: "#9CA3AF"; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 38 } TextField { Layout.fillWidth: true; Layout.preferredHeight: 28; text: editPrize2; onTextChanged: editPrize2 = text; color: "#FFFFFF"; font.pixelSize: 11; background: Rectangle { radius: 6; color: "#141822"; border.color: "#2D3340"; border.width: 1 } } }
                    RowLayout { Layout.fillWidth: true; Text { text: "500m:"; color: "#9CA3AF"; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 38 } TextField { Layout.fillWidth: true; Layout.preferredHeight: 28; text: editPrize3; onTextChanged: editPrize3 = text; color: "#FFFFFF"; font.pixelSize: 11; background: Rectangle { radius: 6; color: "#141822"; border.color: "#2D3340"; border.width: 1 } } }
                    RowLayout { Layout.fillWidth: true; Text { text: "1km:"; color: "#9CA3AF"; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 38 } TextField { Layout.fillWidth: true; Layout.preferredHeight: 28; text: editPrize4; onTextChanged: editPrize4 = text; color: "#FFFFFF"; font.pixelSize: 11; background: Rectangle { radius: 6; color: "#141822"; border.color: "#2D3340"; border.width: 1 } } }

                    Button {
                        Layout.fillWidth: true; Layout.preferredHeight: 38; text: "SAVE & APPLY " + modeNames[settingsTab]
                        onClicked: {
                            var cn = editRiderName.trim()
                            var p0 = editPrize0.trim().length > 0 ? editPrize0.trim() : "Choose a Movie"
                            var p1 = editPrize1.trim().length > 0 ? editPrize1.trim() : "Pick a Lollie"
                            var p2 = editPrize2.trim().length > 0 ? editPrize2.trim() : "Ice Cream Trip"
                            var p3 = editPrize3.trim().length > 0 ? editPrize3.trim() : "Stay Up 30m Late"
                            var p4 = editPrize4.trim().length > 0 ? editPrize4.trim() : "New Bike Sticker Pack"
                            if (appStorage.activeRiderSlot === 1) {
                                if (cn.length > 0) { appStorage.r2Name = cn; appStorage.r2Configured = true }
                                appStorage.r2DeadbandPct = editDeadband; appStorage.r2CurvePct = editCurve
                                appStorage.r2Prize0 = p0; appStorage.r2Prize1 = p1; appStorage.r2Prize2 = p2; appStorage.r2Prize3 = p3; appStorage.r2Prize4 = p4
                                if (settingsTab === 1) { appStorage.r2SpeedLearn = editSpeed; appStorage.r2AmpsLearn = editAmps; appStorage.r2RampLearn = editRamp }
                                else if (settingsTab === 2) { appStorage.r2SpeedStreet = editSpeed; appStorage.r2AmpsStreet = editAmps; appStorage.r2RampStreet = editRamp }
                                else if (settingsTab === 3) { appStorage.r2SpeedRace = editSpeed; appStorage.r2AmpsRace = editAmps; appStorage.r2RampRace = editRamp }
                            } else {
                                if (cn.length > 0) { appStorage.r1Name = cn; appStorage.r1Configured = true }
                                appStorage.r1DeadbandPct = editDeadband; appStorage.r1CurvePct = editCurve
                                appStorage.r1Prize0 = p0; appStorage.r1Prize1 = p1; appStorage.r1Prize2 = p2; appStorage.r1Prize3 = p3; appStorage.r1Prize4 = p4
                                if (settingsTab === 1) { appStorage.r1SpeedLearn = editSpeed; appStorage.r1AmpsLearn = editAmps; appStorage.r1RampLearn = editRamp }
                                else if (settingsTab === 2) { appStorage.r1SpeedStreet = editSpeed; appStorage.r1AmpsStreet = editAmps; appStorage.r1RampStreet = editRamp }
                                else if (settingsTab === 3) { appStorage.r1SpeedRace = editSpeed; appStorage.r1AmpsRace = editAmps; appStorage.r1RampRace = editRamp }
                            }
                            reloadActiveRiderModes(); applyMode(settingsTab); settingsPopup.close()
                        }
                        background: Rectangle { radius: 10; color: "#166534"; border.color: "#22C55E"; border.width: 1 }
                        contentItem: Text { text: parent.text; color: "#FFFFFF"; font.pixelSize: 12; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    }

                    RowLayout {
                        Layout.fillWidth: true; spacing: 5
                        Button { Layout.fillWidth: true; Layout.preferredHeight: 32; text: "THEME"; onClicked: { settingsPopup.close(); themePopup.open() } background: Rectangle { radius: 8; color: "#171B24" } contentItem: Text { text: parent.text; color: "#9CA3AF"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                        Button { Layout.fillWidth: true; Layout.preferredHeight: 32; text: "RESET PIN"; onClicked: { settingsPopup.close(); startCreatePin() } background: Rectangle { radius: 8; color: "#171B24" } contentItem: Text { text: parent.text; color: "#9CA3AF"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                        Button { Layout.fillWidth: true; Layout.preferredHeight: 32; text: "RESET PRIZES"; onClicked: { if (appStorage.activeRiderSlot === 1) { appStorage.r2RewardMeters = 0.0; appStorage.r2BadgesMask = 0 } else { appStorage.r1RewardMeters = 0.0; appStorage.r1BadgesMask = 0 } } background: Rectangle { radius: 8; color: "#2A0E12" } contentItem: Text { text: parent.text; color: "#FCA5A5"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                    }
                }
            }
        }

        // POPUP 6: THROTTLE DEADBAND & CURVE GRAPH
        Popup {
            id: curveGraphPopup; anchors.centerIn: parent; width: 305; height: 365; modal: true; focus: true; closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
            background: Rectangle { color: "#0D0F14"; radius: 14; border.color: accentColor; border.width: 1.5 }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 14; spacing: 10
                Text { text: "THROTTLE DEADBAND & CURVE"; color: "#FFFFFF"; font.pixelSize: 14; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 165; radius: 10; color: "#090B10"; border.color: "#1F242D"; border.width: 1
                    Canvas {
                        id: throttleCurveCanvas; anchors.fill: parent; anchors.margins: 12
                        onPaint: {
                            var ctx = getContext("2d"); ctx.reset(); var w = width; var h = height
                            ctx.strokeStyle = "#1B202C"; ctx.lineWidth = 1
                            for (var g = 1; g <= 3; g++) { ctx.beginPath(); ctx.moveTo(0, (h/4)*g); ctx.lineTo(w, (h/4)*g); ctx.stroke(); ctx.beginPath(); ctx.moveTo((w/4)*g, 0); ctx.lineTo((w/4)*g, h); ctx.stroke() }
                            ctx.beginPath(); ctx.setLineDash([4,4]); ctx.moveTo(0, h); ctx.lineTo(w, 0); ctx.strokeStyle = "#4B5563"; ctx.lineWidth = 1; ctx.stroke(); ctx.setLineDash([])
                            var dbX = (editDeadband / 100.0) * w
                            ctx.fillStyle = "rgba(239,68,68,0.22)"; ctx.fillRect(0, 0, dbX, h)
                            var expF = 1.0 + (editCurve / 100.0) * 3.0
                            ctx.beginPath(); ctx.moveTo(0, h); ctx.lineTo(dbX, h)
                            for (var i = 1; i <= 40; i++) { var t = i / 40.0; ctx.lineTo(dbX + t*(w - dbX), h - Math.pow(t, expF)*h) }
                            ctx.strokeStyle = accentColor; ctx.lineWidth = 3; ctx.stroke()
                        }
                    }
                    Text { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.margins: 6; text: "DEADBAND ZONE"; color: "#FCA5A5"; font.pixelSize: 8; font.bold: true }
                    Text { anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 6; text: "SOFT-START CURVE"; color: accentColor; font.pixelSize: 8; font.bold: true }
                }
                RowLayout { Layout.fillWidth: true; Text { text: "Deadband (Play):"; color: "#D1D5DB"; font.pixelSize: 12; font.bold: true; Layout.fillWidth: true }
                    Button { text: "-"; Layout.preferredWidth: 36; Layout.preferredHeight: 32; onClicked: { editDeadband = Math.max(0, editDeadband - 2); throttleCurveCanvas.requestPaint() } }
                    Text { text: editDeadband + "%"; color: "#FFFFFF"; font.pixelSize: 13; font.bold: true; Layout.preferredWidth: 52; horizontalAlignment: Text.AlignHCenter }
                    Button { text: "+"; Layout.preferredWidth: 36; Layout.preferredHeight: 32; onClicked: { editDeadband = Math.min(30, editDeadband + 2); throttleCurveCanvas.requestPaint() } } }
                RowLayout { Layout.fillWidth: true; Text { text: "Soft-Start Curve:"; color: "#D1D5DB"; font.pixelSize: 12; font.bold: true; Layout.fillWidth: true }
                    Button { text: "-"; Layout.preferredWidth: 36; Layout.preferredHeight: 32; onClicked: { editCurve = Math.max(0, editCurve - 5); throttleCurveCanvas.requestPaint() } }
                    Text { text: editCurve + "%"; color: "#FFFFFF"; font.pixelSize: 13; font.bold: true; Layout.preferredWidth: 52; horizontalAlignment: Text.AlignHCenter }
                    Button { text: "+"; Layout.preferredWidth: 36; Layout.preferredHeight: 32; onClicked: { editCurve = Math.min(100, editCurve + 5); throttleCurveCanvas.requestPaint() } } }
                Button { Layout.fillWidth: true; Layout.preferredHeight: 38; text: "DONE"; onClicked: curveGraphPopup.close(); background: Rectangle { radius: 10; color: accentColor } contentItem: Text { text: parent.text; color: "#000000"; font.pixelSize: 12; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
            }
        }

        // POPUP 7: REWARD UNLOCKED
        Popup {
            id: rewardPopup; anchors.centerIn: parent; width: 285; height: 235; modal: true; focus: true; closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
            background: Rectangle { color: "#0D0F14"; radius: 14; border.color: accentColor; border.width: 2 }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 16; spacing: 10
                Text { text: "★ REWARD UNLOCKED! ★"; color: "#FACC15"; font.pixelSize: 14; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                Text { text: newlyUnlockedTitle; color: "#FFFFFF"; font.pixelSize: 17; font.bold: true; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                Text { text: (activeRiderName.length > 0 ? activeRiderName + " rode " : "Rode ") + newlyUnlockedDist + "!"; color: secondaryColor; font.pixelSize: 13; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                Button { Layout.fillWidth: true; Layout.preferredHeight: 40; text: "AWESOME!"; onClicked: rewardPopup.close(); background: Rectangle { radius: 10; color: accentColor } contentItem: Text { text: parent.text; color: "#000000"; font.pixelSize: 13; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
            }
        }

        // POPUP 8: HIDDEN 5-TAP TECHNICIAN // WARRANTY LOG
        Popup {
            id: techLogPopup; anchors.centerIn: parent; width: 310; height: 440; modal: true; focus: true; closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
            background: Rectangle { color: "#090B10"; radius: 14; border.color: "#38BDF8"; border.width: 1.5 }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 14; spacing: 8
                Text { text: "TECHNICIAN // WARRANTY LOG"; color: "#38BDF8"; font.pixelSize: 14; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                Text { text: "NON-VOLATILE LIFETIME TELEMETRY & FAULT HISTORY"; color: "#6B7280"; font.pixelSize: 9; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                GridLayout {
                    Layout.fillWidth: true; columns: 2; rowSpacing: 6; columnSpacing: 6
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 46; radius: 8; color: "#111318"; border.color: "#1F242D"; border.width: 1
                        ColumnLayout { anchors.fill: parent; anchors.margins: 6; spacing: 1; Text { text: "LIFETIME ODOMETER"; color: "#6B7280"; font.pixelSize: 8; font.bold: true } Text { text: odoKm.toFixed(2) + " km"; color: "#FFFFFF"; font.pixelSize: 13; font.bold: true } } }
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 46; radius: 8; color: "#111318"; border.color: "#1F242D"; border.width: 1
                        ColumnLayout { anchors.fill: parent; anchors.margins: 6; spacing: 1; Text { text: "VESC FLASH TACHO"; color: "#6B7280"; font.pixelSize: 8; font.bold: true } Text { text: appStorage.lastVescTachoKm.toFixed(2) + " km"; color: "#38BDF8"; font.pixelSize: 13; font.bold: true } } }
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 46; radius: 8; color: "#111318"; border.color: "#1F242D"; border.width: 1
                        ColumnLayout { anchors.fill: parent; anchors.margins: 6; spacing: 1; Text { text: "LIFETIME RIDE HOURS"; color: "#6B7280"; font.pixelSize: 8; font.bold: true } Text { text: appStorage.lifetimeRideHours.toFixed(2) + " hrs"; color: "#FFFFFF"; font.pixelSize: 13; font.bold: true } } }
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 46; radius: 8; color: "#111318"; border.color: "#1F242D"; border.width: 1
                        ColumnLayout { anchors.fill: parent; anchors.margins: 6; spacing: 1; Text { text: "ECU POWER-ON HOURS"; color: "#6B7280"; font.pixelSize: 8; font.bold: true } Text { text: appStorage.lifetimeOnHours.toFixed(2) + " hrs"; color: "#FFFFFF"; font.pixelSize: 13; font.bold: true } } }
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 46; radius: 8; color: "#111318"; border.color: "#1F242D"; border.width: 1
                        ColumnLayout { anchors.fill: parent; anchors.margins: 6; spacing: 1; Text { text: "PEAK FET / MOTOR TEMP"; color: "#6B7280"; font.pixelSize: 8; font.bold: true } Text { text: appStorage.peakFetTempC.toFixed(1) + "°C / " + appStorage.peakMotorTempC.toFixed(1) + "°C"; color: "#FBBF24"; font.pixelSize: 12; font.bold: true } } }
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 46; radius: 8; color: "#111318"; border.color: "#1F242D"; border.width: 1
                        ColumnLayout { anchors.fill: parent; anchors.margins: 6; spacing: 1; Text { text: "PEAK AMPS / MIN VOLTS"; color: "#6B7280"; font.pixelSize: 8; font.bold: true } Text { text: appStorage.peakMotorAmps.toFixed(1) + "A / " + (appStorage.minPackVolts > 90 ? "--" : appStorage.minPackVolts.toFixed(1) + "V"); color: "#4ADE80"; font.pixelSize: 12; font.bold: true } } }
                }
                Text { text: "RECORDED VESC FAULT CODES:"; color: "#9CA3AF"; font.pixelSize: 10; font.bold: true }
                Rectangle {
                    Layout.fillWidth: true; Layout.fillHeight: true; radius: 8; color: "#111318"; border.color: "#1F242D"; border.width: 1
                    Flickable {
                        anchors.fill: parent; anchors.margins: 8; contentHeight: faultTextItem.implicitHeight; clip: true
                        Text { id: faultTextItem; width: parent.width; text: appStorage.faultHistoryLog.length > 0 ? appStorage.faultHistoryLog : "NO FAULTS RECORDED (CLEAN WARRANTY LOG)"; color: appStorage.faultHistoryLog.length > 0 ? "#FCA5A5" : "#4ADE80"; font.pixelSize: 10; wrapMode: Text.WordWrap }
                    }
                }
                Button { Layout.fillWidth: true; Layout.preferredHeight: 36; text: "CLOSE TECHNICIAN LOG"; onClicked: techLogPopup.close(); background: Rectangle { radius: 8; color: "#171B24"; border.color: "#38BDF8"; border.width: 1 } contentItem: Text { text: parent.text; color: "#FFFFFF"; font.pixelSize: 11; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
            }
        }
    }
}