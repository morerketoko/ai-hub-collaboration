import copy
import hashlib
import json
import unittest
from unittest.mock import patch

try:
    from jsonschema import Draft202012Validator
except ImportError:
    Draft202012Validator = None

from analyze import analyze, brief, draft_plan
from ingest import DATA, defined, enemy, locked, normalize, tile
from stage import read_fixture


def raw_fixture():
    source_lock = dict(selector='tiny',repository='example/synthetic',commit='0'*40,
                       sources={'stage':['zh_CN/gamedata/levels/tiny.json',0,'1'*40,'0'*64]})
    index = {'stages':{'tiny':dict(stageId='tiny',code='X',name='synthetic',stageType='MAIN',difficulty='NORMAL',levelId='tiny')}}
    specs = [dict(tileKey=kind,buildableType=build,passableMask=walk,heightType='LOWLAND',playerSideMask='ALL')
             for kind,build,walk in [('tile_start','NONE','ALL'),('tile_end','NONE','ALL'),
                                     ('tile_road','MELEE','ALL'),('tile_wall','RANGED','FLY_ONLY')]]
    pose = lambda col,row:dict(col=col,row=row)
    route = dict(startPosition=pose(0,0),endPosition=pose(2,0),motionMode='WALK',allowDiagonalMove=False,
                 spawnOffset={},spawnRandomRange={},checkpoints=[dict(type='MOVE',position=pose(1,0),time=0,
                          randomizeReachOffset=False,reachOffset={},reachDistance=0)])
    spawn = dict(actionType='SPAWN',managedByScheduler=True,key='unknown',count=2,routeIndex=0,preDelay=1,interval=3,
                 randomType='ALWAYS',refreshType='ALWAYS',blockFragment=False)
    level = dict(options={},mapData={'map':[[3,3,3],[0,2,1]],'tiles':specs},routes=[route],
                 tilesDisallowToLocate=[],enemyDbRefs=[],waves=[dict(preDelay=0,postDelay=0,maxTimeWaitingForNextWave=-1,
                 fragments=[dict(preDelay=2,actions=[{'actionType':'PREVIEW_CURSOR'},spawn])])])
    return source_lock,level,index,{'enemies':[]}


