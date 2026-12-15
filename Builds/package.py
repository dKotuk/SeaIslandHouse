"""Pack the two exported executables with their documentation and engine licenses."""
from pathlib import Path
import hashlib
import zipfile

root = Path(__file__).resolve().parent
sums = []
for system, suffix in [('Linux', 'x86_64'), ('Windows', 'exe')]:
    folder = root / system
    binary = folder / ('SeaIslandHouse.' + suffix)
    destination = folder / f'SeaIslandHouse-{system}-x86_64.zip'
    with zipfile.ZipFile(destination, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for path in (binary, root / 'GODOT-LICENSES.txt', root / 'README.md'):
            z.write(path, 'SeaIslandHouse/' + path.name)
    with zipfile.ZipFile(destination) as z:
        if z.testzip() is not None:
            raise RuntimeError(f'Corrupt archive: {destination}')
    sums.append(hashlib.sha256(destination.read_bytes()).hexdigest() + '  ' + destination.relative_to(root).as_posix())
(root / 'SHA256SUMS.txt').write_text('\n'.join(sums) + '\n', encoding='utf-8')
