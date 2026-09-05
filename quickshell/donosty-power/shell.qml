import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import "."

ShellRoot {

    id: root
    property bool menuOpen: false
    property bool closing: false
    property string activeSection: "power"
    property var audioSink: Pipewire.defaultAudioSink

    PwObjectTracker {
        id: audioTracker
        objects: [root.audioSink]
    }
    property int brightness: 100
    property bool readingMode: false
    property int readingTemperature: 2500
    property bool airplaneMode: false
    property bool wifiEnabled: false
    property bool wifiConnected: false
    property string wifiNetwork: "Off"
    property bool bluetoothEnabled: false
    property bool wifiBeforeAirplane: false
    property bool bluetoothBeforeAirplane: false

    // Detail page opened from the Controls grid: "", "wifi", or "bluetooth".
    property string activeDetail: ""
    property var wifiNetworks: []
    property var bluetoothDevices: []
    property bool wifiScanning: false
    property bool bluetoothScanning: false
    property string wifiMessage: ""
    property string bluetoothMessage: ""
    property bool wifiPasswordPromptVisible: false
    property string pendingWifiSsid: ""
    property string wifiScript: "/home/donosty/.config/quickshell/donosty-power/scripts/wifi.py"
    property string bluetoothScript: "/home/donosty/.config/quickshell/donosty-power/scripts/bluetooth.py"


    function splitNmcliEscaped(line): list<string> {
        const fields = []
        let current = ""
        let escaped = false

        for (const ch of line) {
            if (escaped) {
                current += ch
                escaped = false
                continue
            }

            if (ch === "\\") {
                escaped = true
                continue
            }

            if (ch === ":") {
                fields.push(current)
                current = ""
                continue
            }

            current += ch
        }

        fields.push(current)
        return fields
    }

    function refreshWifiNetworks(): void {
        if (!root.wifiEnabled) {
            root.wifiNetworks = []
            root.wifiMessage = "Wi-Fi is off"
            root.wifiScanning = false
            return
        }

        root.wifiScanning = true
        scanWifi.running = true
    }

    function refreshBluetoothDevices(): void {
        if (!root.bluetoothEnabled) {
            root.bluetoothDevices = []
            root.bluetoothMessage = "Bluetooth is off"
            root.bluetoothScanning = false
            return
        }

        startBluetoothScan()
    }

    function startBluetoothScan(): void {
        if (!root.bluetoothEnabled) {
            root.bluetoothMessage = "Bluetooth is off"
            root.bluetoothScanning = false
            return
        }

        if (bluetoothScan.running)
            return

        root.bluetoothScanning = true
        bluetoothScan.running = true
    }

    function openWifiPage(): void {
        root.activeDetail = "wifi"
        refreshWifiNetworks()
    }

    function openBluetoothPage(): void {
        root.activeDetail = "bluetooth"
        if (!root.bluetoothEnabled) {
            root.bluetoothMessage = "Bluetooth is off"
            return
        }

        root.bluetoothScanning = true
        if (!bluetoothScan.running)
            bluetoothScan.running = true
    }

    function closeDetail(): void {
        root.activeDetail = ""
        root.wifiPasswordPromptVisible = false
        root.pendingWifiSsid = ""
    }

    function connectOpenWifi(ssid: string): void {
        root.wifiMessage = "Connecting to " + ssid
        connectWifi.ssid = ssid
        connectWifi.password = ""
        connectWifi.running = true
    }

    function askWifiPassword(ssid: string): void {
        root.pendingWifiSsid = ssid
        root.wifiPasswordPromptVisible = true
        wifiPasswordField.text = ""
        Qt.callLater(() => wifiPasswordField.forceActiveFocus())
    }

    function submitWifiPassword(): void {
        const password = wifiPasswordField.text

        if (password.length === 0) {
            root.wifiMessage = "Enter the Wi-Fi password"
            return
        }

        root.wifiPasswordPromptVisible = false
        root.wifiMessage = "Connecting to " + root.pendingWifiSsid
        connectWifi.ssid = root.pendingWifiSsid
        connectWifi.password = password
        connectWifi.running = true
        root.pendingWifiSsid = ""
        wifiPasswordField.text = ""
    }

    Timer {
        id: closeTimer

        interval: 220
        repeat: false

        onTriggered: {
           root.closing = false
        }	
    }

    function openMenu(): void {
        closeTimer.stop()
        root.closing = false
        root.menuOpen = true
        Qt.callLater(() => powerPanel.forceActiveFocus())
    }

    function closeMenu(): void {
        root.activeDetail = ""
        root.wifiPasswordPromptVisible = false
        root.pendingWifiSsid = ""
        root.menuOpen = false
        root.closing = true
        wifiPasswordField.text = ""
        closeTimer.restart()
    }

    function toggleMenu(): void {
        if (root.menuOpen)
            closeMenu()
        else
            openMenu()
    }

    IpcHandler {
        target: "donostyPower"

        function toggle(): void {
            root.toggleMenu()
        }

        function open(): void {
            root.openMenu()
        }

        function close(): void {
            root.closeMenu()
        }
    }


    function refreshSystemState(): void {
        getBrightness.running = true

        getWifiRadio.running = true
        getWifiConnection.running = true

        getBluetoothState.running = true
    }


    Process {
        id: getWifiRadio

        command: [
            "nmcli",
            "-t",
            "-f",
            "WIFI",
            "general"
        ]

        stdout: SplitParser {
            onRead: data => {
                const state = data.trim()

                root.wifiEnabled = state === "enabled"

                if (!root.wifiEnabled) {
                    root.wifiConnected = false
                    root.wifiNetwork = "Off"
                }
            }
        }
    }

    Process {
        id: getWifiConnection

        command: [
            "nmcli",
            "-t",
            "-f",
            "DEVICE,TYPE,STATE,CONNECTION",
            "device",
            "status"
        ]

        stdout: SplitParser {
            onRead: data => {
                const line = data.trim()
                if (line.length === 0)
                    return

                const parts = line.split(":")
                if (parts.length < 4 || parts[1] !== "wifi")
                    return

                const state = parts[2]
                const connection = parts.slice(3).join(":")

                root.wifiConnected = state === "connected"
                root.wifiNetwork = root.wifiConnected
                    ? connection
                    : (root.wifiEnabled ? "Disconnected" : "Off")
            }
        }
    }

    Process {
        id: enableWifi

        command: [
            "nmcli",
            "radio",
            "wifi",
            "on"
        ]
    }

    Process {
        id: disableWifi

        command: [
            "nmcli",
            "radio",
            "wifi",
            "off"
        ]
    }


    Process {
        id: getBrightness

        command: ["brightnessctl", "-m"]

        stdout: SplitParser {
            onRead: data => {
                const match = data.trim().match(/(\d+)\s*%\s*$/)

                if (match) {
                    root.brightness = Math.max(
                        0,
                        Math.min(100, parseInt(match[1]))
                    )
                }
            }
        }
    }

    Process {
        id: setBrightness

        property int value: root.brightness

        command: [
            "brightnessctl",
            "set",
            value + "%"
        ]

        onExited: refreshSystemState()
    }


    Process {
        id: enableReading

        command: [
            "hyprctl",
            "hyprsunset",
            "temperature",
            "4500"
        ]
    }

    Process {
        id: disableReading

        command: [
            "hyprctl",
            "hyprsunset",
            "identity"
        ]
    }


    // =========================
    // Power menu actions
    // =========================

    Process {
        id: powerLock

        command: [
            "hyprlock"
        ]
    }

    Process {
        id: powerLogout

        command: [
            "hyprctl",
            "dispatch",
            "exit"
        ]
    }

    Process {
        id: powerSuspend

        command: [
            "systemctl",
            "suspend"
        ]
    }

    Process {
        id: powerHibernate

        command: [
            "systemctl",
            "hibernate"
        ]
    }

    Process {
        id: powerReboot

        command: [
            "systemctl",
            "reboot"
        ]
    }

    Process {
        id: powerShutdown

        command: [
            "systemctl",
            "poweroff"
        ]
    }


    Process {
        id: enableAirplane

        command: [
            "nmcli",
            "radio",
            "wifi",
            "off"
        ]
    }

    Process {
        id: disableAirplane

        command: [
            "nmcli",
            "radio",
            "wifi",
            "on"
        ]
    }


    Process {
         id: getBluetoothState

        command: [
            "rfkill",
            "-n",
            "-o",
            "SOFT",
            "list",
            "bluetooth"
        ]

        stdout: SplitParser {
            onRead: data => {
                root.bluetoothEnabled =
                    data.trim().toLowerCase() === "unblocked"
            }
        }
    }


    Process {
        id: blockBluetooth

        command: [
            "rfkill",
            "block",
            "bluetooth"
        ]
    }

    Process {
        id: unblockBluetooth

        command: [
            "rfkill",
            "unblock",
            "bluetooth"
        ]
    }


    Process {
        id: scanWifi

        command: [
            "/usr/bin/python3",
            root.wifiScript,
            "scan"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(this.text)

                    if (!result.ok) {
                        root.wifiNetworks = []
                        root.wifiMessage = result.error || "Wi-Fi scan failed"
                    } else {
                        root.wifiNetworks = result.networks || []
                        root.wifiMessage = root.wifiNetworks.length > 0
                            ? root.wifiNetworks.length + " networks found"
                            : "No networks found"
                    }
                } catch (error) {
                    root.wifiNetworks = []
                    root.wifiMessage = "Invalid Wi-Fi response"
                }

                root.wifiScanning = false
            }
        }

        onExited: (exitCode, exitStatus) => {
            root.wifiScanning = false
            if (exitCode !== 0 && root.wifiNetworks.length === 0)
                root.wifiMessage = "Wi-Fi backend failed"
        }
    }

    Process {
        id: bluetoothScan

        command: [
            "/usr/bin/python3",
            root.bluetoothScript,
            "scan"
        ]

        onStarted: {
            root.bluetoothScanning = true
            root.bluetoothMessage = "Scanning devices..."
        }

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(this.text)

                    if (!result.ok) {
                        root.bluetoothDevices = []
                        root.bluetoothMessage =
                            result.error || "Bluetooth scan failed"
                    } else {
                        root.bluetoothDevices = result.devices || []
                        root.bluetoothMessage =
                            root.bluetoothDevices.length > 0
                                ? root.bluetoothDevices.length + " devices found"
                                : "No discovered devices"
                    }
                } catch (error) {
                    root.bluetoothDevices = []
                    root.bluetoothMessage = "Invalid Bluetooth response"
                }

                root.bluetoothScanning = false
            }
        }

        onExited: (exitCode, exitStatus) => {
            root.bluetoothScanning = false
            if (exitCode !== 0 && root.bluetoothDevices.length === 0)
                root.bluetoothMessage = "Bluetooth backend failed"
        }
    }

    Process {
        id: connectWifi

        property string ssid: ""
        property string password: ""

        command: password !== ""
            ? [
                "/usr/bin/python3",
                root.wifiScript,
                "connect",
                ssid,
                password
            ]
            : [
                "/usr/bin/python3",
                root.wifiScript,
                "connect",
                ssid
            ]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(this.text)
                    const target = ssid

                    if (result.ok) {
                        root.wifiMessage = "Connected to " + target
                        root.wifiPasswordPromptVisible = false
                        getWifiConnection.running = true
                        Qt.callLater(root.refreshWifiNetworks)
                    } else {
                        root.wifiMessage =
                            result.message || "Could not connect to " + target
                    }
                } catch (error) {
                    root.wifiMessage = "Invalid Wi-Fi response"
                }

                password = ""
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0 && root.wifiMessage.indexOf("Connecting to") === 0)
                root.wifiMessage = "Wi-Fi connection failed"
        }
    }

    Process {
        id: connectBluetooth

        property string address: ""

        command: [
            "/usr/bin/python3",
            root.bluetoothScript,
            "connect",
            address
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(this.text)

                    root.bluetoothMessage = result.ok
                        ? "Connected"
                        : (result.message || "Could not connect")
                } catch (error) {
                    root.bluetoothMessage = "Invalid Bluetooth response"
                }
            }
        }
    }


    Component.onCompleted: {
        refreshSystemState()
    }



    Timer {
        id: systemStateTimer

        interval: 3000
        repeat: true
        running: true

        onTriggered: {
            refreshSystemState()
        }
    }


    PanelWindow {
        id: powerPanel
        visible: root.menuOpen || root.closing

        // Full-screen transparent surface: it can detect clicks outside the
        // visual menu while still releasing those events when the menu closes.
        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }

        implicitWidth: 1
        implicitHeight: 1

        focusable: root.menuOpen
        WlrLayershell.keyboardFocus: root.menuOpen
            ? WlrKeyboardFocus.Exclusive
            : WlrKeyboardFocus.None
        WlrLayershell.layer: WlrLayer.Top

        color: "transparent"
        exclusiveZone: 0
        aboveWindows: true

        MouseArea {
            id: outsideMenuArea
            anchors.fill: parent
            enabled: root.menuOpen
            z: 0

            onClicked: {
                root.closeMenu()
                mouse.accepted = true
            }
        }

        Rectangle {
            id: background
            anchors {
                top: parent.top
                right: parent.right
                topMargin: 70
                rightMargin: 18
            }

            width: 390
            height: root.activeDetail === "" ? 470 : 780


            radius: Theme.radius

            color: Theme.background

            border.width: 1
            border.color: Theme.forest

	    layer.enabled: true

	    opacity: root.menuOpen ? 1.0 : 0.0
	    scale: root.menuOpen ? 1.0 : 0.94

	    transformOrigin: Item.TopRight

	    Behavior on opacity {
	        NumberAnimation {
		    duration: 180
		    easing.type: Easing.OutCubic
	        }
	    }

	    Behavior on scale {
	        NumberAnimation {
            	    duration: 220
            	    easing.type: Easing.OutBack
            	    easing.overshoot: 1.15
        	}
	    }

            Text {
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 24
                    leftMargin: 26
                }

                text: "Donosty"

                color: Theme.cream

                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 20
                font.weight: Font.Bold
            }

            Text {
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 51
                    leftMargin: 27
                }

                text: "CONTROL CENTER"

                color: Theme.leaf

                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
                font.letterSpacing: 1.2
	    }

		
	    Row {
    		id: sectionSelector

    		anchors {
        		top: parent.top
        		left: parent.left
        		right: parent.right

        		topMargin: 82
        		leftMargin: 20
        		rightMargin: 20
    		}

    		spacing: 10

   		 Rectangle {
        		width: 170
        		height: 46

        		radius: 14

        		color: root.activeSection === "power"
            		? Theme.surfaceHover
            		: Theme.surface

        		border.width: 1

        		border.color: root.activeSection === "power"
            		? Theme.green
            		: Theme.forest

        		Behavior on color {
            			ColorAnimation {
                			duration: 160
           			 }
       			 }

       			 Behavior on border.color {
            			ColorAnimation {
                			duration: 160
            			}
        		}

        		Text {
            			anchors.centerIn: parent

            			text: "󰐥  Power"

            			color: root.activeSection === "power"
                			? Theme.green
                			: Theme.muted

            			font.family: "JetBrainsMono Nerd Font"
            			font.pixelSize: 14
            			font.weight: Font.Medium
        		}

        		MouseArea {
            			anchors.fill: parent
            			cursorShape: Qt.PointingHandCursor

            			onClicked: { root.activeSection = "power"; root.closeDetail() }
        		}
    		}

    		Rectangle {
        		width: 170
        		height: 46

        		radius: 14

        		color: root.activeSection === "controls"
            		    ? Theme.surfaceHover
            		    : Theme.surface

        		border.width: 1

        		border.color: root.activeSection === "controls"
            		    ? Theme.leaf
            		    : Theme.forest

        		Behavior on color {
            			ColorAnimation {
                			duration: 160
            			}
        		}

        		Behavior on border.color {
            			ColorAnimation {
                			duration: 160
            			}
        		}

        		Text {
            			anchors.centerIn: parent

            			text: "󰒓  Controls"

            			color: root.activeSection === "controls"
                		    ? Theme.leaf
                		    : Theme.muted

            			font.family: "JetBrainsMono Nerd Font"
            			font.pixelSize: 14
            			font.weight: Font.Medium
        		}

        		MouseArea {
            			anchors.fill: parent
            			cursorShape: Qt.PointingHandCursor

            			onClicked: { root.activeSection = "controls"; root.closeDetail() }
        		}
    		}
	    }

	    Grid {
		anchors {
		    top: parent.top
		    left: parent.left
		    right: parent.right

		    topMargin: 145
		    leftMargin: 20
		    rightMargin: 20
	        }


		visible: root.activeSection === "power"

		opacity: root.activeSection === "power" ? 1 : 0

		Behavior on opacity {
    			NumberAnimation {
        			duration: 140
        			easing.type: Easing.OutCubic
    			}
		}

		columns: 2

		columnSpacing: 10
		rowSpacing: 10

        PowerButton {
            icon: "󰌾"
            title: "Lock"
            accent: Theme.green

            onClicked: {
                root.closeMenu()
                Qt.callLater(() => powerLock.running = true)
            }
        }

        PowerButton {
            icon: "󰍃"
            title: "Logout"
            accent: Theme.cream

            onClicked: {
                root.closeMenu()
                Qt.callLater(() => powerLogout.running = true)
            }
        }

        PowerButton {
            icon: "󰒲"
            title: "Suspend"
            accent: Theme.leaf

            onClicked: {
                root.closeMenu()
                Qt.callLater(() => powerSuspend.running = true)
            }
        }

        PowerButton {
            icon: "󰜉"
            title: "Hibernate"
            accent: Theme.beige

            onClicked: {
                root.closeMenu()
                Qt.callLater(() => powerHibernate.running = true)
            }
        }

        PowerButton {
            icon: "󰑓"
            title: "Reboot"
            accent: Theme.green

            onClicked: {
                root.closeMenu()
                Qt.callLater(() => powerReboot.running = true)
            }
        }

        PowerButton {
            icon: "󰐥"
            title: "Shutdown"
            accent: Theme.beigeStrong

            onClicked: {
                root.closeMenu()
                Qt.callLater(() => powerShutdown.running = true)
            }
        }
	   }

	   Item {
		    id: controlsSection

		    anchors {
                top: parent.top
                left: parent.left
                right: parent.right

                topMargin: 140
                leftMargin: 20
                rightMargin: 20
            }

            height: 310

		    visible: root.activeSection === "controls"

		    opacity: root.activeSection === "controls" ? 1 : 0

		    Behavior on opacity {
			NumberAnimation {
			    duration: 160
			    easing.type: Easing.OutCubic
			}
		    }

		    Grid {
			anchors.fill: parent

			columns: 2

			columnSpacing: 10
			rowSpacing: 10

			ControlButton {
    	      		    icon: "󰖩"

    			    title: "Wi-Fi"

			    subtitle: {
				if (!root.wifiEnabled)
				    return "Off"

				if (root.wifiConnected)
				    return root.wifiNetwork

				return "Disconnected"
			    }

			    accent: root.wifiEnabled
				? Theme.green
				: Theme.muted

			    onClicked: {
			        root.openWifiPage()
			    }
			}

			
			ControlButton {
			    icon: "󰂯"

			    title: "Bluetooth"

			    subtitle: root.bluetoothEnabled
				? "On"
				: "Off"

			    accent: root.bluetoothEnabled
				? Theme.leaf
				: Theme.muted

			    onClicked: {
			        root.openBluetoothPage()
			    }
			}


			BrightnessControl {
    			    value: root.brightness
    			    accent: Theme.beige

    			    onBrightnessChanged: value => {
                    root.brightness = value
                    setBrightness.value = value
                    setBrightness.running = true
                }
			}

            SoundControl {
                audioSink: root.audioSink
                accent: Theme.cream
            }

			ControlButton {
			    icon: "󰀝"
			    title: "Airplane"
			    subtitle: root.airplaneMode
        			? "On"
        			: "Off"

    			    accent: root.airplaneMode
        			? Theme.beigeStrong
        			: Theme.muted

    			    onClicked: {
				    if (!root.airplaneMode) {

					root.wifiBeforeAirplane =
					    root.wifiEnabled

					root.bluetoothBeforeAirplane =
					    root.bluetoothEnabled

					root.airplaneMode = true

					if (root.wifiEnabled)
					    disableWifi.running = true

					if (root.bluetoothEnabled)
					    blockBluetooth.running = true

				    } else {

					root.airplaneMode = false

					if (root.wifiBeforeAirplane)
					    enableWifi.running = true

					if (root.bluetoothBeforeAirplane)
					    unblockBluetooth.running = true
				    }
				}
		        }

			ControlButton {

				icon: ""

    				title: "Reading"

    				subtitle: root.readingMode
        				? "4500k"
                        		: "Off"

    				accent: root.readingMode
        				? Theme.beige
        				: Theme.leaf

    				onClicked: {
        				root.readingMode = !root.readingMode

        				if (root.readingMode)
            					enableReading.running = true
        				else
            					disableReading.running = true
    				}
			}

        }

        Item {
            id: detailSection

            anchors {
                top: parent.top
                left: parent.left
                right: parent.right

                topMargin: 300
                leftMargin: 20
                rightMargin: 20
            }

            height: 320

            // Overlay the lower Controls area instead of removing it.
            // This preserves the normal Controls layout underneath.
            z: 20

            visible: root.activeSection === "controls" && root.activeDetail !== ""
            opacity: visible ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }

            Rectangle {
                id: detailBackground

                anchors.fill: parent

                color: Theme.background
            }

            Rectangle {
                id: detailHeader

                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }

                height: 48
                color: "transparent"

                Rectangle {
                    width: 34
                    height: 34
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    radius: 10
                    color: Theme.surface
                    border.width: 1
                    border.color: Theme.forest

                    Text {
                        anchors.centerIn: parent
                        text: "󰅁"
                        color: Theme.cream
                        font.family: "JetBrainsMono Nerd Font Mono"
                        font.pixelSize: 17
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.closeDetail()
                    }
                }

                Text {
                    anchors {
                        left: parent.left
                        leftMargin: 46
                        verticalCenter: parent.verticalCenter
                    }

                    text: root.activeDetail === "wifi"
                        ? "Wi-Fi networks"
                        : "Bluetooth devices"

                    color: Theme.cream
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 15
                    font.weight: Font.Bold
                }

                Rectangle {
                    id: scanButton

                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }

                    width: 80
                    height: 34
                    radius: 10
                    color: Theme.surfaceHover
                    border.width: 1
                    border.color: Theme.forest

                    Text {
                        anchors.centerIn: parent
                        text: root.activeDetail === "wifi"
                            ? "󰑐  Scan"
                            : (root.bluetoothScanning ? "󰑐  Scan..." : "󰑐  Scan")

                        color: Theme.leaf
                        font.family: "JetBrainsMono Nerd Font Mono"
                        font.pixelSize: 10
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            if (root.activeDetail === "wifi") {
                                root.refreshWifiNetworks()
                            } else {
                                root.startBluetoothScan()
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: radioBar

                anchors {
                    top: detailHeader.bottom
                    left: parent.left
                    right: parent.right
                }

                height: 42
                radius: 12
                color: Theme.surface
                border.width: 1
                border.color: root.activeDetail === "wifi"
                    ? (root.wifiEnabled ? Theme.green : Theme.forest)
                    : (root.bluetoothEnabled ? Theme.leaf : Theme.forest)

                Text {
                    anchors {
                        left: parent.left
                        leftMargin: 13
                        verticalCenter: parent.verticalCenter
                    }

                    text: root.activeDetail === "wifi" ? "󰖩" : "󰂯"
                    color: root.activeDetail === "wifi"
                        ? Theme.green
                        : Theme.leaf

                    font.family: "JetBrainsMono Nerd Font Mono"
                    font.pixelSize: 17
                }

                Text {
                    anchors {
                        left: parent.left
                        leftMargin: 42
                        verticalCenter: parent.verticalCenter
                    }

                    text: root.activeDetail === "wifi"
                        ? (root.wifiEnabled ? "Wi-Fi enabled" : "Wi-Fi off")
                        : (root.bluetoothEnabled
                            ? "Bluetooth enabled"
                            : "Bluetooth off")

                    color: Theme.cream
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                }

                Rectangle {
                    anchors {
                        right: parent.right
                        rightMargin: 12
                        verticalCenter: parent.verticalCenter
                    }

                    width: 58
                    height: 28
                    radius: 9
                    color: Theme.background
                    border.width: 1
                    border.color: Theme.forest

                    Text {
                        anchors.centerIn: parent

                        text: (
                            (root.activeDetail === "wifi" && root.wifiEnabled)
                            || (root.activeDetail === "bluetooth"
                                && root.bluetoothEnabled)
                        ) ? "On" : "Off"

                        color: (
                            (root.activeDetail === "wifi" && root.wifiEnabled)
                            || (root.activeDetail === "bluetooth"
                                && root.bluetoothEnabled)
                        ) ? Theme.green : Theme.muted

                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 10
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            if (root.activeDetail === "wifi") {
                                if (root.wifiEnabled)
                                    disableWifi.running = true
                                else
                                    enableWifi.running = true
                            } else {
                                if (root.bluetoothEnabled)
                                    blockBluetooth.running = true
                                else
                                    unblockBluetooth.running = true
                            }

                            Qt.callLater(root.refreshSystemState)
                        }
                    }
                }
            }

            Text {
                id: detailMessage

                anchors {
                    top: radioBar.bottom
                    left: parent.left
                    right: parent.right
                    topMargin: 8
                }

                height: 18

                text: root.activeDetail === "wifi"
                    ? (root.wifiScanning
                        ? "Scanning networks..."
                        : root.wifiMessage)
                    : (root.bluetoothScanning
                        ? "Scanning devices..."
                        : root.bluetoothMessage)

                color: Theme.muted
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 10
                elide: Text.ElideRight
            }

            ListView {
                id: deviceList

                anchors {
                    top: detailMessage.bottom
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom

                    topMargin: 8
                }

                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }
                spacing: 8
                model: root.activeDetail === "wifi"
                    ? root.wifiNetworks
                    : root.bluetoothDevices

                delegate: Rectangle {
                    required property var modelData

                    width: deviceList.width
                    height: 58
                    radius: 12

                    color: (
                        root.activeDetail === "wifi"
                        ? modelData.active
                        : modelData.connected
                    )
                        ? Theme.surfaceHover
                        : Theme.surface

                    border.width: 1
                    border.color: (
                        root.activeDetail === "wifi"
                        ? modelData.active
                        : modelData.connected
                    )
                        ? Theme.green
                        : Theme.forest

                    Row {
                        anchors {
                            fill: parent
                            leftMargin: 14
                            rightMargin: 22
                        }

                        spacing: 11

                        Text {
                            anchors.verticalCenter: parent.verticalCenter

                            text: {
                                if (root.activeDetail === "wifi") {
                                    if (modelData.signal >= 75) return "󰤨"
                                    if (modelData.signal >= 50) return "󰤥"
                                    if (modelData.signal >= 25) return "󰤢"
                                    return "󰤟"
                                }

                                return modelData.connected ? "󰂱" : "󰂯"
                            }

                            color: root.activeDetail === "wifi"
                                ? (modelData.connected
                                    ? Theme.green
                                    : Theme.leaf)
                                : Theme.leaf

                            font.family: "JetBrainsMono Nerd Font Mono"
                            font.pixelSize: 19
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 111
                            spacing: 3

                            Text {
                                width: parent.width

                                text: root.activeDetail === "wifi"
                                    ? modelData.ssid
                                    : modelData.name

                                color: Theme.cream
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                elide: Text.ElideRight
                            }

                            Text {
                                width: parent.width

                                text: {
                                    if (root.activeDetail === "wifi") {
                                        if (modelData.active)
                                            return "Connected"

                                        return modelData.signal
                                            + "% · "
                                            + (modelData.secured
                                                ? "Secured"
                                                : "Open")
                                    }

                                    return modelData.address
                                }

                                color: Theme.muted
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 9
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle {
                            id: connectButton

                            width: 70
                            height: 32
			    radius: 9
                            anchors.verticalCenter: parent.verticalCenter

                            color: (
                                root.activeDetail === "wifi"
                                    ? modelData.active
                                    : modelData.connected
                            )
                                ? Theme.surfaceHover
                                : Theme.green

                            border.width: 1
                            border.color: Theme.green

                            Text {
                                anchors.centerIn: parent
                                text: (
                                    root.activeDetail === "wifi"
                                        ? modelData.active
                                        : modelData.connected
                                ) ? "Connected" : "Connect"

                                color: (
                                    root.activeDetail === "wifi"
                                        ? modelData.active
                                        : modelData.connected
                                ) ? Theme.green : Theme.background

                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 9
                                font.weight: Font.Bold
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    if (root.activeDetail === "wifi") {
                                        if (modelData.active)
                                            return

                                        if (modelData.secured)
                                            root.askWifiPassword(modelData.ssid)
                                        else
                                            root.connectOpenWifi(modelData.ssid)
                                    } else {
                                        root.bluetoothMessage =
                                            "Connecting to " + modelData.name

                                        connectBluetooth.address =
                                            modelData.address
                                        connectBluetooth.running = true
                                    }

                                    mouse.accepted = true
                                }
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.NoButton
                    }
                }
            }

            Rectangle {
                id: wifiPasswordDialog

                visible: root.wifiPasswordPromptVisible
                anchors.centerIn: parent
                width: Math.min(parent.width - 24, 350)
                height: 190
                radius: 16
                color: Theme.background
                border.width: 1
                border.color: Theme.green
                z: 100

                Column {
                    anchors {
                        fill: parent
                        margins: 18
                    }
                    spacing: 10

                    Text {
                        text: "Wi-Fi password"
                        color: Theme.cream
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 14
                        font.weight: Font.Bold
                    }

                    Text {
                        width: parent.width
                        text: "Password for “" + root.pendingWifiSsid + "”"
                        color: Theme.muted
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 9
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        width: parent.width
                        height: 38
                        radius: 10
                        color: Theme.surface
                        border.width: 1
                        border.color: wifiPasswordField.activeFocus
                            ? Theme.green
                            : Theme.forest

                        TextInput {
                            id: wifiPasswordField

                            focus: root.wifiPasswordPromptVisible
                            activeFocusOnTab: true

                            anchors {
                                fill: parent
                                leftMargin: 12
                                rightMargin: 12
                            }

                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.cream
                            selectionColor: Theme.green
                            selectedTextColor: Theme.background
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 11
                            echoMode: TextInput.Password
                            clip: true

                            Keys.onReturnPressed: root.submitWifiPassword()
                            Keys.onEnterPressed: root.submitWifiPassword()
                            Keys.onEscapePressed: {
                                root.wifiPasswordPromptVisible = false
                                root.pendingWifiSsid = ""
                            }
                        }
                    }

                    Row {
                        width: parent.width
                        height: 36
                        spacing: 8

                        Rectangle {
                            width: (parent.width - 8) / 2
                            height: 36
                            radius: 10
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.forest

                            Text {
                                anchors.centerIn: parent
                                text: "Cancel"
                                color: Theme.muted
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 10
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.wifiPasswordPromptVisible = false
                                    root.pendingWifiSsid = ""
                                    wifiPasswordField.text = ""
                                }
                            }
                        }

                        Rectangle {
                            width: (parent.width - 8) / 2
                            height: 36
                            radius: 10
                            color: Theme.green

                            Text {
                                anchors.centerIn: parent
                                text: "Connect"
                                color: Theme.background
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 10
                                font.weight: Font.Bold
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.submitWifiPassword()
                            }
                        }
                    }
                }
            }
        }

    }
}
}
}
