import QtQuick 2.4
import Lomiri.Components 1.3

Action {
    property bool selectedAll
    text: selectedAll ? i18n.tr("Deselect all") : i18n.tr("Select all")
    iconName: selectedAll ? "select-none" : "select";
}