class StageTest(unittest.TestCase):
    def test_asymmetric_map_and_frame(self):
        data = normalize(*raw_fixture())['stage']
        self.assertEqual(tile(data,(0,0))[0],'tile_start')
        self.assertEqual(tile(data,(0,1))[0],'tile_wall')
        self.assertEqual(data['routes'][0]['goal'],[2,0])
        for point in ((-1,0),(0,2),(True,0)):
            with self.assertRaises(ValueError): tile(data,point)

    def test_invalid_geometry(self):
        for defect in ('flip','index','ragged','edge','off-map','checkpoint'):
            args=raw_fixture(); level=args[1]; board=level['mapData']
            if defect=='flip': board['map'].reverse()
            if defect=='index': board['map'][1][1]=-1
            if defect=='ragged': board['map'][0].pop()
            if defect=='edge': board['blockEdges']=[{}]
            if defect=='off-map': level['routes'][0]['endPosition']['col']=3
            if defect=='checkpoint': level['routes'][0]['checkpoints'][0]['position']['row']=1
            with self.subTest(defect=defect), self.assertRaises(ValueError): normalize(*args)

    def test_schedule_keeps_local_delays_and_excludes_preview(self):
        doc=normalize(*raw_fixture()); stage=doc['stage']; frag=stage['waves'][0]['fragments'][0]
        self.assertEqual(frag,{'delay':2,'cues':['PREVIEW_CURSOR'],'spawns':[['unknown',0,2,1,3]]})
        self.assertEqual(analyze(doc)['total'],2)
        self.assertEqual(analyze(doc)['unresolved'],['unknown'])
        self.assertIsNone(stage['options']['initialCost'])

    def test_unresolved_or_undefined_is_not_zero(self):
        self.assertIsNone(defined({'atk':{'m_defined':False,'m_value':0}},'atk'))
        self.assertEqual(defined({'atk':{'m_defined':True,'m_value':0}},'atk'),0)
        record={'name':{'m_defined':True,'m_value':'fake'},'attributes':{}}
        records={'x':[{'level':0,'enemyData':record}]}
        for ref in (None,dict(useDb=False,level=0),dict(useDb=True,level=1),dict(useDb=True,level=0,overwrittenData={'attributes':{}})):
            with self.subTest(ref=ref): self.assertEqual(enemy('x',ref,records)['status'],'unresolved')
        row=enemy('x',dict(useDb=True,level=0),records)
        self.assertIsNone(row['hp']); self.assertIsNone(row['damage_type']); self.assertIsNone(row['abilities'])

    def test_bad_actions_and_branch_fail_closed(self):
        for field,value in [('count',0),('count',True),('routeIndex',1),('actionType','ACTIVATE'),('preDelay',-1),
                            ('interval',float('nan')),('hiddenGroup','conditional'),('randomType','RANDOM')]:
            args=raw_fixture(); args[1]['waves'][0]['fragments'][0]['actions'][1][field]=value
            with self.subTest(field=field,value=value), self.assertRaises(ValueError): normalize(*args)
        for field in ('branches','globalBuffs','extraRoutes'):
            args=raw_fixture(); args[1][field]=[{}]
            with self.assertRaises(ValueError): normalize(*args)

    def test_index_cannot_mix_challenge_or_level(self):
        for key,value in [('difficulty','FOUR_STAR'),('stageType','ACTIVITY'),('levelId','other')]:
            args=raw_fixture(); args[2]['stages']['tiny'][key]=value
            with self.assertRaises(ValueError): normalize(*args)

    def test_predefined_and_forbidden_placement(self):
        for occupied in (False,True):
            args=raw_fixture(); place=dict(row=0,col=1)
            if occupied: args[1]['predefines']={'tokenInsts':[{'position':place}]}
            else: args[1]['tilesDisallowToLocate']=[place]
            result=analyze(normalize(*args)); self.assertIsNone(result['block']); self.assertIsNone(result['support'])

    def test_route_counts_change_plan(self):
        args=raw_fixture(); level=args[1]; other=copy.deepcopy(level['routes'][0]); other['checkpoints']=[]
        level['routes'].append(other); actions=level['waves'][0]['fragments'][0]['actions']
        actions.append(actions[-1]|{'routeIndex':1,'count':1})
        info=analyze(normalize(*args)); self.assertEqual(info['total'],3); self.assertIsNone(info['block'])

    def test_integrity_checks_size_git_blob_and_sha256(self):
        raw=b'{}'; desc=['fake.json',2,hashlib.sha1(b'blob 2\0{}').hexdigest(),hashlib.sha256(raw).hexdigest()]
        self.assertEqual(locked(raw,desc),{})
        for index,value in ((1,3),(2,'0'*40),(3,'f'*64)):
            copy_desc=list(desc); copy_desc[index]=value
            with self.assertRaises(ValueError): locked(raw,copy_desc)
        with self.assertRaises(ValueError): locked(b'[]',desc)

    def test_snapshot_facts_and_boundaries_offline(self):
        lock=json.loads((DATA/'source-lock.json').read_bytes())
        with patch('ingest.urlopen',side_effect=AssertionError('network access')):
            data=read_fixture(lock); result=analyze(data); text=brief(data)
        self.assertEqual((data['stage']['width'],data['stage']['height']),(11,7))
        self.assertEqual((result['total'],result['action_rows'],len(result['lanes']),len(result['counts'])),(41,24,4,6))
        self.assertEqual([row[3] for row in result['fragments']],[0,7,4,4,16,10])
        self.assertEqual((result['block'],result['ranged'],result['peak_def']['def']),((2,3),4,250))
        self.assertEqual((result['peak_atk']['id'],result['peak_atk']['atk']),('enemy_1030_wteeth',500))
        self.assertEqual(tile(data['stage'],result['support'])[1],'RANGED')
        self.assertEqual(result['unresolved'],[])
        self.assertIn('[未知]',text); self.assertIn('[草案/部署]',text)
        with self.assertRaises(ValueError): read_fixture(lock|{'commit':'0'*40})

    def test_proposal_cannot_gain_authority(self):
        args=raw_fixture(); data=normalize(*args); plan=draft_plan(data)
        self.assertIs(plan['executable'], False); self.assertEqual(plan['authority'],'none')
        self.assertEqual([a['kind'] for a in plan['actions']],['deploy','deploy','skill'])
        self.assertTrue(all(a['confirm'] and a['abort'] and a['operator_id'] is None for a in plan['actions']))
        args[1]['tilesDisallowToLocate']=[{'col':1,'row':0}]
        self.assertEqual([a['kind'] for a in draft_plan(normalize(*args))['actions']],['wait'])

    @unittest.skipIf(Draft202012Validator is None,'optional jsonschema package unavailable')
    def test_extension_envelopes(self):
        schema=json.loads((DATA/'extensions.schema.json').read_bytes())
        Draft202012Validator.check_schema(schema)
        validator=Draft202012Validator(schema)
        plan=draft_plan(normalize(*raw_fixture()))
        validator.validate(plan)
        self.assertFalse(validator.is_valid(plan|{'executable':True}))
        self.assertFalse(validator.is_valid(plan|{'authority':'execute'}))
        self.assertFalse(validator.is_valid(plan|{'actions':[plan['actions'][0]|{'tile':None}]}))
        build={key:None for key in ('elite','level','potential','trust','module_id','module_level')}
        operator=dict(record='operator',operator_id='fixture',profession=None,rarity=None,build=build,stats={},
                      talent_ids=None,skills=None,range_offsets=[[-1,0]],source_ref='synthetic')
        validator.validate(operator)
        self.assertFalse(validator.is_valid(operator|{'rarity':7}))
        battle=dict(record='battle_state',stage_id='tiny',run_id='synthetic-run',frame_id='synthetic-frame',
                    observed_at='2000-01-01T00:00:00Z',phase=None,paused=None,speed_multiplier=None,dp=None,life=None,
                    deployable_cards=None,deployed=None,enemies=None,confidence=None,missing=['dp'])
        validator.validate(battle)
        self.assertFalse(validator.is_valid(battle|{'dp':-1}))


if __name__=='__main__':
    unittest.main()
