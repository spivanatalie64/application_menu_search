import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker

FocusScope {
    id: root

    property PlasmoidItem plasmoidItem

    Layout.minimumWidth: Kirigami.Units.gridUnit * 30
    Layout.minimumHeight: Kirigami.Units.gridUnit * 10
    Layout.preferredWidth: Layout.minimumWidth
    Layout.preferredHeight: Layout.minimumHeight

    function duckDuckGo(query) {
        Qt.openUrlExternally("https://duckduckgo.com/?q=" + encodeURIComponent(query));
        if (plasmoidItem) {
            plasmoidItem.expanded = false;
        }
    }

    function runResult(index) {
        const model = runnerModel.modelForRow(0);
        if (model && index >= 0 && index < model.count) {
            model.trigger(index, "", null);
            if (plasmoidItem) {
                plasmoidItem.expanded = false;
            }
        }
    }

    function activateBest() {
        const model = runnerModel.modelForRow(0);
        if (model && model.count > 0) {
            const index = resultList.currentIndex >= 0 ? resultList.currentIndex : 0;
            runResult(index);
            return;
        }
        if (searchField.text.length > 0) {
            duckDuckGo(searchField.text);
        }
    }

    onVisibleChanged: {
        if (visible) {
            searchField.text = "";
            resultList.currentIndex = -1;
            searchField.forceActiveFocus();
            runnerModel.query = "";
        }
    }

    Kicker.RunnerModel {
        id: runnerModel
        appletInterface: plasmoidItem
        runners: ["krunner_services", "krunner_shell", "krunner_calculator", "krunner_webshortcuts"]
        mergeResults: true
    }

    Rectangle {
        anchors.fill: parent
        color: Kirigami.Theme.backgroundColor
        radius: Kirigami.Units.smallSpacing
        border.color: Kirigami.Theme.alternateBackgroundColor
        border.width: 1
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing

        PlasmaComponents3.TextField {
            id: searchField
            Layout.fillWidth: true
            placeholderText: i18n("Type here to search")
            clearButtonShown: true
            focus: true
            onTextChanged: {
                runnerModel.query = text;
                resultList.currentIndex = -1;
            }
            Keys.onReturnPressed: root.activateBest()
            Keys.onEnterPressed: root.activateBest()
            Keys.onUpPressed: {
                if (resultList.currentIndex < 0) {
                    resultList.currentIndex = resultList.count - 1;
                } else {
                    resultList.decrementCurrentIndex();
                }
                resultList.positionViewAtIndex(resultList.currentIndex, ListView.Contain);
            }
            Keys.onDownPressed: {
                if (resultList.currentIndex < 0) {
                    resultList.currentIndex = 0;
                } else {
                    resultList.incrementCurrentIndex();
                }
                resultList.positionViewAtIndex(resultList.currentIndex, ListView.Contain);
            }
            Keys.onEscapePressed: {
                if (plasmoidItem) {
                    plasmoidItem.expanded = false;
                }
            }
        }

        PlasmaComponents3.ScrollView {
            id: resultsScroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: runnerModel.resultsPresent

            ListView {
                id: resultList
                clip: true
                currentIndex: -1
                model: runnerModel.modelForRow(0)
                keyNavigationEnabled: true

                delegate: PlasmaComponents3.ItemDelegate {
                    width: resultList.width
                    highlighted: ListView.isCurrentItem
                    contentItem: RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        Kirigami.Icon {
                            source: model.decoration ? model.decoration : "search"
                            implicitWidth: Kirigami.Units.iconSizes.smallMedium
                            implicitHeight: Kirigami.Units.iconSizes.smallMedium
                        }
                        ColumnLayout {
                            spacing: 0
                            Layout.fillWidth: true
                            PlasmaComponents3.Label {
                                text: model.display || ""
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            PlasmaComponents3.Label {
                                text: model.description || ""
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                opacity: 0.6
                                visible: text.length > 0
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }
                    onClicked: root.runResult(index)
                }
            }
        }

        PlasmaComponents3.Label {
            visible: searchField.text.length > 0 && !runnerModel.resultsPresent && !runnerModel.querying
            text: i18n("No application results")
            opacity: 0.6
            Layout.alignment: Qt.AlignHCenter
        }

        PlasmaComponents3.ItemDelegate {
            visible: searchField.text.length > 0
            height: visible ? Kirigami.Units.gridUnit * 2.4 : 0
            Layout.fillWidth: true

            contentItem: RowLayout {
                spacing: Kirigami.Units.smallSpacing
                Kirigami.Icon {
                    source: "applications-internet"
                    implicitWidth: Kirigami.Units.iconSizes.smallMedium
                    implicitHeight: Kirigami.Units.iconSizes.smallMedium
                }
                ColumnLayout {
                    spacing: 0
                    PlasmaComponents3.Label {
                        text: i18n("Search the web for \"%1\"", searchField.text)
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    PlasmaComponents3.Label {
                        text: "DuckDuckGo"
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                        opacity: 0.6
                    }
                }
            }

            onClicked: root.duckDuckGo(searchField.text)
        }
    }
}
