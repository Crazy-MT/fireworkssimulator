#!/usr/bin/env python3
import errno
import os
import webbrowser
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.error import URLError
from urllib.request import urlopen


os.chdir(Path(__file__).resolve().parent)
address = ("127.0.0.1", 4173)
url = f"http://{address[0]}:{address[1]}/"
try:
    server = ThreadingHTTPServer(address, SimpleHTTPRequestHandler)
except OSError as error:
    if error.errno != errno.EADDRINUSE:
        raise
    # 使用同一个地址，浏览器才能继续读取之前的作品。
    entry = Path("index.html").read_bytes()
    try:
        with urlopen(url, timeout=2) as response:
            already_running = response.read(len(entry) + 1) == entry
    except (OSError, URLError):
        already_running = False
    if not already_running:
        raise SystemExit("端口 4173 正被其他程序使用。请释放端口后重新启动。")
    webbrowser.open(url)
else:
    with server:
        print(f"烟花模拟器已启动  {url}\n按 Control+C 停止。", flush=True)
        webbrowser.open(url)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
