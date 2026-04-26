import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import QtPositioning    //坐标

import QtLocation
import QtPositioning
import QtQuick.Window
import QtQml.Models

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlyView
import QGroundControl.FlightMap

// To implement a custom overlay copy this code to your own control in your custom code source. Then override the
// FlyViewCustomLayer.qml resource with your own qml. See the custom example and documentation for details.
Item {
    id: _root

    property var parentToolInsets               // These insets tell you what screen real estate is available for positioning the controls in your overlay
    property var totalToolInsets:   _toolInsets // These are the insets for your custom overlay additions
    property var mapControl

    // since this file is a placeholder for the custom layer in a standard build, we will just pass through the parent insets
    QGCToolInsets {
        id:                     _toolInsets
        leftEdgeTopInset:       parentToolInsets.leftEdgeTopInset
        leftEdgeCenterInset:    parentToolInsets.leftEdgeCenterInset
        leftEdgeBottomInset:    parentToolInsets.leftEdgeBottomInset
        rightEdgeTopInset:      parentToolInsets.rightEdgeTopInset
        rightEdgeCenterInset:   parentToolInsets.rightEdgeCenterInset
        rightEdgeBottomInset:   parentToolInsets.rightEdgeBottomInset
        topEdgeLeftInset:       parentToolInsets.topEdgeLeftInset
        topEdgeCenterInset:     parentToolInsets.topEdgeCenterInset
        topEdgeRightInset:      parentToolInsets.topEdgeRightInset
        bottomEdgeLeftInset:    parentToolInsets.bottomEdgeLeftInset
        bottomEdgeCenterInset:  parentToolInsets.bottomEdgeCenterInset
        bottomEdgeRightInset:   parentToolInsets.bottomEdgeRightInset
    }

    // 窗口主体：居中显示，背景半透明深色
    Rectangle {
        id: customWindow
        width:  350
        height: 180
        color:  qgcPal.window
        border.color: qgcPal.windowShade
        radius: 5
        opacity:      0.95                                                  // 微透明效果

        anchors.bottom:         parent.bottom                               // 底部对齐父容器底部
        anchors.horizontalCenter: parent.horizontalCenter                   // 水平方向居中
        anchors.bottomMargin:   100                                         // 留出边距
        
        // 只有当全局开关打开时才显示
        visible: mainWindow.showMyCustomActionWindow

        //初始化：当窗口可见性发生变化时触发
        onVisibleChanged: {
            if (visible) {
                // 当窗口被打开时，清空文本框，提示用户点击
                coordInput.text = "" 
                coordInput.placeholderText = "请在地图上点击选择坐标"
            }
        }

        // 关闭链接
        QGCButton {
            id: closeButton
            text: "X"
            width:  ScreenTools.defaultFontPixelHeight * 1.5
            height: width
            
            // --- 修复居中的核心代码 ---
            padding: 0
            contentItem: QGCLabel {
                text:               closeButton.text
                font.pointSize:     ScreenTools.defaultFontPointSize
                color:              qgcPal.buttonText
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment:   Text.AlignVCenter
                anchors.fill:       parent
            }
            // -----------------------

            anchors.top:    parent.top
            anchors.right:  parent.right
            anchors.margins: ScreenTools.defaultFontPixelWidth

            onClicked: mainWindow.showMyCustomActionWindow = false

            background: Rectangle {
                color: closeButton.pressed ? qgcPal.buttonHighlight : "transparent"
                radius: width / 2
            }
        }

        ColumnLayout {
            // 让内容在矩形内留出边距
            anchors.fill:    parent
            anchors.margins: ScreenTools.defaultFontPixelWidth * 1.5
            spacing:         ScreenTools.defaultFontPixelHeight * 0.8

            // 标题
            QGCLabel {
                text:           "任务坐标设置"
                font.pointSize: ScreenTools.mediumFontPointSize
                font.bold:      true
                Layout.alignment: Qt.AlignHCenter
            }

            // --- [外观修改点 3: 文本框] ---
            QGCTextField {
                id: coordInput
                Layout.fillWidth: true
                placeholderText:  "请在地图上点击选择坐标"
                
                Connections {
                    target: mainWindow
                    function onLastMapClickCoordChanged() {
                        // 当地图被点击，全局变量更新时，执行以下转换
                        var lat = mainWindow.lastMapClickCoord.latitude.toFixed(6) // 保留6位小数
                        var lon = mainWindow.lastMapClickCoord.longitude.toFixed(6)
                        coordInput.text = `经度：${lon}, 纬度：${lat}`
                    }
                }
            }

            // 按钮组
            RowLayout {
                Layout.fillWidth: true
                spacing:          ScreenTools.defaultFontPixelWidth

                QGCButton {
                    text: "设为家点"
                    Layout.fillWidth: true
                    onClicked: {
                        var coord = getCoordinate();
                        if (coord) {
                            globals.guidedControllerFlyView.confirmAction(globals.guidedControllerFlyView.actionSetHome, coord);
                        }
                    }
                }

                QGCButton {
                    text: "设为原点"
                    Layout.fillWidth: true
                    onClicked: {
                        var coord = getCoordinate();
                        if (coord) {
                            globals.guidedControllerFlyView.confirmAction(globals.guidedControllerFlyView.actionSetEstimatorOrigin, coord);
                        }
                    }
                }

                QGCButton {
                    text:               "一键返航"
                    Layout.fillWidth:   true
                    // 只有当有激活的无人机时才启用该按钮
                    enabled:            globals.activeVehicle !== null 
                    
                    onClicked: {
                        if (globals.activeVehicle) {
                            // 1. 调用 QGC 内部的返航动作指令
                            // 参数1: 动作类型为 actionReturntoLaunch
                            // 参数2: 返航动作不需要指定新的坐标，所以传 undefined 或 null
                            globals.guidedControllerFlyView.confirmAction(
                                globals.guidedControllerFlyView.actionReturntoLaunch, 
                                undefined
                            )
                            
                            // 2. 执行完动作后建议关闭自定义窗口
                            mainWindow.showMyCustomActionWindow = false
                        }
                    }
                }
            }
        }
    }

    // 辅助函数：将字符串转换为坐标对象
    function getCoordinate() {
        var parts = coordInput.text.split(",");
        if (parts.length === 2) {
            var lat = parseFloat(parts[0].trim());
            var lon = parseFloat(parts[1].trim());
            return QtPositioning.coordinate(lat, lon);
        }
        return null;
    }
}
