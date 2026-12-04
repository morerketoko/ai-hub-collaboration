"""Deterministic, role-only proposals for a static map; no executor."""
from collections import Counter, defaultdict

from ingest import require, tile


def anchors(route):
    return tuple(tuple(point) for point in (route['start'], *(step[1] for step in route['steps']), route['goal']))


def analyze(bundle):
    stage = bundle['stage']
    routes = {route['index']: route for route in stage['routes']}
    ranks, enemies, lane_counts = Counter(), {row['id']:row for row in stage['enemies']}, Counter()
    fragments, action_rows, arrivals = [], 0, defaultdict(set)
    for wave_index, wave in enumerate(stage['waves']):
        for index, fragment in enumerate(wave['fragments']):
            count = 0
            for ident, route, amount, _, _ in fragment['spawns']:
                require(route in routes and ident in enemies, 'broken normalized join')
                ranks[ident] += amount
                arrivals[ident].add((wave_index + 1,index + 1))
                lane_counts[anchors(routes[route])] += amount
                count += amount
                action_rows += 1
            fragments.append((wave_index + 1,index + 1,fragment['delay'],count,fragment['cues']))
    goals = {lane[-1] for lane in lane_counts}
    shared = set.intersection(*(set(lane[1:-1]) for lane in lane_counts)) if lane_counts else set()
    occupied = {tuple(point) for point in stage['occupied'] + stage['unavailable']}
    melee = [point for point in shared - occupied if tile(stage,point)[1] in ('MELEE','ALL')]
    distance = lambda first,second: abs(first[0]-second[0])+abs(first[1]-second[1])
    block = min(melee,key=lambda point:(sum(distance(point,goal) for goal in goals),point)) if melee else None
    supports = [(col,row) for row in range(stage['height']) for col in range(stage['width'])
                if (col,row) not in occupied and tile(stage,(col,row))[1] in ('RANGED','ALL') and (col,row)!=block]
    support = min(supports,key=lambda point:(distance(point,block),point)) if block and supports else None
    peak_def = max((row for row in enemies.values() if row['def'] is not None),
                   key=lambda row:(row['def'],row['id']), default=None)
    peak_atk = max((row for row in enemies.values() if row['atk'] is not None),
                   key=lambda row:(row['atk'],row['id']), default=None)
    return dict(total=sum(ranks.values()), counts=ranks, lanes=lane_counts, goals=sorted(goals),
                fragments=fragments, action_rows=action_rows, block=block, support=support, peak_def=peak_def,
                peak_atk=peak_atk, arrivals=arrivals,
                ranged=sum(ranks[key] for key,row in enemies.items() if row['attack_mode']=='RANGED'),
                unresolved=sorted(key for key,row in enemies.items() if row['status']!='base-record'))


def draft_plan(bundle):
    facts, result = bundle['stage'], analyze(bundle)
    actions = []
    def offer(kind, role, position, trigger, expected, confirm, abort):
        actions.append(dict(kind=kind, role=role, operator_id=None, tile=list(position) if position else None,
                            facing=None, trigger=trigger, expected_effect=expected, confirm=confirm, abort=abort))
    if result['block']:
        offer('deploy','ground-block',result['block'],'Before first contact, confirm card, DP, block count and free tile.',
              'Hold the common marked approach.','Observe the intended ally and stopped enemies.','Occupied, unaffordable or leaking: pause and reassess.')
    if result['support']:
        offer('deploy','ranged-support',result['support'],'After the blocker is present, verify card, DP, facing and effective range.',
              'Support the common approach.','Observe actual target coverage and frontline health.','No coverage or unsafe placement: withhold.')
    if result['block']:
        offer('skill','frontline-or-support',None,'Only if a real unit is ready and a dangerous group is approaching.',
              'Reduce pressure on the blocker.','Observe skill activation and subsequent enemy/ally state.','Unknown skill, readiness or effect: withhold.')
    else:
        offer('wait','observer',None,'No shared deployable marked tile.','Avoid ungrounded single-choke advice.',
              'Re-observe lane coverage.','Do not deploy from this proposal.')
    return dict(record='action_plan',schema=1,stage_id=facts['id'],source_commit=bundle['provenance']['commit'],
                executable=False,authority='none',actions=actions)


def brief(bundle):
    stage, summary = bundle['stage'], analyze(bundle)
    lines = [f"{stage['code']} {stage['title']} · {stage['mode']} · 静态简报（不是通关记录）",
             f"来源：{bundle['provenance']['repository']}@{bundle['provenance']['commit']}",
             f"[事实] 地图 {stage['width']}×{stage['height']}；(0,0) 左下。初始 DP {stage['options']['initialCost']}；部署上限 {stage['options']['characterLimit']}；初始关卡生命参数 {stage['options']['maxLifePoint']}。",
             f"[事实] {len(stage['waves'])} 波，{len(summary['fragments'])} 个片段，{summary['action_rows']} 条生成指令，合计 {summary['total']} 个脚本生成单位。"]
    for wave, part, delay, count, cues in summary['fragments']:
        lines.append(f"  W{wave}/F{part}：片段前延迟 {delay:g}s，生成 {count}；提示事件 {','.join(cues) or '无'}。")
    lines.append('[事实] 生成路线（合并坐标序列相同的线路，不合并生成指令）：')
    for lane, count in sorted(summary['lanes'].items()):
        lines.append('  '+' → '.join(map(str,lane))+f'：{count} 个。')
    for row in stage['enemies']:
        lines.append(f"  {row['name'] or row['id']} ×{summary['counts'][row['id']]}：HP={row['hp']}，ATK={row['atk']}，DEF={row['def']}，RES={row['res']}，攻击距离类别={row['attack_mode'] or '未知'}。")
    peak = summary['peak_def']
    if peak:
        lines.append(f"[推断] 已知敌人中 {peak['name'] or peak['id']} 的 DEF 最高（{peak['def']}）；可比较术伤与物伤方案，不据此断言谁能击杀。")
    heavy = summary['peak_atk']
    if heavy:
        intervals = ', '.join(f'W{wave}/F{part}' for wave,part in sorted(summary['arrivals'][heavy['id']]))
        lines.append(f"[推断] {heavy['name'] or heavy['id']} 的已知 ATK 最高（{heavy['atk']}）；生成片段 {intervals}。在对应来敌进入阻挡位前核对治疗或技能余量，不把生成时间等同接敌时间。")
    lines.append(f"[推断] 已知远程类别生成 {summary['ranged']} 个；后排需要检查敌方覆盖和恢复能力。")
    block, support = summary['block'], summary['support']
    if block:
        lines.append(f"[草案/部署] 入口第一批进入防线前：优先在 {block} 候选地面格安排阻挡。这是各已用路线共有的标记点；须实测卡费、阻挡数、占用与存活。")
    else:
        lines.append('[草案/等待] 没有合法的共用地面标记点，不提出单点封线。')
    if support:
        lines.append(f"[草案/部署] 阻挡成立后，尝试在 {support} 配置持续输出或治疗。这是邻近可部署格，朝向与攻击范围必须用实际干员核对。")
    lines.append('[草案/技能] 仅当观测到敌群积压且技能可用时考虑释放；若阵线失守，暂停复核。没有替补与安全交接证据时不建议撤退。')
    if summary['unresolved']:
        lines.append('[未知] 无可核定属性的敌人：'+', '.join(summary['unresolved']))
    lines.append('[未知] 无账号编队、实时 DP、精确走线/到达时间、部署后仇恨、伤害类型或击杀证据；不会输出像素坐标或游戏指令。')
    return '\n'.join(lines)
