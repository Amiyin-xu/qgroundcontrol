import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlightMap
import QGroundControl.FlyView

Item {
    property real   _margin:              ScreenTools.defaultFontPixelWidth / 2
    property real   _widgetHeight:        ScreenTools.defaultFontPixelHeight * 2.5
    property var    _guidedController:    globals.guidedControllerFlyView
    property var    _activeVehicleColor:  "green"
    property var    _activeVehicle:       QGroundControl.multiVehicleManager.activeVehicle
    property var    selectedVehicles:     QGroundControl.multiVehicleManager.selectedVehicles

    implicitHeight: vehicleList.contentHeight

    // 我添加的
    function flightModeToChinese(mode) {
        if (!mode) return ""
        var lowerMode = mode.toLowerCase()
        if (lowerMode === "hold" || lowerMode === "loiter") return qsTr("悬停")
        if (lowerMode === "mission" || lowerMode === "auto") return qsTr("自动")
        if (lowerMode === "rtl" || lowerMode === "return") return qsTr("返航")
        if (lowerMode === "takeoff") return qsTr("起飞")
        if (lowerMode === "land") return qsTr("降落")
        return mode
    }
    //我添加的

    function armedStatusToChinese(armed) {
        return armed ? qsTr("已解锁") : qsTr("未解锁")
    }

    function armAvailable() {
        for (var i = 0; i < selectedVehicles.count; i++) {
            var vehicle = selectedVehicles.get(i)
            if (vehicle.armed === false) {
                return true
            }
        }
        return false
    }


    function disarmAvailable() {
        for (var i = 0; i < selectedVehicles.count; i++) {
            var vehicle = selectedVehicles.get(i)
            if (vehicle.armed === true) {
                return true
            }
        }
        return false
    }

    function startAvailable() {
        for (var i = 0; i < selectedVehicles.count; i++) {
            var vehicle = selectedVehicles.get(i)
            if (vehicle.armed === true && vehicle.flightMode !== vehicle.missionFlightMode){
                return true
            }
        }
        return false
    }

    function pauseAvailable() {
        for (var i = 0; i < selectedVehicles.count; i++) {
            var vehicle = selectedVehicles.get(i)
            if (vehicle.armed === true && vehicle.pauseVehicleSupported) {
                return true
            }
        }
        return false
    }

    function selectVehicle(vehicleId) {
        QGroundControl.multiVehicleManager.selectVehicle(vehicleId)
    }

    function deselectVehicle(vehicleId) {
        QGroundControl.multiVehicleManager.deselectVehicle(vehicleId)
    }

    function toggleSelect(vehicleId) {
        if (!vehicleSelected(vehicleId)) {
            selectVehicle(vehicleId)
        } else {
            deselectVehicle(vehicleId)
        }
    }

    function selectAll() {
        var vehicles = QGroundControl.multiVehicleManager.vehicles
        for (var i = 0; i < vehicles.count; i++) {
            var vehicle = vehicles.get(i)
            var vehicleId = vehicle.id
            if (!vehicleSelected(vehicleId)) {
                selectVehicle(vehicleId)
            }
        }
    }

    function deselectAll() {
        QGroundControl.multiVehicleManager.deselectAllVehicles()
    }

    function vehicleSelected(vehicleId) {
        for (var i = 0; i < selectedVehicles.count; i++ ) {
            var currentId = selectedVehicles.get(i).id
            if (vehicleId === currentId) {
                return true
            }
        }
        return false
    }

    QGCListView {
        id:                 vehicleList
        anchors.left:       parent.left
        anchors.right:      parent.right
        anchors.top:        parent.top
        anchors.bottom:     parent.bottom
        spacing:            ScreenTools.defaultFontPixelWidth * 0.75 // _layoutMargin
        orientation:        ListView.Vertical
        model:              QGroundControl.multiVehicleManager.vehicles
        cacheBuffer:        _cacheBuffer < 0 ? 0 : _cacheBuffer
        clip:               true

        property real _cacheBuffer:     height * 2

        delegate: Rectangle {
            width:          vehicleList.width
            height:         innerColumn.height + _margin * 2
            color:          QGroundControl.multiVehicleManager.activeVehicle == _vehicle ? _activeVehicleColor : qgcPal.button
            radius:         _margin
            border.width:   _vehicle && vehicleSelected(_vehicle.id) ? 2 : 0
            border.color:   qgcPal.text

            property var    _vehicle:   object

            QGCMouseArea {
                anchors.fill:       parent
                onClicked:          toggleSelect(_vehicle.id)
            }

            Column {
                id:                         innerColumn
                anchors.centerIn:           parent
                spacing:                    _margin

                // 1. 顶部：指南针与飞机状态
                RowLayout {
                    anchors.horizontalCenter:   parent.horizontalCenter
                    anchors.margins:    _margin
                    spacing:            _margin

                    IntegratedCompassAttitude {
                        id: compassWidget
                        compassRadius:              _widgetHeight / 2 - attitudeSize / 2
                        compassBorder:              0
                        attitudeSize:               ScreenTools.defaultFontPixelWidth / 2
                        attitudeSpacing:            attitudeSize / 2
                        usedByMultipleVehicleList:   true
                        vehicle:                    _vehicle
                    }

                    QGCLabel {
                        Layout.alignment:     Qt.AlignHCenter
                        text:                 qsTr("飞机") + (index + 1)
                        font.pointSize:       ScreenTools.largeFontPointSize
                        color:                qgcPal.text
                    }

                    ColumnLayout {
                        spacing:              _margin / 2
                        Layout.rightMargin:   compassWidget.width / 4
                        Layout.alignment:     Qt.AlignCenter

                        QGCLabel {
                            Layout.alignment:     Qt.AlignHCenter
                            text:                 _vehicle ? qsTr("模式：") + flightModeToChinese(_vehicle.flightMode) : qsTr("模式：未知")
                            color:                qgcPal.text
                            font.pointSize:       ScreenTools.defaultFontPointSize
                        }

                        QGCLabel {
                            Layout.alignment:     Qt.AlignHCenter
                            text:                 _vehicle ? qsTr("状态：") + armedStatusToChinese(_vehicle.armed) : qsTr("状态：未知")
                            color:                qgcPal.text
                            font.pointSize:       ScreenTools.defaultFontPointSize
                        }

                        QGCLabel {
                        text: "避障功能: " + (_vehicle && _vehicle.objectAvoidance ? 
                                        (_vehicle.objectAvoidance.enabled ? "已开启" : "未开启") : 
                                        "不支持")
                        // 如果开启了避障，文字显示为绿色以作提示
                        color: (_vehicle && _vehicle.objectAvoidance && _vehicle.objectAvoidance.enabled) ? qgcPal.colorGreen : qgcPal.text
                        font.pointSize: ScreenTools.defaultFontPointSize
                        }
                    }
                }

                // 2. 中间：核心遥测数据网格
                GridLayout {
                    anchors.horizontalCenter:   parent.horizontalCenter
                    columns:                  2
                    columnSpacing:             ScreenTools.defaultFontPixelWidth * 2
                    rowSpacing:                _margin / 2

                    QGCLabel {
                        text:               _vehicle ? qsTr("高度：") + Number(_vehicle.altitudeRelative ? _vehicle.altitudeRelative.value : 0).toFixed(1) + qsTr(" m") : qsTr("高度：0.0 m")
                        color:              qgcPal.text
                        font.pointSize:     ScreenTools.defaultFontPointSize
                    }

                    QGCLabel {
                        text:               _vehicle ? qsTr("速度：") + Number(_vehicle.groundSpeed ? _vehicle.groundSpeed.value : 0).toFixed(1) + qsTr(" m/s") : qsTr("速度：0.0 m/s")
                        color:              qgcPal.text
                        font.pointSize:     ScreenTools.defaultFontPointSize
                    }

                    QGCLabel {
                        text:               _vehicle ? qsTr("纬度：") + Number(_vehicle.latitude).toFixed(6) : qsTr("纬度：0.000000")
                        color:              qgcPal.text
                        font.pointSize:     ScreenTools.defaultFontPointSize
                    }

                    QGCLabel {
                        text:               _vehicle ? qsTr("经度：") + Number(_vehicle.longitude).toFixed(6) : qsTr("经度：0.000000")
                        color:              qgcPal.text
                        font.pointSize:     ScreenTools.defaultFontPointSize
                    }
                }

                // 3. 底部：全局控制状态读取
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: _margin / 2

                    QGCLabel {
                        text:               qsTr("避障：") + (VehicleControlState.getObstacleAvoidance(_vehicle.id) ? qsTr("开") : qsTr("关"))
                        color:              qgcPal.text
                        font.pointSize:     ScreenTools.smallFontPointSize
                    }
                }
            }
        }
    }
}
