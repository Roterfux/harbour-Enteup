// Enteup - SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick 2.6
import Sailfish.Silica 1.0

// The account's albums (hidden ones left out), newest photo first
Page {
    id: page
    property var app
    allowedOrientations: Orientation.All
    property bool loaded: false
    property string notice: ""
    readonly property int tabIndex: 1

    function openFavorites() {
        app.call("cloud_favorites", [], function (found) {
            if (!found.id) { page.notice = qsTr("No favorites yet: tap the heart on a photo"); return }
            pageStack.push(Qt.resolvedUrl("CloudPage.qml"),
                           { app: page.app, albumId: found.id, albumType: "favorites",
                             title: qsTr("Favorites") })
        })
    }

    function load() {
        app.call("cloud_albums", [], function (found) {
            albumModel.clear()
            for (var i = 0; i < found.length; ++i) albumModel.append(found[i])
            page.loaded = true
        })
    }

    Component.onCompleted: load()
    Connections {
        target: page.app
        onCloudSynced: page.load()
        onPhotosRemoved: page.load()
    }

    ListModel { id: albumModel }

    SilicaListView {
        id: view
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: navBar.top }
        clip: navBar.visible
        model: albumModel
        PullDownMenu {
            busy: app.cloud.syncing
            MenuItem {
                enabled: !app.cloud.syncing
                text: qsTr("Update")
                onClicked: app.cloudSync()
            }
        }
        header: Column {
            width: view.width
            PageHeader {
                title: qsTr("Albums")
                description: page.loaded ? qsTr("%n album(s)", "", view.count) : ""
            }
            // sessions from before 0.6.0 did not keep the key for shared albums
            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                visible: (app.cloud.locked || 0) > 0
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.highlightColor
                text: qsTr("%n album(s) shared with you cannot be opened yet: sign out and in "
                           + "again once (Backup, pull-down menu).", "", app.cloud.locked || 0)
            }
            Row {
                Repeater {
                    model: [{ icon: "icon-m-favorite", text: qsTr("Favorites") },
                            { icon: "icon-m-delete", text: qsTr("Trash") }]
                    delegate: BackgroundItem {
                        id: shortcut
                        width: view.width / 2
                        onClicked: {
                            if (index === 0) page.openFavorites()
                            else pageStack.push(Qt.resolvedUrl("CloudPage.qml"),
                                                { app: page.app, mode: "trash" })
                        }
                        Row {
                            anchors.centerIn: parent
                            spacing: Theme.paddingMedium
                            Icon {
                                source: "image://theme/" + modelData.icon
                                color: shortcut.highlighted ? Theme.highlightColor
                                                            : Theme.primaryColor
                            }
                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                color: shortcut.highlighted ? Theme.highlightColor
                                                            : Theme.primaryColor
                                text: modelData.text
                            }
                        }
                    }
                }
            }
            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                visible: text !== ""
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.highlightColor
                text: page.notice
            }
        }

        section.property: "section"
        section.delegate: SectionHeader {
            text: section === "shared" ? qsTr("Shared with you") : qsTr("Your albums")
        }

        delegate: ListItem {
            id: row
            contentHeight: Theme.itemSizeExtraLarge
            onClicked: pageStack.push(Qt.resolvedUrl("CloudPage.qml"),
                                      { app: page.app, albumId: model.id, title: model.name,
                                        shared: model.owner !== "", albumType: model.type })

            CloudThumb {
                id: cover
                app: page.app
                x: Theme.horizontalPageMargin
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.itemSizeExtraLarge - 2 * Theme.paddingSmall
                height: width
                fileId: model.cover
                enabled: false              // the row opens the album, not the photo
                visible: model.cover > 0
            }
            Column {
                anchors { left: cover.right; leftMargin: Theme.paddingLarge
                          right: parent.right; rightMargin: Theme.horizontalPageMargin
                          verticalCenter: parent.verticalCenter }
                Label {
                    width: parent.width
                    truncationMode: TruncationMode.Fade
                    color: row.highlighted ? Theme.highlightColor : Theme.primaryColor
                    text: model.name
                }
                Label {
                    width: parent.width
                    truncationMode: TruncationMode.Fade
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: Theme.secondaryColor
                    text: (model.owner !== "" ? qsTr("from %1").arg(model.owner) + " · " : "")
                          + qsTr("%n photo(s)", "", model.count)
                          + (model.archived ? " · " + qsTr("archived") : "")
                          + (model.newest > 0 ? " · " + Qt.formatDate(new Date(model.newest * 1000),
                                                                     "MMM yyyy") : "")
                }
            }
        }

        BusyIndicator {
            anchors.centerIn: parent
            size: BusyIndicatorSize.Large
            running: !page.loaded
        }
        ViewPlaceholder {
            enabled: page.loaded && view.count === 0
            text: qsTr("No albums")
        }
        VerticalScrollDecorator { }
    }
    NavBar {
        id: navBar
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        visible: page.app.st.signedIn
        current: page.tabIndex
        app: page.app
    }
}
