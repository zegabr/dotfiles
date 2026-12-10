import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
    id: root

    property int intervalMs: 2000
    property string statsText: "CPU --% | RAM --/--G | SSD --/--G | ↓-- ↑--"

    // Previous samples for delta calculations (CPU and network speed)
    property double prevCpuTotal: 0
    property double prevCpuIdle: 0
    property double prevRxBytes: 0
    property double prevTxBytes: 0
    property double prevNetTime: 0

    implicitWidth: label.implicitWidth + 12
    implicitHeight: label.implicitHeight

    Text {
        id: label
        anchors.centerIn: parent
        text: root.statsText
        color: palette.windowText
        font.pixelSize: 12
        font.family: "monospace"
    }

    function formatSpeed(bytesPerSec) {
        if (bytesPerSec >= 1048576) {
            return (bytesPerSec / 1048576).toFixed(1) + "M";
        }
        return Math.round(bytesPerSec / 1024) + "K";
    }

    Process {
        id: statsProc
        command: [
            "sh", "-c",
            "awk '/^cpu /{print $2,$3,$4,$5,$6,$7,$8; exit}' /proc/stat; " +
            "awk '/MemTotal:/{t=$2} /MemAvailable:/{a=$2} END{print t, t-a}' /proc/meminfo; " +
            "df -B1 / | awk 'NR==2{print $3, $2}'; " +
            "awk -F'[: ]+' '/wl[a-z0-9]+:/{rx+=$3; tx+=$11} END{print rx+0, tx+0}' /proc/net/dev"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                if (lines.length < 4) return;

                // 1. CPU %
                const cpuParts = lines[0].trim().split(/\s+/).map(Number);
                const idle = (cpuParts[3] || 0) + (cpuParts[4] || 0);
                const total = cpuParts.reduce((a, b) => a + (b || 0), 0);
                let cpuPct = 0;
                if (root.prevCpuTotal > 0 && total > root.prevCpuTotal) {
                    const diffTotal = total - root.prevCpuTotal;
                    const diffIdle = idle - root.prevCpuIdle;
                    cpuPct = Math.round(((diffTotal - diffIdle) / diffTotal) * 100);
                }
                root.prevCpuTotal = total;
                root.prevCpuIdle = idle;

                // 2. RAM used/total (GiB)
                const memParts = lines[1].trim().split(/\s+/).map(Number);
                const memTotalG = ((memParts[0] || 0) / 1048576).toFixed(0);
                const memUsedG = ((memParts[1] || 0) / 1048576).toFixed(1);

                // 3. Disk used/total (GB)
                const diskParts = lines[2].trim().split(/\s+/).map(Number);
                const diskUsedG = Math.round((diskParts[0] || 0) / 1073741824);
                const diskTotalG = Math.round((diskParts[1] || 0) / 1073741824);

                // 4. Wi-Fi download / upload speed
                const netParts = lines[3].trim().split(/\s+/).map(Number);
                const rxBytes = netParts[0] || 0;
                const txBytes = netParts[1] || 0;
                const now = Date.now();
                let rxSpeed = "0K";
                let txSpeed = "0K";
                if (root.prevNetTime > 0 && now > root.prevNetTime) {
                    const dt = (now - root.prevNetTime) / 1000.0;
                    rxSpeed = root.formatSpeed(Math.max(0, (rxBytes - root.prevRxBytes) / dt));
                    txSpeed = root.formatSpeed(Math.max(0, (txBytes - root.prevTxBytes) / dt));
                }
                root.prevRxBytes = rxBytes;
                root.prevTxBytes = txBytes;
                root.prevNetTime = now;

                root.statsText =
                    "CPU " + cpuPct + "% | " +
                    "RAM " + memUsedG + "/" + memTotalG + "G | " +
                    "SSD " + diskUsedG + "/" + diskTotalG + "G | " +
                    "↓" + rxSpeed + " ↑" + txSpeed;
            }
        }
    }

    Timer {
        interval: root.intervalMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!statsProc.running) {
                statsProc.running = true;
            }
        }
    }
}
