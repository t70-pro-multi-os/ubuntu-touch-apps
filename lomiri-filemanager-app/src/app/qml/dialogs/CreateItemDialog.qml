import QtQuick 2.4
import Lomiri.Components 1.3
import Lomiri.Components.Popups 1.3

// TODO: Path validation in inputText: different filesystems have different rules for valid file/folder names
// TODO: Handle failure of mkpath/touch

Dialog {
    id: dialog

    property var folderPage
    property var folderModel
    property bool folderOnly: false

    // Path validation
    readonly property string itemName: inputText.text.trim()
    readonly property bool isReservedName: itemName === "." || itemName === ".."
    readonly property bool hasSeparator: itemName.indexOf("/") !== -1
    readonly property bool hasFolderReference: itemName.indexOf("../") !== -1 || 
                                               itemName.indexOf("/..") !== -1 || 
                                               itemName.indexOf("./") !== -1 || 
                                               itemName.indexOf("/.") !== -1
    readonly property bool hasProtocol: itemName.indexOf("://") !== -1
    readonly property bool isAbsolutePath: itemName.startsWith("/")
    readonly property bool isValidPath: !isReservedName && !hasFolderReference && !hasProtocol && !isAbsolutePath
    readonly property bool fileNameValid: itemName !== "" && !isReservedName && !hasSeparator
    readonly property bool folderNameValid: itemName !== "" && isValidPath


    title: i18n.tr("Create Item")
    text: i18n.tr("Enter name for new item")

    TextField {
        id: inputText
        placeholderText: i18n.tr("Item name")
        focus: true
    }

    Label {
        visible: dialog.itemName !== ""
                && (!dialog.isValidPath || (dialog.hasSeparator && !dialog.folderOnly))
        color: theme.palette.normal.negative
        wrapMode: Text.Wrap
        text: !dialog.isValidPath
            ? i18n.tr("Invalid name '%1'").arg(dialog.itemName)
            : i18n.tr("Invalid file name '%1'").arg(dialog.itemName)
    }

    Button {
        id: createFile
        text: i18n.tr("Create file")
        color: theme.palette.normal.positive
        visible: !dialog.folderOnly
        enabled: dialog.fileNameValid
        onClicked: {
            inputText.focus = false
            console.log("Create file accepted", inputText.text)

            if (folderModel.touch(dialog.itemName)) {
                folderPage.tooltipMsg = i18n.tr("Created file '%1'").arg(inputText.text)
            }

            PopupUtils.close(dialog)
        }
    }

    Button {
        id: createFolder
        text: i18n.tr("Create Folder")
        color: dialog.folderOnly ? theme.palette.normal.positive : theme.palette.normal.base
        enabled: dialog.folderNameValid
        onClicked: {
            inputText.focus = false
            console.log("Create folder accepted", inputText.text)

            if (folderModel.mkpath(dialog.itemName)) {
                folderPage.tooltipMsg = i18n.tr("Created folder '%1'").arg(inputText.text)
            }
            
            PopupUtils.close(dialog)
        }
    }

    Button {
        id: cancelButton
        text: i18n.tr("Cancel")
        onClicked: {
            PopupUtils.close(dialog)
        }
    }
}
