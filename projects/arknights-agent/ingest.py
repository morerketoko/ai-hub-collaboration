"""Pinned normal-stage importer; no device or account access."""
import hashlib
import json
import math
from pathlib import Path
from urllib.request import urlopen


DATA = Path(__file__).resolve().parent / 'data'


def require(condition, message):
    if not condition:
        raise ValueError(message)


def natural(value, label):
    require(type(value) is int and value >= 0, label)
    return value


def seconds(value):
    require(type(value) in (int, float) and math.isfinite(value) and value >= 0, 'invalid relative delay')
    return value


def pos(obj, width, height):
    col, row = natural(obj['col'], 'column'), natural(obj['row'], 'row')
    require(col < width and row < height, 'point outside grid')
    return [col, row]


def tile(stage, point):
    col, row = pos(dict(col=point[0], row=point[1]), stage['width'], stage['height'])
    return stage['legend'][stage['grid'][stage['height'] - 1 - row][col]]


def locked(raw, descriptor):
    path, size, oid, sha = descriptor
    require(len(raw) == size and hashlib.sha256(raw).hexdigest() == sha and
            hashlib.sha1(b'blob ' + str(size).encode() + b'\0' + raw).hexdigest() == oid,
            'source identity mismatch: ' + path)
    return json.loads(raw)


def load_inputs(lock, folder=None):
    docs = {}
    for name, desc in lock['sources'].items():
        if folder is not None:
            raw = (folder / (name + '.json')).read_bytes()
        else:
            url = 'https://raw.githubusercontent.com/{}/{}/{}'.format(lock['repository'], lock['commit'], desc[0])
            with urlopen(url, timeout=30) as response:
                raw = response.read(desc[1] + 1)
        docs[name] = locked(raw, desc)
    return docs


def defined(fields, key):
    box = fields.get(key) or {}
    return box.get('m_value') if box.get('m_defined') is True else None


def enemy(enemy_id, ref, database):
    fields = dict(hp='maxHp', atk='atk', def_='def', res='magicResistance', speed='moveSpeed', weight='massLevel')
    level = ref['level'] if ref else None
    result = dict(id=enemy_id, level=level, name=None, attack_mode=None, motion=None, damage_type=None,
                  abilities=None, status='unresolved', **{key.rstrip('_'): None for key in fields})
    if not ref or ref.get('useDb') is not True or ref.get('overwrittenData') or level != 0:
        return result
    matches = [row for row in database.get(enemy_id, []) if row['level'] == level]
    if len(matches) != 1:
        return result
    data = matches[0]['enemyData']
    result.update(status='base-record', name=defined(data, 'name'), attack_mode=defined(data, 'applyWay'),
                  motion=defined(data, 'motion'))
    for key, source in fields.items():
        result[key.rstrip('_')] = defined(data.get('attributes') or {}, source)
    return result


