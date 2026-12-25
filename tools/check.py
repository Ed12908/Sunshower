"""Compile and link every dimension and preset with glslangValidator before shipping."""
import os
from pathlib import Path
import re
import subprocess
import tempfile
from zipfile import ZipFile

root = Path(__file__).resolve().parents[1]
shaders = root/'shaders'
validator = os.environ.get('GLSLANG', 'glslangValidator')
props = (shaders/'shaders.properties').read_text().splitlines()
profiles = dict(line[8:].split('=',1) for line in props if line.startswith('profile.'))

def expand(source):
    def include(match):
        return expand(shaders/match[1])
    return re.sub(r'^#include "/([^"]+)"',include,source.read_text(),flags=re.M)

def configure(src, flags):
    for flag in flags.split():
        name,eq,value = flag.lstrip('!').partition('=')
        if eq:
            src = re.sub(r'^(#define '+name+r' )\S+',lambda m:m[1]+value,src,flags=re.M)
            src = re.sub(r'^(const (?:int|float) '+name+r' = )[^;]+',lambda m:m[1]+value,src,flags=re.M)
        else:
            prefix = '//' if flag.startswith('!') else ''
            src = re.sub(r'^(?://)?#define '+name+r'$',prefix+'#define '+name,src,flags=re.M)
    return src

with ZipFile(root/'Sunshower.zip') as archive:
    assert archive.testzip() is None
    assert archive.read('LICENSE') == (root/'LICENSE').read_bytes()
    for path in shaders.rglob('*'):
        if path.is_file():
            assert path.read_bytes() == archive.read(path.relative_to(root).as_posix()),path

count = 0
with tempfile.TemporaryDirectory() as d:
    v, f = Path(d)/'a.vert', Path(d)/'a.frag'
    for name,flags in profiles.items():
        for path in sorted(shaders.glob('world*/*.vsh')):
            v.write_text(configure(expand(path), flags))
            f.write_text(configure(expand(path.with_suffix('.fsh')),flags))
            run = subprocess.run([validator,'-l',str(v),str(f)],capture_output=True,text=True)
            if run.returncode:
                raise SystemExit(f'{name} {path}\n{run.stdout}\n{run.stderr}')
            count += 1
print(f'ZIP matches sources. {count} program pairs compiled and linked.')
