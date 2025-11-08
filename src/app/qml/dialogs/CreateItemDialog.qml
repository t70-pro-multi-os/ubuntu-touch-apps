import QtQuick 2.4
import Lomiri.Components 1.3
import Lomiri.Components.Popups 1.3

// TODO: Path validation in inputText: disable buttons if new object name is not valid
// TODO: Handle failure of mkpath/touch

Dialog {
    id: dialog

    property var folderPage
    property var folderModel
    property bool folderOnly: false

    title: i18n.tr("Create Item")
    text: i18n.tr("Enter name for new item")

    TextField {
        id: inputText
        placeholderText: i18n.tr("Item name")
        focus: true
    }

    Button {
        id: createFile
        text: i18n.tr("Create file")
        color: theme.palette.normal.positive
        visible: !dialog.folderOnly
        onClicked: {
            inputText.focus = false
            if(inputText.text.includes("/")||inputText.text.includes("\\")){
                console.warn("Invalid characters in file name!")
                folderPage.tooltipMsg = i18n.tr("Invalid characters in '%1'").arg(inputText.text)
                PopupUtils.close(dialog)
                //return;
            }
            console.log("Create file accepted", inputText.text)

            if (inputText.text !== '') {
                var fileName = inputText.text.trim()
                if (folderModel.touch(fileName)) {
                    folderPage.tooltipMsg = i18n.tr("Created file '%1'").arg(inputText.text)
                }
            } else {
                console.log("Empty file name, ignored")
            }

            PopupUtils.close(dialog)
        }
    }

    Button {
        id: createFolder
        text: i18n.tr("Create Folder")
        color: dialog.folderOnly ? theme.palette.normal.positive : theme.palette.normal.base
        onClicked: {
            inputText.focus = false
            console.log("Create folder accepted", inputText.text)
            if(inputText.text.includes("/")||inputText.text.includes("\\")){
                let parts = inputText.text.replace(/\\/g,"/").split("/")
                let cd = ""
                for(let part of parts){
                    if(!part || part.trim() === "")
                        continue;
                    cd = cd === "" ? part : cd +"/" + part
                        folderModel.mkdir(cd)
                        console.log("creating "+cd)
                        folderPage.tooltipMsg = i18n.tr("Created folder '%1'").arg(cd)
                }
                folderPage.tooltipMsg = i18n.tr("Created multiple folders")
                PopupUtils.close(dialog)
            }
            if (inputText.text !== '') {
                var folderName = inputText.text.trim()
                if (folderModel.mkdir(folderName)) {
                    folderPage.tooltipMsg = i18n.tr("Created folder '%1'").arg(inputText.text)
                }
            } else {
                console.log("Empty directory name, ignored")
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
