/*
 * Copyright (C) 2011-2015 Canonical Ltd.
 * Copyright (C) 2025 UBports Foundation
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License version 3 as
 * published by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 * Authors:
 * Jim Nelson <jim@yorba.org>
 * Lucas Beeler <lucas@yorba.org>
 *
 * Emanuele Sorce <emanuele.sorce@hotmail.com>
 */

import QtQuick 2.12
import Lomiri.Components 1.3
import Lomiri.Components.Popups 1.3
import Lomiri.Content 1.3
import "../components"

/*!
*/
Page {
    id: viewerWrapper

    readonly property bool isEmpty: mediaModel.count === 0

    property var initialMedia
    /*!
    */
    property alias filesModel: mediaModel.model
    /*!
    */
    property alias media: galleryPhotoViewer.media
    /*!
    */
    property alias model: galleryPhotoViewer.model
    /*!
    */
    property alias index: galleryPhotoViewer.index
    /*!
    */
    property alias currentIndexForHighlight: galleryPhotoViewer.currentIndexForHighlight

    // Read-only
    // Set to true when an image is loaded and displayed.
    //
    // NOTE: The empty-model check does perform a useful function here and should NOT be
    // removed; for whatever reason, it's possible to get here and have what would have
    // been the current item be deleted, but not be null, and what it actually points to
    // is no longer valid and will result in an immediate segfault if dereferenced.
    //
    // Since there is no current item if there are no more photo objects left in the model,
    // the check catches this before we can inadvertently follow a stale pointer.
    property bool isReady: model != null && model.count > 0 && galleryPhotoViewer.currentItem

    signal setHeaderVisibilityRequested(bool visibility)
    signal toggleHeaderVisibilityRequested()

    header: PageHeader {
        title: viewerWrapper.isEmpty ? i18n.tr("No media")
                    : viewerWrapper.media && viewerWrapper.media.fileName ? viewerWrapper.media.fileName : ""
        trailingActionBar.actions: viewerWrapper.isEmpty ? [] : defaultActions

        property list<Action> defaultActions: [
            Action {
                text: galleryPhotoViewer.currentItem && galleryPhotoViewer.currentItem.isPaused ? i18n.tr("Play") : i18n.tr("Pause")
                iconName: galleryPhotoViewer.currentItem && galleryPhotoViewer.currentItem.isPaused ? "media-playback-start" : "media-playback-pause"
                visible: galleryPhotoViewer.currentItem && galleryPhotoViewer.currentItem.isAnimated && galleryPhotoViewer.currentItem.hasMultipleFrames
                shortcut: "Space"
                onTriggered: {
                    if (galleryPhotoViewer.currentItem) {
                        galleryPhotoViewer.currentItem.togglePlayback();
                    }
                }
            },
            Action {
                text: i18n.tr("Open with another app")
                iconName: "external-link"
                onTriggered: {
                    openLocalFile(viewerWrapper.media.filePath);
                }
            },
            Action {
                text: i18n.tr("Share")
                iconName: "share"
                onTriggered: {
                    openLocalFile(viewerWrapper.media.filePath, true);
                }
            },
            Action {
                text: i18n.tr("Media Info")
                iconName: "info"
                onTriggered: {
                    var props = {
                        "model": viewerWrapper.media
                    }
                    PopupUtils.open(Qt.resolvedUrl("../ui/FileDetailsPopover.qml"), viewerWrapper, props);
                }
            }
        ]

        // Avoid hiding again after manually toggling the header
        onExposedChanged: headerTimeout.stop();

        HoverHandler {
            onHoveredChanged: {
                if (hovered) {
                    headerTimeout.stop();
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onPressed: {
                headerTimeout.stop();
                mouse.accepted = false
            }
        }
    }

    Component.onCompleted: {
        if (initialMedia) setCurrentPhoto(initialMedia);

        // Hides header after a set time upon opening the page
        if (!isEmpty) {
            headerTimeout.restart();
        }
    }

    onSetHeaderVisibilityRequested: header.exposed = visibility;
    onToggleHeaderVisibilityRequested: header.exposed = !header.exposed;

    /*!
    */
    function setCurrentIndex(index) {
        galleryPhotoViewer.setCurrentIndex(index);
    }

    /*!
    */
    function setCurrentPhoto(photo) {
        galleryPhotoViewer.setCurrentPhoto(photo);
    }

    /*!
    */
    function goBack() {
        galleryPhotoViewer.goBack();
    }

    /*!
    */
    function goForward() {
        galleryPhotoViewer.goForward();
    }

    onIsEmptyChanged: if (isEmpty) setHeaderVisibilityRequested(true);

    Rectangle{
        color: "black"
        anchors.fill: parent
    }

    Item {
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        height: noMediaIcon.height + units.gu(5) + noMediaLabel.contentHeight
        visible: opacity > 0
        opacity: viewerWrapper.isEmpty ? 1.0 : 0.0
        Behavior on opacity { LomiriNumberAnimation { duration: LomiriAnimation.FastDuration } }

        Icon {
            id: noMediaIcon

            anchors.horizontalCenter: parent.horizontalCenter
            width: units.gu(8)
            height: width
            name: "stock_image"
            color: "white"
            opacity: 0.8
        }

        Label {
            id: noMediaLabel

            anchors {
                left: parent.left
                right: parent.right
                leftMargin: units.gu(1)
                rightMargin: units.gu(1)
                top: noMediaIcon.bottom
                topMargin: units.gu(5)
            }
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: i18n.tr("No media files in current folder")
            textSize: Label.Large
            color: "white"
        }
    }

    SortFilterModel {
        id: mediaModel

        filter {
            property: "mimeType"
            pattern: /^image\//g
        }
    }

    MediaListView {
        id: galleryPhotoViewer
        objectName: "mediaListView"

        // NOTE: These properties should be treated as read-only, as setting them
        // individually can lead to bogus results.  Use setCurrentPhoto() or
        // setCurrentIndex() to initialize the view.
        property variant media: null

        model: mediaModel

        function findIndex(itemToFind) {
            for (let i = 0; i < model.count; ++i) {
                let item = model.get(i);
                if (item.filePath === itemToFind.filePath) {
                    return i;
                }
            }
            return -1;
        }

        function setCurrentPhoto(photo) {
            setCurrentIndex(galleryPhotoViewer.findIndex(photo));
        }

        function goBack() {
            galleryPhotoViewer.currentItem.reset();
            pageBack();
        }

        function goForward() {
            galleryPhotoViewer.currentItem.reset();
            pageForward();
        }

        anchors.fill: parent

        onCurrentIndexChanged: {
            if (model) media = model.get(currentIndex);
        }

        delegate: SingleMediaViewer {
            id: media
            objectName: "openedMedia" + index

            mediaUrl: model.filePath
            useImageProvider: false
            dynamicImageScaling: false
            backgroundTiledImageSource: "../assets/transparency-bg.png"

            width: galleryPhotoViewer.width
            height: galleryPhotoViewer.height

            // Needed as ListView.isCurrentItem can't be used directly in a change handler
            property bool isActive: ListView.isCurrentItem
            onIsActiveChanged: if (!isActive) reset();

            onClicked: viewerWrapper.toggleHeaderVisibilityRequested();
        }

        // Don't allow flicking while the chrome is actively displaying a popup
        // menu, or the image is zoomed. When images are zoomed,
        // mouse drags should pan, not flick.
        interactive: currentItem != null &&
                     !currentItem.userInteracting  // FIXME: disable when editing ??
    }

    // Hover handling to expose the header with the mouse
    Item {
        height: units.gu(1)
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }

        HoverHandler {
            onHoveredChanged: {
                if (hovered) {
                    viewerWrapper.setHeaderVisibilityRequested(true);
                }
            }
        }
    }

    Timer {
        id: headerTimeout

        interval: 1500
        onTriggered: viewerWrapper.setHeaderVisibilityRequested(false);
    }
}
