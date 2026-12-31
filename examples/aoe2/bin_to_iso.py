#!/usr/bin/env python3
"""从 MODE1/2352 的 .bin 提取 ISO9660 数据轨（每扇区取 2048 字节数据区）。"""
import sys

src, dst = sys.argv[1], sys.argv[2]
SECTOR = 2352
DATA_OFF, DATA_LEN = 16, 2048
with open(src, 'rb') as f, open(dst, 'wb') as o:
    while True:
        sec = f.read(SECTOR)
        if len(sec) < SECTOR:
            break
        o.write(sec[DATA_OFF:DATA_OFF + DATA_LEN])
print('done', dst)
