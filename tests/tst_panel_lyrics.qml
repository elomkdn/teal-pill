import QtQuick
import QtTest
import "../package/contents/ui/components"
import "../package/contents/ui/code/lyrics.js" as Source

TestCase {
    name: "PanelLyrics"
    when: windowShown
    visible: true

    LyricsModel { id: model; artist: "Test"; seconds: 30 }
    PanelLyric {
        id: line
        width: 200
        text: model.currentLine
        cues: model.lines[model.current]?.cues ?? []
        position: model.position
        start: model.lines[model.current]?.time ?? 0
        end: model.lines[model.current + 1]?.time ?? model.seconds
        playing: false
        font.pixelSize: 16
    }

    function test_tracks_and_seeks() {
        // Seed the same cache used for playback so the test runs offline.
        Source.cache[["Test", "Word timing", 30].join("\u0001")] = {
            synced: Source.parse("[00:02]<00:02.5>Deux <00:04.8>mots\n[00:06]")
        };
        Source.cache[["Test", "Line timing", 30].join("\u0001")] = {
            synced: Source.parse("[00:00]Un long refrain\n[00:04]Suite")
        };
        model.title = "Word timing";
        model.active = true;
        tryCompare(model, "state_", "ready");
        compare(line.text, "");
        model.position = 2;
        tryCompare(line, "text", "Deux mots");
        tryCompare(line, "litLength", 0);
        model.position = 3;
        tryCompare(line, "litLength", 5);
        model.position = 5;
        tryCompare(line, "litLength", 9);
        model.position = 7;
        compare(line.text, "");
        model.position = 3;
        tryCompare(line, "litLength", 5);

        model.title = "Line timing";
        model.position = 0;
        tryCompare(line, "text", "Un long refrain");
        compare(line.cues.length, 0);
        tryCompare(line, "litLength", 2);
        model.position = 1.5;
        tryCompare(line, "litLength", 7);
        const label = line.children[0];
        fuzzyCompare(label.x, (line.width - label.implicitWidth) / 2, 0.1);

        line.width = 40;
        line.playing = true;
        const before = label.x;
        tryVerify(() => label.x < before);
        line.playing = false;
        wait(50);
        const paused = label.x;
        wait(100);
        compare(label.x, paused);
        model.active = false;
        compare(line.text, "");
    }
}
