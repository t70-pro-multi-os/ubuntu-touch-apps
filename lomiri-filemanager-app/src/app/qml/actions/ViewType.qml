import QtQuick 2.4
import Lomiri.Components 1.3

Action {
    property bool isGrid: false
    text: isGrid ? i18n.tr("List View") : i18n.tr("Grid View")
    iconName: isGrid ? "view-list-symbolic" : "view-grid-symbolic"
}
