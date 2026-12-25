"""Generate one periodic lookup table for clouds and slopes, using the standard library."""
import math
import random
import struct
import zlib
from pathlib import Path

n = 256
rng = random.Random(315)
def noise(size):
    lattice = [[rng.uniform(-1, 1) for x in range(size)] for y in range(size)]
    def row(i):
        v = i * size / n
        f = v % 1
        return int(v), (int(v)+1) % size, f*f*(3-2*f)
    indices = list(map(row, range(n)))
    for a,b,fy in indices:
        line = [v+(w-v)*fy for v,w in zip(lattice[a],lattice[b])]
        for l,r,fx in indices:
            yield line[l]+(line[r]-line[l])*fx

layers = [list(noise(4 << i)) for i in range(6)]
cloud = [sum(v * .62**i for i,v in enumerate(samples)) for samples in zip(*layers)]
height = [sum(v * .52**i for i,v in enumerate(samples)) for samples in zip(*layers[1:])]
def at(x,y):
    return height[y % n * n + x % n]
def to_byte(v):
    return max(0, min(255, round(127.5 + v)))
data = bytearray()
for y in range(n):
    data.append(0)
    for x in range(n):
        data.extend((to_byte(cloud[y*n+x]*55), to_byte((at(x+1,y)-at(x-1,y))*275),
                     to_byte((at(x,y+1)-at(x,y-1))*275)))
def block(header, body):
    return struct.pack('>I',len(body)) + header + body + struct.pack('>I',zlib.crc32(header+body))
output = Path(__file__).resolve().parents[1] / 'shaders' / 'field.png'
output.write_bytes(b'\x89PNG\r\n\x1a\n' + block(b'IHDR',struct.pack('>IIBBBBB',n,n,8,2,0,0,0))
                   + block(b'IDAT',zlib.compress(data,9)) + block(b'IEND',b''))
