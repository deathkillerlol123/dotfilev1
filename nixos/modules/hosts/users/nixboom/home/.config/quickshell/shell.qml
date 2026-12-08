import Quickshell
import Quickshell.Io
import QtQuick

PanelWindow {
  id: root
  anchors {
    top: true
	left: true
	right: true
  }
  implicitHeight: 30
  FileView {
    id: colorFile
    path: "/home/nixboom/.cache/cwal/colors.json"
    watchChanges: true
    onFileChanged: reload()
    blockLoading: true
  }
  readonly property var palette: JSON.parse(colorFile.text())
  readonly property color bordercolor: root.palette.colors.color2
  readonly property color textcolor: root.palette.colors.color4
  color: root.palette.special.background

  readonly property var rad: 4

  Rectangle {
    anchors.centerIn: parent
    width: clock.implicitWidth + 16
    height: clock.implicitHeight + 8
    color: "transparent"
    border.color: root.bordercolor
    border.width: 1
    radius: rad
    Text {
	  id: clock
	  anchors.centerIn: parent
      color: root.textcolor
      font.pixelSize: 16
      text: Qt.formatTime(new Date(), "HH:mm")
      Timer {
        interval: 1000
		running: true
		repeat: true
        onTriggered: parent.text = Qt.formatTime(new Date(), "HH:mm")
      }
    }
  }
  property string memUsage: "0/0"
  Process {
    id: memProc
	command: ["sh", "-c", "free -h | grep Mem"]
    stdout: SplitParser {
      onRead: data => {
        if (!data) return
        const parts = data.trim().split(/\s+/)
        root.memUsage = parts[2] + "/" + parts[1]
      }
    }
    Component.onCompleted: running = true
  }
  Rectangle {
    anchors {
	  right: parent.right
      verticalCenter: parent.verticalCenter
    }
    width: memLabel.implicitWidth + 16
    height: memLabel.implicitHeight + 8
    color: "transparent"
    border.color: root.bordercolor
    border.width: 1
    radius: 4
    Text {
      id: memLabel
      anchors.centerIn: parent
      text: root.memUsage
      color: root.textcolor
      font.pixelSize: 16
    }
  }
  property string cpuUsage: "0%"
  Process {
   id: cpuProc
   command: [
    "sh", "-c",
     "awk 'NR==1 { idle1=$5+$6; total1=0; for(i=2;i<=9;i++) total1+=$i; system(\"sleep 0.5\"); getline < \"/proc/stat\"; idle2=$5+$6; total2=0; for(i=2;i<=9;i++) total2+=$i; dt=total2-total1; di=idle2-idle1; if(dt>0) printf \"%.0f%%\\n\", 100*(dt-di)/dt; else print \"0%\"; exit }' /proc/stat"
   ]
   stdout: SplitParser {
    onRead: data => {
     if (data)
      root.cpuUsage = data.trim()
     }
    }
   Component.onCompleted: running = true
  }
  Rectangle {
   anchors {
    right: parent.right
    rightMargin: 105
    verticalCenter: parent.verticalCenter
   }
   width: cpuLabel.implicitWidth + 16
   height: cpuLabel.implicitHeight + 8
   color: "transparent"
   border.color: root.bordercolor
   border.width: 1
   radius: rad
   Text {
    id: cpuLabel
    anchors.centerIn: parent
    text: "CPU: " + root.cpuUsage
    color: root.textcolor
    font.pixelSize: 16
   }
  }
  Rectangle {
   anchors {
    left: parent.left
   }
   width: username.implicitWidth + 16
   height: username.implicitHeight + 8
   color: "transparent"
   border.color : root.bordercolor
   border.width: 1
   radius: 4
   Text {
    id:username
	anchors.centerIn: parent
    text: Quickshell.env("USER")
	color: root.textcolor
	font.pixelSize: 16
   }
  }
  Timer {
   interval: 2000
   running: true
   repeat: true
   onTriggered: {
    memProc.running = true
    cpuProc.running = true
   }
  }
}
