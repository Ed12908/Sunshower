"""Generate the tiny Iris entry points and a deterministic drag-and-drop pack."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

root = Path(__file__).resolve().parents[1]
shaders = root/'shaders'
programs = {
    'gbuffers_basic': ('simple', ''),
    'gbuffers_textured': ('simple', 'TEXTURED'),
    'gbuffers_textured_lit': ('simple', 'TEXTURED PARTICLES'),
    'gbuffers_weather': ('simple', 'TEXTURED PARTICLES WEATHER'),
    'gbuffers_skybasic': ('sky', ''),
    'gbuffers_terrain': ('surface', 'TERRAIN'),
    'gbuffers_block': ('surface', 'ENTITY'),
    'gbuffers_entities': ('surface', 'ENTITY'),
    'gbuffers_hand': ('surface', 'HAND'),
    'gbuffers_water': ('surface', 'TERRAIN WATER'),
    'gbuffers_damagedblock': ('simple', 'TEXTURED'),
    'final': ('final', ''),
}
for folder, dimension in [('world0','OVERWORLD'), ('world-1','NETHER'), ('world1','END')]:
    base = shaders/folder
    base.mkdir(exist_ok=True)
    passes = programs.copy()
    if dimension == 'OVERWORLD':
        passes.update(shadow=('shadow',''),shadow_solid=('shadow','SOLID'), deferred=('deferred',''))
    for name, (source,flags) in passes.items():
        for suffix in ['vsh','fsh']:
            stage = 'full' if source in ('deferred','final') and suffix == 'vsh' else source
            pre = '#version 330 compatibility\n'
            pre += ''.join(f'#define {key}\n' for key in [dimension]+flags.split())
            (base/f'{name}.{suffix}').write_text(pre+f'#include "/lib/{stage}.{suffix}"\n')
out = root/'Sunshower.zip'
with ZipFile(out,'w') as arc:
    arc.writestr(ZipInfo('LICENSE'), (root/'LICENSE').read_bytes(), compress_type=ZIP_DEFLATED)
    for p in sorted(shaders.rglob('*')):
        if p.is_file() and not p.name.startswith('.'):
            arc.writestr(ZipInfo(p.relative_to(root).as_posix()),p.read_bytes(),compress_type=ZIP_DEFLATED)
    if (root/'PACK.md').exists():
        arc.writestr(ZipInfo('README.md'), (root/'PACK.md').read_bytes(),compress_type=ZIP_DEFLATED)
print(out, out.stat().st_size, 'bytes')
