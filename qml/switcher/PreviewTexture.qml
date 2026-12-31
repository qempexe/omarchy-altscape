import QtQuick

// WindowCard clips the overflow. Keep title bars visible on tall windows.
ShaderEffectSource {
    property bool cover: false
    property real aspect: 1

    width: cover ? Math.max(parent.width, parent.height * aspect) : parent.width
    height: cover ? Math.max(parent.height, parent.width / aspect) : parent.height
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.top
}
