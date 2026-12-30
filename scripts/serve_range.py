#!/usr/bin/env python3
"""Static server with HTTP Range support, required by PMTiles."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import os
import sys

class RangeHandler(SimpleHTTPRequestHandler):
    def send_head(self):
        path = self.translate_path(self.path)
        if os.path.isdir(path) or not os.path.isfile(path):
            return super().send_head()
        size = os.path.getsize(path)
        range_header = self.headers.get("Range")
        start, end = 0, size - 1
        status = 200
        if range_header and range_header.startswith("bytes="):
            spec = range_header.split("=", 1)[1]
            left, _, right = spec.partition("-")
            start = int(left) if left else 0
            end = int(right) if right else size - 1
            end = min(end, size - 1)
            status = 206
        length = end - start + 1
        handle = open(path, "rb")
        handle.seek(start)
        self.send_response(status)
        self.send_header("Content-Type", self.guess_type(path))
        self.send_header("Accept-Ranges", "bytes")
        self.send_header("Content-Length", str(length))
        if status == 206:
            self.send_header("Content-Range", f"bytes {start}-{end}/{size}")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.end_headers()
        self._range = (handle, length)
        return handle

    def copyfile(self, source, outputfile):
        handle, length = getattr(self, "_range", (source, None))
        if length is None:
            return super().copyfile(source, outputfile)
        remaining = length
        while remaining > 0:
            chunk = handle.read(min(64 * 1024, remaining))
            if not chunk:
                break
            outputfile.write(chunk)
            remaining -= len(chunk)

if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8193
    directory = sys.argv[2] if len(sys.argv) > 2 else "."
    os.chdir(directory)
    ThreadingHTTPServer(("127.0.0.1", port), RangeHandler).serve_forever()
