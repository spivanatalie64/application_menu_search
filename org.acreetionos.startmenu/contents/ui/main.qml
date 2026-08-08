import QtQuick
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    compactRepresentation: MouseArea {
        implicitWidth: 28
        implicitHeight: 28
        onClicked: Plasmoid.activated()
        Image {
            anchors.fill: parent
            anchors.margins: 4
            source: Qt.resolvedUrl("logo.webp")
            fillMode: Image.PreserveAspectFit
        }
    }

    fullRepresentation: StartMenuView {
        plasmoidItem: root
    }
}
