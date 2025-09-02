import QtQuick 2.4
import Lomiri.Components 1.3

Action {
    property bool isAsc: false
    text: isAsc ? i18n.tr("Ascending") : i18n.tr("Descending")
    iconName: isAsc ? "go-down" : "go-up"
}
