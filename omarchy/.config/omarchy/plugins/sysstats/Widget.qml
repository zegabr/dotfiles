import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
    id: root

    property int intervalMs: 2000
    property int diskIntervalMs: 60000

    property string cpuRamNetText: "CPU --% | RAM --/--G | ↓-- ↑--"
    property string diskText: "SSD --/--G"
    property string statsText: cpuRamNetText.replace(" | ↓", " | " + diskText + " | ↓")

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

    // Single awk invocation (1 fork per tick, zero disk I/O) reading /proc/*
    Process {
        id: fastStatsProc
        command: [
            "awk",
            "FILENAME==\"/proc/stat\" && /^cpu /{c=$2\" \"$3\" \"$4\" \"$5\" \"$6\" \"$7\" \"$8} " +
            "FILENAME==\"/proc/meminfo\" && /^MemTotal:/{mt=$2} " +
            "FILENAME==\"/proc/meminfo\" && /^MemAvailable:/{ma=$2} " +
            "FILENAME==\"/proc/net/dev\" && /wl[a-z0-9]+:/{sub(/^[^:]+:/,\"\"); split($0,a); rx+=a[1]; tx+=a[9]} " +
            "END{print c; print mt+0, (mt-ma)+0; print rx+0, tx+0}",
            "/proc/stat",
            "/proc/meminfo",
            "/proc/net/dev"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                if (lines.length < 3) return;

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

                // 3. Wi-Fi download / upload speed
                const netParts = lines[2].trim().split(/\s+/).map(Number);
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

                root.cpuRamNetText =
                    "CPU " + cpuPct + "% | " +
                    "RAM " + memUsedG + "/" + memTotalG + "G | " +
                    "↓" + rxSpeed + " ↑" + txSpeed;
            }
        }
    }

    // Separate slower poll (60s) for root disk usage
    Process {
        id: diskProc
        command: ["df", "-B1", "/"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                if (lines.length < 2) return;
                const parts = lines[1].trim().split(/\s+/);
                const diskUsedG = Math.round((Number(parts[2]) || 0) / 1073741824);
                const diskTotalG = Math.round((Number(parts[1]) || 0) / 1073741824);
                root.diskText = "SSD " + diskUsedG + "/" + diskTotalG + "G";
            }
        }
    }

    Timer {
        interval: root.intervalMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!fastStatsProc.running) {
                fastStatsProc.running = true;
            }
        }
    }

    Timer {
        interval: root.diskIntervalMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!diskProc.running) {
                diskProc.running = true;
            }
        }
    }
}
