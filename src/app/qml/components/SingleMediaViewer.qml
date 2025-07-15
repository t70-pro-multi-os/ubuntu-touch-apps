/*
 * Copyright 2014-2015 Canonical Ltd.
 * Copyright (C) 2025 UBports Foundation
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; version 3.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.12
import Lomiri.Components 1.3

Item {
    id: viewer

    readonly property bool pinchInProgress: zoomPinchArea.pinch.active
    readonly property bool isAnimated: mediaUrl.toString().indexOf(".gif") !== -1
    readonly property bool isPaused: isAnimated && imageLoader.item && imageLoader.item.paused
    readonly property bool userInteracting: pinchInProgress || !fullyUnzoomed
    readonly property bool fullyZoomed: zoomPinchArea.currentZoom == zoomPinchArea.maximumZoom
    readonly property bool fullyUnzoomed: zoomPinchArea.currentZoom == 1
    readonly property bool imageReady: image && image.status == Image.Ready
    readonly property alias image: imageLoader.item
    readonly property alias imageWidth: internal.imageWidth
    readonly property alias imageHeight: internal.imageHeight
    readonly property real aspectRatio: imageWidth / imageHeight
    readonly property alias thumbSize: internal.thumbSize

    property url mediaUrl
    property alias maximumZoom: zoomPinchArea.maximumZoom

    signal clicked()

    onWidthChanged: {
        // Only change thumbSize if width increases more than 5%
        // that way we do not reload image for small resizes
        if (width > internal.thumbSize.width) {
            internal.thumbSize = Qt.size(width * 1.05, height * 1.05);
        }
    }

    onHeightChanged: {
        // Only change thumbSize if height increases more than 5%
        // that way we do not reload image for small resizes
        if (height > internal.thumbSize.height) {
            internal.thumbSize = Qt.size(width * 1.05, height * 1.05);
        }
    }

    onImageReadyChanged: {
        if (imageReady) {
            internal.imageWidth = image.paintedWidth;
            internal.imageHeight = image.paintedHeight;
        }
    }

    function zoomIn(_contentWidth, _contentHeight, _centerPoint, _animated=false) {
        let _newZoom = Math.max(_contentWidth / flickable.width, _contentHeight / flickable.height);
        let _newWidth = _contentWidth;
        let _newHeight = _contentHeight;
        let _newPaintedWidth = viewer.imageWidth * _newZoom;
        let _newPaintedHeight = viewer.imageHeight * _newZoom;

        // Do not overshoot from maximum zoom
        if (_newZoom > zoomPinchArea.maximumZoom) {
            _newPaintedWidth = viewer.imageWidth * zoomPinchArea.maximumZoom;
            _newPaintedHeight = viewer.imageHeight * zoomPinchArea.maximumZoom;
        }

        // We eliminate the black bars when zoomed in and panning
        // so we limit the flickable content dimensions to the image's actual surface
        if (flickable.width >= _newPaintedWidth) {
            _newWidth = flickable.width;
        } else {
            _newWidth = _newPaintedWidth;
        }

        if (flickable.height >= _newPaintedHeight) {
            _newHeight = flickable.height;
        } else {
            _newHeight = _newPaintedHeight;
        }

        if (zoomPinchArea.currentZoom !== zoomPinchArea.maximumZoom
                || _newZoom <= zoomPinchArea.maximumZoom) {
            if (_animated) {
                flickable.animatedResizeContent(_newWidth, _newHeight, _centerPoint);
            } else {
                flickable.resizeContent(_newWidth, _newHeight, _centerPoint);
            }
        }
    }

    function zoomOut(_animate=false) {
        let _newWidth = flickable.width;
        let _newHeight = flickable.height;
        let _centerPoint = Qt.point(flickable.width / 2, flickable.height / 2);

        if (_animate) {
            flickable.animatedResizeContent(_newWidth, _newHeight, _centerPoint);
        } else {
            flickable.resizeContent(_newWidth, _newHeight, _centerPoint);
        }
    }

    function reset() {
        zoomOut(false);
    }

    function togglePlayback() {
        if (isAnimated && imageLoader.item) {
            imageLoader.item.paused = !imageLoader.item.paused;
        }
    }

    QtObject {
        id: internal

        // Original dimensions of the current image set when image is loaded
        property real imageWidth: 0
        property real imageHeight: 0

        property size thumbSize: Qt.size(viewer.width * 1.05, viewer.height * 1.05)
    }

    ActivityIndicator {
        anchors.centerIn: parent
        visible: running
        running: viewer.image && viewer.image.status != Image.Ready && viewer.image.status != Image.Error
    }

    Flickable {
        id: flickable

        anchors.fill: parent
        contentHeight: height
        contentWidth: width
        interactive: !viewer.pinchInProgress
        boundsBehavior: Flickable.StopAtBounds
        boundsMovement: Flickable.StopAtBounds

        function animatedResizeContent(_newWidth, _newHeight, _centerPoint) {
            let _newX = (_newWidth / (contentWidth / _centerPoint.x)) - (_centerPoint.x / zoomPinchArea.currentZoom);
            let _newY = (_newHeight / (contentHeight / _centerPoint.y)) - (_centerPoint.y / zoomPinchArea.currentZoom);

            contentXAnimation.to = _newX;
            contentYAnimation.to = _newY;
            contentWidthAnimation.to = _newWidth;
            contentHeightAnimation.to = _newHeight;

            resizeContentAnimation.restart();
        }

        ParallelAnimation {
            id: resizeContentAnimation

            property int duration: LomiriAnimation.FastDuration

            LomiriNumberAnimation {
                id: contentWidthAnimation

                target: flickable
                property: "contentWidth"
                duration: resizeContentAnimation.duration
            }

            LomiriNumberAnimation {
                id: contentHeightAnimation

                target: flickable
                property: "contentHeight"
                duration: resizeContentAnimation.duration
            }

            LomiriNumberAnimation {
                id: contentXAnimation

                target: flickable
                property: "contentX"
                duration: resizeContentAnimation.duration
            }

            LomiriNumberAnimation {
                id: contentYAnimation

                target: flickable
                property: "contentY"
                duration: resizeContentAnimation.duration
            }
        }

        PinchArea {
            id: zoomPinchArea

            // We get the higher value since that means that dimension is originally
            // equal to the container's dimension and can be used as basis of the zoom value
            readonly property real currentZoom: Math.max(flickable.contentWidth / flickable.width, flickable.contentHeight / flickable.height)

            property real initialWidth
            property real initialHeight
            property int maximumZoom: 10

            enabled: viewer.imageReady

            width: Math.max(flickable.contentWidth, flickable.width)
            height: Math.max(flickable.contentHeight, flickable.height)

            onPinchStarted: {
                initialWidth = flickable.contentWidth;
                initialHeight = flickable.contentHeight;
            }

            onPinchUpdated: {
                let _newWidth = initialWidth * pinch.scale;
                let _newHeight = initialHeight * pinch.scale;

                // Do not overshoot when zooming out
                if (_newWidth > flickable.width || _newHeight > flickable.height) {
                    flickable.contentX += pinch.previousCenter.x - pinch.center.x;
                    flickable.contentY += pinch.previousCenter.y - pinch.center.y;
                    viewer.zoomIn(_newWidth, _newHeight, pinch.center, false);
                } else {
                    viewer.zoomOut(false);
                }
            }

            onPinchFinished: {
                // Move its content within bounds.
                flickable.returnToBounds();
            }

            Item {
                id: media

                width: flickable.contentWidth
                height: flickable.contentHeight

                Image {
                    // Reduce width/hight so background is not visible on the border of camera photos
                    width: viewer.image ? viewer.image.paintedWidth - 1 : parent.width
                    height: viewer.image ? viewer.image.paintedHeight - 1 : parent.height
                    anchors.centerIn: imageLoader
                    visible: viewer.image && viewer.image.opacity == 1.0

                    asynchronous: true
                    cache: true
                    fillMode: Image.Tile
                    horizontalAlignment: Image.AlignLeft
                    verticalAlignment: Image.AlignTop
                    source: "../assets/transparency-bg.png"
                }

                Loader {
                    id: imageLoader

                    anchors.fill: parent
                    asynchronous: true
                    sourceComponent: viewer.isAnimated ? animatedImageComponent : imageComponent
                }

                Component {
                    id: animatedImageComponent

                    AnimatedImage {
                        id: animatedImageRenderer
                        objectName: "animatedImageRenderer"

                        source: viewer.mediaUrl
                        fillMode: Image.PreserveAspectFit
                        autoTransform: true
                        asynchronous: true
                        cache: false
                        opacity: status == Image.Ready ? 1.0 : 0.0
                        Behavior on opacity { LomiriNumberAnimation { duration: LomiriAnimation.FastDuration } }
                    }
                }

                Component {
                    id: imageComponent

                    Image {
                        id: imageRenderer
                        objectName: "imageRenderer"

                        source: viewer.mediaUrl
                        autoTransform: true
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        cache: false
                        opacity: status == Image.Ready ? 1.0 : 0.0
                        Behavior on opacity { LomiriNumberAnimation { duration: LomiriAnimation.FastDuration } }

                        sourceSize {
                            width: viewer.thumbSize.width
                            height: viewer.thumbSize.height
                        }
                    }
                }

                Image {
                    id: highResolutionImage

                    anchors.fill: parent
                    asynchronous: true
                    cache: false

                    // Display full resolution when zoomed in
                    source: !viewer.isAnimated && zoomPinchArea.currentZoom > 1 ? viewer.mediaUrl : ""

                    autoTransform: true
                    opacity: status == Image.Ready ? 1.0 : 0.0
                    visible: opacity > 0
                    fillMode: Image.PreserveAspectFit
                }

                Item {
                    id: mediaLoadingError

                    anchors.centerIn: parent
                    width: parent.width
                    height: mediaLoadingErrorIcon.height + units.gu(5) + mediaLoadingErrorLabel.contentHeight
                    visible: opacity > 0
                    opacity: viewer.image && viewer.image.status == Image.Error ? 1.0 : 0.0
                    Behavior on opacity { LomiriNumberAnimation { duration: LomiriAnimation.FastDuration } }

                    Icon {
                        id: mediaLoadingErrorIcon

                        anchors.horizontalCenter: parent.horizontalCenter
                        width: units.gu(8)
                        height: width
                        name: "stock_image"
                        color: "white"
                        opacity: 0.8
                    }

                    Label {
                        id: mediaLoadingErrorLabel

                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            top: mediaLoadingErrorIcon.bottom
                            topMargin: units.gu(5)
                        }

                        width: units.gu(30)
                        wrapMode: Text.WordWrap
                        horizontalAlignment: Text.AlignHCenter
                        text: i18n.tr("An error has occurred attempting to load media")
                        fontSize: "large"
                        color: "lightgrey"
                    }
                }

                MouseArea {
                    id: viewerMouseArea

                    readonly property real zoomStepSize: 0.1
                    property bool eventAccepted: false

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: !viewer.fullyUnzoomed && (containsPress || flickable.dragging) ? Qt.ClosedHandCursor : Qt.ArrowCursor

                    onWheel: {
                        let _newWidth = wheel.angleDelta.y / 120 * flickable.contentWidth * zoomStepSize + flickable.contentWidth;
                        let _newHeight = wheel.angleDelta.y / 120 * flickable.contentHeight * zoomStepSize + flickable.contentHeight;
                        let _centerPoint = viewerMouseArea.mapToItem(flickable, flickable.contentX + viewerMouseArea.mouseX, flickable.contentY + viewerMouseArea.mouseY);

                        if (_newWidth > flickable.width || _newHeight > flickable.height) {
                            viewer.zoomIn(_newWidth, _newHeight, _centerPoint, false);
                            flickable.returnToBounds();
                        } else {
                            viewer.zoomOut(false);
                            flickable.returnToBounds();
                        }
                    }

                    onDoubleClicked: {
                        if (viewerMouseArea.eventAccepted)
                            return;

                        clickTimer.stop();

                        if (viewer.ListView.view.moving) {
                            // FIXME: workaround for Qt bug specific to touch:
                            // doubleClicked is received even though the MouseArea
                            // was tapped only once but another MouseArea was also
                            // tapped shortly before.
                            // Ref.: https://bugreports.qt.io/browse/QTBUG-39332
                            return;
                        }

                        if (viewer.imageReady && viewer.fullyUnzoomed) {
                            let _centerPoint = viewerMouseArea.mapToItem(flickable, flickable.contentX + viewerMouseArea.mouseX, flickable.contentY + viewerMouseArea.mouseY);
                            let _newWidth = flickable.width * zoomPinchArea.maximumZoom;
                            let _newHeight = flickable.height * zoomPinchArea.maximumZoom;

                            viewer.zoomIn(_newWidth, _newHeight, _centerPoint, true);
                        } else {
                            viewer.zoomOut(true);
                        }
                    }

                    onClicked: {
                        viewerMouseArea.eventAccepted = false;
                        clickTimer.start();
                    }

                    Timer {
                        id: clickTimer

                        interval: 200
                        onTriggered: {
                            viewerMouseArea.eventAccepted = true;
                            viewer.clicked();
                        }
                    }
                }
            }
        }
    }
}
