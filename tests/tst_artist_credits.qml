import QtQuick
import QtTest
import "../package/contents/ui/components"
import "../package/contents/ui/code/credits.js" as Credits

TestCase {
    name: "ArtistCredits"

    ArtistCredits {
        id: credits
        enabled: false
        title: "La Nocturne"
        artists: "Tiakola"
        seconds: 221
    }

    function test_featured_artists() {
        compare(Credits.panelCredit("Song (feat. B & C)", "A, B").text, "Song · A, B, C");
        const recording = {
            title: "La Nocturne",
            length: 221053,
            "artist-credit": [{name: "Tiakola"}, {name: "Theodora"}]
        };
        compare(Credits.matchArtists([recording], credits.title, credits.artists, 221), "Tiakola, Theodora");
        compare(Credits.matchArtists([recording], credits.title, credits.artists, 200), "Tiakola");
    }

    function test_track_change_and_opt_out() {
        const key = JSON.stringify([credits.title, credits.artists, credits.seconds]);
        Credits.cache.set(key, "Tiakola, Theodora");
        compare(credits.display.artists, "Tiakola");
        credits.enabled = true;
        tryCompare(credits, "resultKey", key);
        compare(credits.display.artists, "Tiakola, Theodora");
        credits.enabled = false;
        compare(credits.display.artists, "Tiakola");
        credits.title = "Another song";
        credits.enabled = true;
        compare(credits.display.artists, "Tiakola");
        credits.enabled = false;
        Credits.cache.delete(key);
    }
}
