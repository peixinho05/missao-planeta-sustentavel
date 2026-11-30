import json
import struct
from pathlib import Path
root = Path(__file__).resolve().parents[1]
paths = sorted((root / 'game/assets/models').glob('*.glb'))
assert len(paths) >= 5, 'Lote inicial de modelos ausente'
for path in paths:
    data = path.read_bytes()
    size = struct.unpack_from('<I', data, 12)[0]
    model = json.loads(data[20:20+size])
    for material in model.get('materials', []):
        color = material.get('pbrMetallicRoughness', {}).get('baseColorFactor', [1, 1, 1, 1])
        if material['name'] in ('red', 'green', 'brown', 'blue', 'cream'):
            assert max(color[:3]) - min(color[:3]) > 0.1, f'{path.name}: material {material["name"]} sem cor: {color}'
print('PASS: materiais coloridos nos GLBs')
