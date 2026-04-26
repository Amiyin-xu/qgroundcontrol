import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls

ToolIndicatorPage {
    id: root

    property real _toolButtonHeight: ScreenTools.defaultFontPixelHeight * 3
    property var _activeVehicle: QGroundControl.multiVehicleManager.activeVehicle       //这两行用于避障功能↓↓↓
    readonly property bool _obstacleAvoidanceEnabled: _activeVehicle && _activeVehicle.objectAvoidance && _activeVehicle.objectAvoidance.minDistance > 0

    contentComponent: Component {
        GridLayout {
            columns: 2
            columnSpacing: ScreenTools.defaultFontPixelWidth
            rowSpacing: columnSpacing

            SubMenuButton {
                implicitHeight: root._toolButtonHeight
                Layout.fillWidth: true
                text: qsTr("返回主页")
                imageResource: "/res/FlyingPaperPlane.svg"
                onClicked: {
                    if (mainWindow.allowViewSwitch()) {
                        mainWindow.closeIndicatorDrawer()
                        mainWindow.showFlyView()
                    }
                }
            }

            SubMenuButton {
                implicitHeight: root._toolButtonHeight
                Layout.fillWidth: true
                text: qsTr("航点设置")
                imageResource: "/qmlimages/Plan.svg"
                onClicked: {
                    if (mainWindow.allowViewSwitch()) {
                        mainWindow.closeIndicatorDrawer()
                        mainWindow.showPlanView()
                    }
                }
            }

            // --- 新增：避障控制按键 ---
            SubMenuButton {
                implicitHeight: root._toolButtonHeight
                Layout.fillWidth: true
                text: qsTr("避障：") + (root._obstacleAvoidanceEnabled ? qsTr("开") : qsTr("关"))
                imageResource: "/res/waves.svg" 
                onClicked: {
                    if (mainWindow.allowViewSwitch()) {
                        mainWindow.closeIndicatorDrawer()

                        //发送mavlink消息给无人机
                        if (root._activeVehicle) {
                            const targetState = root._obstacleAvoidanceEnabled ? 0 : 1
                            
                            // 31000：用于切换避障功能的自定义命令ID
                            // 这里发送compId=0会被当成MAV_COMP_ID_ALL，QGC 明确不支持用它发该命令，改用1（autopilot component）
                            root._activeVehicle.sendCommand(1, 31000, true, targetState, 0, 0, 0, 0, 0, 0)
                        } else {
                            console.log("未找到 activeVehicle，无法发送避障控制指令")
                        }
                    }
                }
            }

            // --- 新增：高度设置按键 ---
            SubMenuButton {
                implicitHeight: root._toolButtonHeight
                Layout.fillWidth: true
                text: "高度设置"
                imageResource: "/res/chevron-up.svg" 
                onClicked: {
                    if (mainWindow.allowViewSwitch()) {
                        mainWindow.closeIndicatorDrawer()
                        if (globals.guidedControllerFlyView) {
                            globals.guidedControllerFlyView.confirmAction(globals.guidedControllerFlyView.actionChangeAlt)
                        } else {
                            console.log("未找到 guidedControllerFlyView")
                        }
                    }
                }
            }

            // --- 新增：一键返航按键 ---
            SubMenuButton {
                implicitHeight: root._toolButtonHeight
                Layout.fillWidth: true
                text: qsTr("一键返航")
                imageResource: "/res/rtl.svg"
                visible: QGroundControl.corePlugin.showAdvancedUI
                onClicked: {
                    if (mainWindow.allowViewSwitch()) {
                        mainWindow.closeIndicatorDrawer()
                        mainWindow.showMyCustomActionWindow = true          //MainWindow.qml中的声明
                    }
                }
            }

            // --- 新增：自动飞行按键 ---
            SubMenuButton {
                implicitHeight: root._toolButtonHeight
                Layout.fillWidth: true
                text: qsTr("自动飞行")
                imageResource: "/qmlimages/TelemRSSI.svg"
                visible: QGroundControl.corePlugin.showAdvancedUI
                onClicked: {
                    if (mainWindow.allowViewSwitch()) {
                        mainWindow.closeIndicatorDrawer()
                        mainWindow.showAnalyzeTool()
                    }
                }
            }

            SubMenuButton {
                implicitHeight: root._toolButtonHeight
                Layout.fillWidth: true
                text: qsTr("分析报告")
                imageResource: "/qmlimages/Analyze.svg"
                visible: QGroundControl.corePlugin.showAdvancedUI
                onClicked: {
                    if (mainWindow.allowViewSwitch()) {
                        mainWindow.closeIndicatorDrawer()
                        mainWindow.showAnalyzeTool()
                    }
                }
            }

            SubMenuButton {
                id: setupButton
                implicitHeight: root._toolButtonHeight
                Layout.fillWidth: true
                text: qsTr("飞机配置")
                imageResource: "/res/GearWithPaperPlane.svg"
                onClicked: {
                    if (mainWindow.allowViewSwitch()) {
                        mainWindow.closeIndicatorDrawer()
                        mainWindow.showVehicleConfig()
                    }
                }
            }

            SubMenuButton {
                id: settingsButton
                implicitHeight: root._toolButtonHeight
                Layout.fillWidth: true
                text: qsTr("设置")
                imageResource: "/res/gear-white.svg"
                visible: !QGroundControl.corePlugin.options.combineSettingsAndSetup
                onClicked: {
                    if (mainWindow.allowViewSwitch()) {
                        mainWindow.closeIndicatorDrawer()
                        mainWindow.showSettingsTool()
                    }
                }
            }

            SubMenuButton {
                id: closeButton
                implicitHeight: root._toolButtonHeight
                Layout.fillWidth: true
                text: qsTr("退出程序")
                imageResource: "/res/OpenDoor.svg"
                onClicked: {
                    if (mainWindow.allowViewSwitch()) {
                        mainWindow.finishCloseProcess()
                    }
                }
            }

            ColumnLayout {
                id: versionColumnLayout
                Layout.fillWidth: true
                Layout.columnSpan: 2
                spacing: 0

                QGCLabel {
                    id: versionLabel
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("%1 Version").arg(QGroundControl.appName)
                    font.pointSize: ScreenTools.smallFontPointSize
                    wrapMode: QGCLabel.WordWrap
                }

                QGCLabel {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: QGroundControl.qgcVersion
                    font.pointSize: ScreenTools.smallFontPointSize
                    wrapMode: QGCLabel.WrapAnywhere
                }

                QGCLabel {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: QGroundControl.qgcAppDate
                    font.pointSize: ScreenTools.smallFontPointSize
                    wrapMode: QGCLabel.WrapAnywhere
                    visible: QGroundControl.qgcDailyBuild

                    QGCMouseArea {
                        anchors.topMargin: -(parent.y - versionLabel.y)
                        anchors.fill: parent

                        onClicked: (mouse) => {
                            if (mouse.modifiers & Qt.ControlModifier) {
                                QGroundControl.corePlugin.showTouchAreas = !QGroundControl.corePlugin.showTouchAreas
                                showTouchAreasNotification.open()
                            } else if (ScreenTools.isMobile || mouse.modifiers & Qt.ShiftModifier) {
                                mainWindow.closeIndicatorDrawer()
                                if (!QGroundControl.corePlugin.showAdvancedUI) {
                                    advancedModeOnConfirmation.open()
                                } else {
                                    advancedModeOffConfirmation.open()
                                }
                            }
                        }

                        // This allows you to change this on mobile
                        onPressAndHold: {
                            QGroundControl.corePlugin.showTouchAreas = !QGroundControl.corePlugin.showTouchAreas
                            showTouchAreasNotification.open()
                        }
                    }
                }
            }
        }
    }
}
