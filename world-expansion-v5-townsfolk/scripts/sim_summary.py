"""print the headless Godot sim report (work/godot_test/<report>.json)"""
import json, sys
d = json.load(open(sys.argv[1]))
for w, s in d['windows'].items():
    print('=== window', w, 's')
    print(' min NPC-NPC (non-partners):', s['min_npc_npc'])
    print(' min NPC-player:', s['min_npc_player'])
    print(' meetings:', s['meetings'])
    print(' partners min:', {k: v['d'] for k, v in s['partners_min'].items()})
    print(' closest pairs:', sorted(((v['d'], k, v['t']) for k, v in s['per_pair_min'].items()))[:6])
    print(' stats:', {k: v for k, v in s['npc_stats'].items() if any(v.values())})
    print(' walked:', {k: round(v, 1) for k, v in s['walked_m'].items()})
    print(' max_y:', {k: round(v, 2) for k, v in s['max_height'].items()})
    print(' falls:', s['falls'][:5], 'events:', len(s['events']))
    print(' wait timeouts:', [e for e in s['events'] if e[1] == 'wait_timeout'])
