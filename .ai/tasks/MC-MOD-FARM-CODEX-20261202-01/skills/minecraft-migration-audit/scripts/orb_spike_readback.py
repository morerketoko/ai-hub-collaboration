"""Count orbs, clumped XP units, and drops in the isolated paired-cell TEST after save."""
import argparse
from collections import Counter
from pathlib import Path

import nbtlib
from mc_blueprint import Region


def audit(world, origin):
    x, y, z = origin
    scores = nbtlib.load(world/'data/scoreboard.dat')['data']['PlayerScores']
    print('Counters:',{str(row['Name']):int(row['Score']) for row in scores if row['Objective']=='xpAudit'})
    regions, entities = {}, []
    for cx in range(x//16,(x+30)//16+1):
        for cz in range(z//16,(z+4)//16+1):
            key = cx>>5, cz>>5
            if key not in regions:
                path = world/'entities'/('r.%d.%d.mca'%key)
                regions[key] = Region(path) if path.exists() else None
            if regions[key]:
                entities.extend((regions[key].chunk(cx,cz) or {}).get('Entities',[]))
    for index in range(-1,6):
        low, high = (0,5) if index<0 else (8+index*4,11+index*4)
        group = [e for e in entities if x+low<=e['Pos'][0]<x+high and y<=e['Pos'][1]<y+7 and z<=e['Pos'][2]<z+(5 if index<0 else 3)]
        orbs = [e for e in group if e['id']=='minecraft:experience_orb']
        ledger, drops = Counter(),Counter()
        for orb in orbs:
            if orb.get('clumpedMap'):
                ledger.update({int(k):int(v) for k,v in orb['clumpedMap'].items()})
            else:
                ledger[int(orb['Value'])] += int(orb.get('Count',1))
        for ent in group:
            if ent['id']=='minecraft:item':
                drops[ent['Item']['id']] += ent['Item']['count']
        survivors=[e['Health'] for e in group if e['id']=='minecraft:skeleton' and f'fixture_{index}' in e.get('Tags',[])]
        print('cell',index,'orbs',len(orbs),'denominations',dict(ledger),'xp',sum(k*v for k,v in ledger.items()),'health',survivors,'drops',dict(drops))


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('world',type=Path)
    parser.add_argument('origin',nargs=3,type=int)
    args=parser.parse_args()
    audit(args.world,args.origin)
