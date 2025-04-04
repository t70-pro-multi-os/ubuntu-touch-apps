/*
 * Copyright (C) 2025 UBports Foundation
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License 3 as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see http://www.gnu.org/licenses/.
 */

import QtQuick 2.12
import Lomiri.Components 1.3
import QtQuick.Layouts 1.12

import "../components" as Components

Rectangle {
    id: rootItem

    property alias secondaryTrailingActionBar: secondaryTrailingActionBar
    property alias leadingActionBar: leadingActionBar
    property alias trailingActionBar: trailingActionBar
    property alias swipeLeftAction: leftSwipeAction.action
    property alias swipeRightAction: rightSwipeAction.action

    color: theme.palette.normal.background

    RowLayout {
        anchors {
            fill: parent
            leftMargin: units.gu(2)
            rightMargin: units.gu(2)
        }

        ActionBar {
            id: leadingActionBar

            Layout.fillHeight: true
            Layout.topMargin: units.gu(0.1)
            Layout.bottomMargin: units.gu(0.1)

            visible: actions.length > 0
            numberOfSlots: 5
        }

        // Spacer
        Item {
            Layout.fillWidth: true
        }

        ActionBar {
            id: secondaryTrailingActionBar

            Layout.fillHeight: true
            Layout.alignment: Qt.AlignRight

        }
        Components.VerticalDivider {
            Layout.fillHeight: true
            Layout.margins: units.gu(1)

            visible: secondaryTrailingActionBar.width > 0
        }

        ActionBar {
            id: trailingActionBar

            Layout.fillHeight: true
            Layout.topMargin: units.gu(0.1)
            Layout.bottomMargin: units.gu(0.1)
            Layout.alignment: Qt.AlignRight

            visible: actions.length > 0
            numberOfSlots: 5
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: swipeArea.dragging ? 0.8 : 0
        Behavior on opacity { LomiriNumberAnimation {} }
    }

    Components.SwipeActionHint {
        id: rightSwipeAction

        show: swipeArea.isCustomDragging & swipeArea.isDraggingLeft
        anchors {
            verticalCenter: parent.verticalCenter
            right: parent.right
            rightMargin: units.gu(2)
        }
    }

    Components.SwipeActionHint {
        id: leftSwipeAction

        show: swipeArea.isCustomDragging & swipeArea.isDraggingRight
        anchors {
            verticalCenter: parent.verticalCenter
            left: parent.left
            leftMargin: units.gu(2)
        }
    }

    SwipeArea {
        id: swipeArea

        readonly property real customThreshold: units.gu(5)
        readonly property bool isCustomDragging: dragging && Math.abs(distance) >= customThreshold
        readonly property bool isDraggingLeft: distance < 0
        readonly property bool isDraggingRight: distance > 0

        anchors.fill: parent
        direction: SwipeArea.Horizontal

        onIsCustomDraggingChanged: {
            if (isCustomDragging) {
                Haptics.play()
            }
        }

        onDraggingChanged: {
            if (!dragging && isCustomDragging) {
                if (distance > 0) {
                    rootItem.swipeLeftAction.trigger()
                } else {
                    rootItem.swipeRightAction.trigger()
                }
            }
        }
    }

    // Top divider
    Components.HorizontalDivider {
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
        }
    }
}
