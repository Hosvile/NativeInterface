"""NATIVE MUSIC - the converter behind YouTube and Spotify links on the Music page.

    GET /youtube/<video id>    -> that video's sound as an MP3
    GET /spotify/<track id>    -> the same song, found on YouTube by artist, title and length
    Any other answer is a short text that says what went wrong. The Music page shows it.

The MP3 carries its title, artist and cover as tags, which the player already reads.
Spotify's own files are encrypted. Only the name, length and cover come from Spotify.

Needs     pip install -U "yt-dlp[default]", ffmpeg, and Deno or Node.js. Update yt-dlp when YouTube stops working.
Run       python MusicServer.py [port]          port 8787 at first, FFMPEG=<path> when ffmpeg is not in PATH
Players   It only listens on this PC. Put an HTTPS reverse proxy with a rate limit in front of it, then give
          that address to CreateWindow({ MusicServer = "https://..." }).
"""

import json
import os
import re
import subprocess
import sys
import tempfile
import threading
import traceback
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

import yt_dlp

FFMPEG = os.environ.get("FFMPEG", "ffmpeg")
LONGEST = 600  # seconds, about 14 MB
SLOTS = threading.BoundedSemaphore(3)  # songs at once
ROUTE = re.compile(r"/(youtube/[\w-]{11}|spotify/[A-Za-z0-9]{22})", re.ASCII)
NOISE = re.compile(r"\s*[(\[][^)\]]*(?:official|video|audio|lyric|visuali|\bhd\b|\bhq\b|4k|\bmv\b)[^)\]]*[)\]]", re.I)


class Refused(Exception):
    """Shown to the player as it is."""


def fetch(url):
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"}), timeout=15) as answer:
        return answer.read()


def names(info):
    """Title and artist of a video."""
    if info.get("track") and info.get("artist"):
        return info["track"], info["artist"]

    title = NOISE.sub("", info["title"]).strip()
    artist, dash, rest = title.partition(" - ")

    return (rest, artist) if dash else (title, (info.get("uploader") or "").removesuffix(" - Topic"))


def read_spotify(page):
    """Title, artist, seconds and cover from the page of Spotify's embedded player."""
    found = re.search(r'<script id="__NEXT_DATA__"[^>]*>(.*?)</script>', page, re.S)

    try:
        song = json.loads(found[1])["props"]["pageProps"]["state"]["data"]["entity"]
        covers = song.get("visualIdentity", {}).get("image", [])

        return song["name"], song["artists"][0]["name"], song["duration"] / 1000, covers[0]["url"] if covers else None
    except (TypeError, KeyError, IndexError):
        raise Refused("Spotify has no song at that link.")


def closest(entries, length):
    """The best search hit of the right length: lyrics are timed for that one. Under 4 seconds off, YouTube's order counts."""
    entries = [entry for entry in entries if entry.get("duration")]
    best = min(entries, key=lambda entry: max(4, abs(entry["duration"] - length)), default=None)

    if not best or abs(best["duration"] - length) > 15:
        raise Refused("This song was not found on YouTube.")

    return best["id"]


def convert(route, folder):
    site, song = route.split("/")
    options = {
        "format": "bestaudio/best",
        "js_runtimes": {"deno": {}, "node": {}},
        "noplaylist": True,
        "noprogress": True,
        "outtmpl": str(folder / "source.%(ext)s"),
        "quiet": True,
        "socket_timeout": 15,
    }
    title = artist = cover = None

    if site == "spotify":
        title, artist, length, cover = read_spotify(fetch(f"https://open.spotify.com/embed/track/{song}").decode())

        with yt_dlp.YoutubeDL({**options, "extract_flat": True}) as search:
            song = closest(search.extract_info(f"ytsearch8:{artist} {title}", download=False)["entries"], length)

    with yt_dlp.YoutubeDL(options) as loader:
        info = loader.extract_info(f"https://www.youtube.com/watch?v={song}", download=False)

        if not info.get("duration") or info["duration"] > LONGEST:
            raise Refused(f"Only songs up to {LONGEST // 60} minutes can be downloaded.")

        info = loader.process_ie_result(info, download=True)

    if not title:
        title, artist = names(info)

    inputs, picture = ["-i", info["requested_downloads"][0]["filepath"]], []

    try:
        (folder / "cover.jpg").write_bytes(fetch(cover or f"https://i.ytimg.com/vi/{song}/mqdefault.jpg"))
        inputs += ["-i", str(folder / "cover.jpg")]
        picture = ["-map", "1:v", "-c:v", "copy", "-disposition:v", "attached_pic"]
    except OSError:
        pass  # a song without a cover is still a song

    done = folder / "song.mp3"
    subprocess.run(
        [FFMPEG, "-v", "error", "-nostdin", *inputs, "-map", "0:a:0", *picture, "-map_metadata", "-1", "-b:a", "192k",
         "-id3v2_version", "3", "-metadata", f"title={title}", "-metadata", f"artist={artist}", str(done)],
        check=True, timeout=120,
    )

    return done.read_bytes()


class Handler(BaseHTTPRequestHandler):
    def answer(self, status, kind, body):
        self.send_response(status)
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        route = ROUTE.fullmatch(self.path)

        if not route:
            return self.answer(404, "text/plain", b"That is not a link to one song.")

        if not SLOTS.acquire(blocking=False):
            return self.answer(503, "text/plain", b"The converter is busy. Try again in a minute.")

        try:
            with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
                song = convert(route[1], Path(folder))
        except Refused as why:
            return self.answer(422, "text/plain", str(why).encode())
        except Exception:
            traceback.print_exc()
            return self.answer(502, "text/plain", b"This song could not be converted. It may be private or blocked.")
        finally:
            SLOTS.release()

        self.answer(200, "audio/mpeg", song)


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8787
    print(f"Music converter on http://127.0.0.1:{port}")
    ThreadingHTTPServer(("127.0.0.1", port), Handler).serve_forever()
