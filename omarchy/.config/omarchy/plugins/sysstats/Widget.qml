import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
    id: root

    property int intervalMs: 2000
    property int diskIntervalMs: 60000

    property string cpuRamText: "CPU --% | RAM --/--G"
    property string diskText: "SSD --/--G"
    property string statsText: cpuRamText + " | " + diskText

    // Previous samples for delta calculations (CPU)
    property double prevCpuTotal: 0
    property double prevCpuIdle: 0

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

    // Single awk invocation (1 fork per tick, zero disk I/O) reading /proc/*
    Process {
        id: fastStatsProc
        command: [
            "awk",
            "FILENAME==\"/proc/stat\" && /^cpu /{c=$2\" \"$3\" \"$4\" \"$5\" \"$6\" \"$7\" \"$8} " +
            "FILENAME==\"/proc/meminfo\" && /^MemTotal:/{mt=$2} " +
            "FILENAME==\"/proc/meminfo\" && /^MemAvailable:/{ma=$2} " +
            "END{print c; print mt+0, (mt-ma)+0}",
            "/proc/stat",
            "/proc/meminfo"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                if (lines.length < 2) return;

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

                root.cpuRamText =
                    "CPU " + cpuPct + "% | " +
                    "RAM " + memUsedG + "/" + memTotalG + "G";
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