def normalize(lock, stage, index, enemies):
    ident = lock['selector']
    info = index['stages'][ident]
    require(info['stageId'] == ident and info['difficulty'] == 'NORMAL' and info['stageType'] == 'MAIN', 'ordinary stage required')
    level_path = 'zh_CN/gamedata/levels/' + info['levelId'].lower() + '.json'
    require(level_path == lock['sources']['stage'][0], 'index points to different stage')
    require(not any(stage.get(key) for key in ('branches', 'extraRoutes', 'globalBuffs', 'optionalRunes')), 'unsupported level mechanics')
    require(all(rune['difficultyMask'] == 'FOUR_STAR' for rune in stage.get('runes') or []), 'unsupported normal modifier')
    board, options = stage['mapData'], stage['options']
    require(not any(board.get(key) for key in ('blockEdges', 'effects', 'layerRects')), 'unsupported map geometry')
    matrix = board['map']
    require(bool(matrix) and bool(matrix[0]), 'empty map')
    height, width = len(matrix), len(matrix[0])
    legend, grid = [], []
    for row in matrix:
        require(len(row) == width, 'ragged map')
        cells = []
        for number in row:
            require(natural(number, 'tile index') < len(board['tiles']), 'bad tile index')
            spec = board['tiles'][number]
            require(not spec.get('effects') and not spec.get('blackboard') and spec['playerSideMask'] == 'ALL', 'unsupported tile condition')
            entry = [spec[key] for key in ('tileKey', 'buildableType', 'passableMask', 'heightType')]
            if entry not in legend:
                legend.append(entry)
            cells.append(legend.index(entry))
        grid.append(cells)
    facts = dict(id=ident, code=info['code'], title=info['name'], mode='NORMAL', width=width, height=height,
                 grid=grid, legend=legend, options={key: options.get(key) for key in ('initialCost','maxCost','characterLimit','maxLifePoint')},
                 occupied=[], unavailable=[pos(place,width,height) for place in stage['tilesDisallowToLocate'] or []])
    for category in ('tokenInsts','characterInsts'):
        for item in (stage.get('predefines') or {}).get(category) or []:
            facts['occupied'].append(pos(item['position'], width, height))
    used, enemy_ids, waves = set(), set(), []
    for wave in stage['waves']:
        require(not wave.get('advancedWaveTag'), 'unsupported wave condition')
        fragments = []
        for fragment in wave['fragments']:
            spawns, cues = [], []
            for act in fragment['actions']:
                kind = act['actionType']
                if kind in ('STORY','PREVIEW_CURSOR'):
                    cues.append(kind)
                    continue
                require(kind == 'SPAWN' and act['managedByScheduler'] is True and
                        act['randomType'] == act['refreshType'] == 'ALWAYS' and not any(act.get(key) for key in
                        ('hiddenGroup','randomSpawnGroupKey','randomSpawnGroupPackKey','blockFragment','dontBlockWave',
                         'forceBlockWaveInBranch','isUnharmfulAndAlwaysCountAsKilled')), 'unsupported conditional/action semantics')
                count = natural(act['count'], 'spawn count')
                require(count > 0 and isinstance(act['key'],str) and act['key'], 'empty spawn')
                route = natural(act['routeIndex'], 'route index')
                require(route < len(stage['routes']), 'unknown route')
                spawns.append([act['key'],route,count,seconds(act['preDelay']),seconds(act['interval'])])
                used.add(route)
                enemy_ids.add(act['key'])
            fragments.append(dict(delay=seconds(fragment['preDelay']), cues=cues, spawns=spawns))
        waves.append(dict(before=seconds(wave['preDelay']), after=seconds(wave['postDelay']),
                          next_wait_limit=wave['maxTimeWaitingForNextWave'], fragments=fragments))
    routes = []
    for key in sorted(used):
        route = stage['routes'][key]
        require(route['motionMode'] == 'WALK' and not any(any(offset.values()) for offset in
                (route['spawnRandomRange'],route['spawnOffset'])), 'unsupported movement')
        start, goal = [pos(route[field],width,height) for field in ('startPosition','endPosition')]
        require(tile(facts,start)[0]=='tile_start' and tile(facts,goal)[0]=='tile_end', 'endpoint/map frame mismatch')
        steps = []
        for step in route['checkpoints'] or []:
            require(step['type'] == 'MOVE' and not step['randomizeReachOffset'] and not any(step['reachOffset'].values())
                    and step['reachDistance'] == 0, 'unsupported checkpoint')
            location = pos(step['position'],width,height)
            require(tile(facts,location)[2]=='ALL', 'checkpoint not ground-passable')
            steps.append(['MOVE',location,seconds(step['time'])])
        routes.append(dict(index=key, start=start, goal=goal, steps=steps, motion='WALK', diagonal=route['allowDiagonalMove']))
    refs = {row['id']:row for row in stage['enemyDbRefs']}
    require(len(refs)==len(stage['enemyDbRefs']), 'duplicate enemy reference')
    db = {}
    for row in enemies['enemies']:
        if row['Key'] in enemy_ids:
            require(row['Key'] not in db, 'duplicate enemy database ID')
            db[row['Key']] = row['Value']
    facts.update(routes=routes,waves=waves,enemies=[enemy(key,refs.get(key),db) for key in sorted(enemy_ids)])
    return dict(schema=1,provenance=dict(repository=lock['repository'],commit=lock['commit'],selector=ident,
                blobs={key:desc[2] for key,desc in lock['sources'].items()}),stage=facts)


def serialize(bundle):
    return json.dumps(bundle,ensure_ascii=False,sort_keys=True,separators=(',',':')) + '\n'
