// The evening check-in: "how was today?" Pick a mascot, say what happened if you like, and it becomes a new
// Emotion Logbook entry (through ~/.local/bin/cute-mood, from the logbook's own templates). Shows once an evening
// (from 20:30, not in focus mode); "later" asks again in an hour, "not today" skips today. Super+Shift+E opens it any time.
import QtQuick
import Quickshell
import Quickshell.Io
import "pixelui" // PIXEL

Pop {
    id: m
    title: "how was today?"
    cardWidth: 700; ears: "#ffc8e6"
    readonly property string bin: Quickshell.env("HOME") + "/.local/bin/cute-mood"
    readonly property string pics: Quickshell.env("HOME") + "/Documents/Obsidian Vault/Emotion Logbook/Images/"
    readonly property var feelings: [
        { n: "Happy", c: "#f5dfa8" }, { n: "Sad", c: "#9fc4ff" }, { n: "Angry", c: "#ff8fb1" }, { n: "Scared", c: "#c9a0ff" },
        { n: "Surprised", c: "#ffb38f" }, { n: "Disgusted", c: "#8fdccd" }, { n: "Not Sure", c: "#ffc8e6" }]
    property string pick: ""
    property string said: ""            // a line after saving
    property bool more: false           // open the entry in Obsidian after saving
    function show() { pick = ""; said = ""; what.text = ""; open = true; what.forceActiveFocus(); }
    function run(a, done) { job.command = [bin].concat(a); job.then = done || null; job.running = true; }
    function save(andOpen) {
        if (!pick || job.running) return;
        more = andOpen;
        run(["write", pick, what.text], out => {
            let r = {}; try { r = JSON.parse(out); } catch (e) {}
            if (!r.ok) { m.said = "couldn't save it: " + (r.err || "something went wrong"); return; }
            if (m.more) Quickshell.execDetached(["xdg-open", r.open]);
            m.said = "saved in your logbook ♡"; Cute.sfx("ok"); bye.restart();
        });
    }
    Process {
        id: job
        property var then: null
        stdout: StdioCollector { onStreamFinished: if (job.then) job.then(text.trim()) }
    }
    Timer { id: bye; interval: 900; onTriggered: m.close() }

    Item {
        width: parent.width; height: col.height + 20
        Column {
            id: col
            x: 24; y: 6; width: parent.width - 48
            spacing: 16
            Text { text: "pick the one that fits best, there's no wrong answer"; color: m.theme.cSub; font { family: m.theme.font; pixelSize: 14 } }
            Row {                                       // the logbook's mascots
                spacing: 10
                Repeater {
                    model: m.feelings
                    Item {
                        id: f
                        required property var modelData
                        readonly property bool on: m.pick === modelData.n
                        width: 84; height: 112
                        PxRect {
                            anchors.fill: parent; radius: 14
                            color: f.on ? f.modelData.c : fm.containsMouse ? Qt.alpha(f.modelData.c, 0.35) : Qt.alpha(f.modelData.c, 0.14)
                            border.width: f.on ? 3 : 0; border.color: "#3a1f2b"
                            Behavior on color { ColorAnimation { duration: 140 } }
                        }
                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter; y: 8 - (f.on ? 4 : 0)
                            width: 68; height: 68; fillMode: Image.PreserveAspectFit; smooth: false
                            sourceSize: Qt.size(136, 136)
                            source: "file://" + m.pics + "button " + f.modelData.n.toLowerCase() + ".svg"
                            Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }
                        }
                        Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 } text: f.modelData.n.toLowerCase()
                            color: f.on ? "#3a1f2b" : m.theme.cText; font { family: m.theme.font; pixelSize: 13 } }
                        MouseArea { id: fm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { m.pick = f.modelData.n; what.forceActiveFocus(); Cute.sfx("tick", 0.7); } }
                    }
                }
            }
            PxRect {                                    // what happened (optional)
                width: parent.width; height: 92; radius: 12
                color: "#fff3e2"; border.width: 3; border.color: "#3a1f2b"
                Flickable {
                    anchors { fill: parent; margins: 12 } clip: true
                    contentHeight: what.contentHeight
                    TextEdit {
                        id: what
                        width: parent.width; wrapMode: TextEdit.Wrap
                        color: "#3a1f2b"; selectionColor: "#ff8fb1"
                        font { family: m.theme.font; pixelSize: 15 }
                        Keys.onPressed: e => {
                            if (e.key === Qt.Key_Escape) { m.close(); e.accepted = true; }
                            else if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && !(e.modifiers & Qt.ShiftModifier)) { m.save(!!(e.modifiers & Qt.ControlModifier)); e.accepted = true; }
                            else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_7 && !what.text) { m.pick = m.feelings[e.key - Qt.Key_1].n; e.accepted = true; }
                        }
                    }
                    Text { visible: !what.text; text: "what happened? (you can skip this)"; color: Qt.alpha("#3a1f2b", 0.45); font: what.font }
                }
            }
            Item {
                width: parent.width; height: 40
                Text { anchors.verticalCenter: parent.verticalCenter; text: m.said || "1–7 pick · Enter save"
                    color: m.said ? m.theme.cAccent : Qt.alpha(m.theme.cSub, 0.75); font { family: m.theme.font; pixelSize: 12 } }
                Row {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 8
                    Repeater {
                        model: [{ t: "not today", c: "#d9c2cf", a: () => { m.run(["done"]); m.close(); } },
                                { t: "later", c: "#8fdccd", a: () => { m.run(["snooze", "60"]); m.close(); } },
                                { t: "write more", c: "#c9a0ff", a: () => m.save(true) },
                                { t: "save", c: "#ff8fb1", a: () => m.save(false) }]
                        PxRect {
                            id: b
                            required property var modelData
                            readonly property bool needsPick: modelData.t === "save" || modelData.t === "write more"
                            width: bt.width + 28; height: 36; radius: 12
                            color: bm.containsMouse ? Qt.lighter(modelData.c, 1.08) : modelData.c
                            opacity: needsPick && !m.pick ? 0.4 : 1
                            Text { id: bt; anchors.centerIn: parent; text: b.modelData.t; color: "#3a1f2b"; font { family: m.theme.font; pixelSize: 14; styleName: "Medium" } }
                            MouseArea { id: bm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.modelData.a() }
                        }
                    }
                }
            }
        }
    }
}
