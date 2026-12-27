// Enteup - SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick 2.6
import Sailfish.Silica 1.0

// The four main places, at the bottom of each: Photos, Albums, Search, Backup
Rectangle {
    id: bar
    property var app
    property int current: 0

    height: visible ? Theme.itemSizeLarge : 0
    color: Theme.rgba(Theme.highlightDimmerColor, 0.92)

    Row {
        anchors.fill: parent
        Repeater {
            model: [{ icon: "icon-m-image", text: qsTr("Photos") },
                    { icon: "icon-m-folder", text: qsTr("Albums") },
                    { icon: "icon-m-search", text: qsTr("Search") },
                    { icon: "icon-m-cloud-upload", text: qsTr("Backup") }]
            delegate: BackgroundItem {
                id: item
                width: bar.width / 4
                height: bar.height
                readonly property bool here: bar.current === index
                onClicked: if (!here) bar.app.goTab(index)
                Column {
                    anchors.centerIn: parent
                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Theme.iconSizeSmallPlus
                        height: width
                        source: "image://theme/" + modelData.icon
                        color: item.here || item.highlighted ? Theme.highlightColor
                                                             : Theme.primaryColor
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.pixelSize: Theme.fontSizeTiny
                        color: item.here || item.highlighted ? Theme.highlightColor
                                                             : Theme.primaryColor
                        text: modelData.text
                    }
                }
            }
        }
    }
}
