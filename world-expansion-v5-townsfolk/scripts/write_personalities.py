#!/usr/bin/env python3
"""Writes personalities.json + PERSONALITIES.md (one source of truth). Background extras only:
no character knows who the Watcher works for or what he watches for; he is 'the man at the pier end' at most."""
import json, os, sys
ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), '..')
P = [
 dict(id='FishermanOilskin', name='Abel Crane', role='old net-fisherman, mends nets on the east beach',
      temperament='weary, patient, few words; kind under the salt',
      habits=['puffs a clay pipe that is mostly out', 'stops to look at the water when the fog moves', 'counts the tide by the posts'],
      walk='weary heavy trudge: slow, short low steps, stooped, arms hanging (0.42 m/s)',
      idles={'Idle': 'slow breathing, stooped', 'Idle_Pipe': 'lifts the clay pipe, draws, lowers it', 'Idle_Sea': 'turns and stares out to sea'},
      likes_to_talk_to=['WomanBonnet', 'FishermanKnit'],
      dialogue=dict(
        greeting=['Evenin\'.', 'Mind the wet sand.'],
        idle=['Tide keeps its own ledger.', 'Fog came in with the second bell. It\'ll not lift by morning.', 'Forty years on this beach, and it still surprises me.'],
        talk=['Nets came up full of weed and one boot. Not my size.', 'Gulls were shouting over the far rocks since noon. Let them gossip.', 'Wind\'s backing west. Bring your washing in, Martha.'],
        listen=['Aye.', 'Mm.', 'That so.'])),
 dict(id='FishermanKnit', name='Tobias Wren', role='young line-fisherman who works the pier',
      temperament='shy, earnest, cold to the bone; eager to please his betters',
      habits=['hands jammed in his pockets', 'stamps his feet against the cold', 'glances along the pier, then away'],
      walk='hunched, hands in pockets, quick short shuffle, little arm swing (0.63 m/s)',
      idles={'Idle': 'shoulders up against the cold', 'Idle_Sea': 'leans and peers over the water', 'Idle_Stamp': 'stamps one foot, then the other'},
      likes_to_talk_to=['GentlemanTopHat', 'FishermanOilskin'],
      dialogue=dict(
        greeting=['Evening, sir.', 'Cold one, isn\'t it?'],
        idle=['Cod\'s thin this week.', 'Line\'s been tugging at nothing all day.'],
        talk=['I\'ve a fine mackerel for your table, Mr Thorne. Only two Groten.', 'The boards are slick past the lantern, sir. Watch your step.', 'Father says the fog gives back what it takes. Mostly.'],
        listen=['Yes, sir.', 'I\'ll remember, sir.', 'Right you are.'])),
 dict(id='SailorStriped', name='Jack Marlow', role='merchant sailor ashore between voyages',
      temperament='cheerful, boastful, restless on dry land',
      habits=['hitches up his trousers', 'tells tall tales of far ports', 'sways as if the quay were a deck', 'climbs to the cliff top to read the weather'],
      walk='rolling sea-legs gait: wide stance, side-to-side sway, loose swinging arms (0.63 m/s)',
      idles={'Idle': 'weight rolling foot to foot', 'Idle_Hitch': 'hitches his trousers by the belt', 'Idle_Sea': 'shades his eyes and reads the horizon'},
      likes_to_talk_to=['DockWorker', 'GirlPinafore'],
      dialogue=dict(
        greeting=['Ahoy, Ned!', 'Fair winds.'],
        idle=['Ground won\'t stop moving. Never does, ashore.', 'Smell that? Weather by Thursday.'],
        talk=['Seen fog thicker\'n this off the Banks. Ate a biscuit out of it.', 'Ship I came in on is three days late for the next one. Suits me.', 'Tavern says no harpoons inside. I asked about belaying pins.'],
        listen=['Ha! Go on.', 'Never!', 'You don\'t say.'])),
 dict(id='DockWorker', name='Ned Harrow', role='quay porter, carries sacks from the quay to the boathouse',
      temperament='laconic, dogged, dry humour; complains about fees',
      habits=['never sets the sack down if he can help it', 'shrugs the load higher', 'grumbles about the Bureau of Sand'],
      walk='hunched under a sack on his right shoulder, one hand steadying it, slow plodding steps (0.43 m/s)',
      idles={'Idle': 'catches his breath under the load', 'Idle_Shrug': 'shrugs the sack higher on his shoulder'},
      likes_to_talk_to=['SailorStriped', 'FishermanOilskin'],
      dialogue=dict(
        greeting=['Jack.', 'Mind your back.'],
        idle=['My back\'s older than the pier.', 'One more sack. Always one more.'],
        talk=['Bureau of Sand wants two Groten more for the landing. Crabs with ledgers.', 'Boathouse door\'s swollen shut again. Damp gets in everything.', 'Tavern\'s serving that pretend beef again. I\'ll have the bread.'],
        listen=['Hm.', 'If you say so.', 'Tall tale, that.'])),
 dict(id='GentlemanTopHat', name='Mr Josiah Thorne', role='shipping agent and clerk of the harbour office',
      temperament='stiff, punctual, proper; secretly fond of gossip',
      habits=['checks his pocket watch', 'walks with a cane he does not need', 'keeps his free hand behind his back', 'surveys the quay as if inspecting it'],
      walk='stiff, upright, long even strides; the cane swings forward and plants with the opposite foot; no bounce (0.80 m/s)',
      idles={'Idle': 'upright, both hands on the cane', 'Idle_Watch': 'consults his pocket watch', 'Idle_Survey': 'slow look along the quay'},
      likes_to_talk_to=['FishermanKnit', 'WomanBonnet'],
      dialogue=dict(
        greeting=['Good evening.', 'Dreadfully damp.'],
        idle=['Seven minutes past. The bell is slow again.', 'The Times says the packet is overdue.'],
        talk=['Punctuality, Tobias, is the only courtesy the sea respects.', 'I shall take the mackerel. Wrap it in yesterday\'s Times.', 'Do keep to the lit side of the quay after dark, young man.'],
        listen=['Indeed.', 'Quite so.', 'Is that a fact.'])),
 dict(id='WomanBonnet', name='Mrs Martha Pell', role='laundress and fish-seller, mother of Elsie',
      temperament='brisk, sharp-tongued, warm to those she likes; the town\'s best-informed gossip',
      habits=['clutches her shawl tight', 'walks too fast for company', 'counts coins twice', 'keeps an eye out for Elsie'],
      walk='brisk, quick short steps under a long skirt, upright, hands clasping the shawl (0.6 m/s)',
      idles={'Idle': 'hands folded at the shawl', 'Idle_Shawl': 'pulls the shawl tighter, glances about'},
      likes_to_talk_to=['FishermanOilskin', 'GentlemanTopHat'],
      dialogue=dict(
        greeting=['Abel.', 'Evening, Mr Thorne.'],
        idle=['Elsie! Not past the bench, I said!', 'Washing won\'t dry in this. Nothing dries in this.'],
        talk=['The gulls know everything first, and tell it worse.', 'There\'s a bottle come up by the steps. No, I\'d not open it.', 'The baker\'s boy says the tide left a door on the sand. A door, Abel.'],
        listen=['Well!', 'I never.', 'Mm-hm.'])),
 dict(id='GirlPinafore', name='Elsie Pell', role='Martha\'s daughter, about nine; collects shells',
      temperament='curious, chatty, fearless in daylight',
      habits=['skips everywhere', 'fiddles with her pinafore', 'shows everyone what she has found'],
      walk='skipping: a hop on every step, high knees, big arm swing (0.68 m/s)',
      idles={'Idle': 'rocks on her heels', 'Idle_Fidget': 'twists her pinafore, scuffs a foot'},
      likes_to_talk_to=['BoyCap', 'SailorStriped'],
      dialogue=dict(
        greeting=['Pip! Pip, look!', 'Hello!'],
        idle=['This one hums if you hold it to your ear.', 'Mother says not past the bench after the lamp is lit.'],
        talk=['I found a shell with a little face in it.', 'The gulls were all looking the same way. All of them.', 'Who\'s the man at the pier end? He never fishes.'],
        listen=['Really?', 'Liar!', 'Show me!'])),
 dict(id='BoyCap', name='Pip Doyle', role='errand boy and paper boy for the Grey Harbour Times',
      temperament='quick, cheeky, can\'t keep still',
      habits=['darts off in bursts, then stops dead', 'shouts the headlines', 'bets Groten he does not have'],
      walk='darting: fast short steps, leaning forward, sudden bursts and stops (0.96 m/s)',
      idles={'Idle': 'bouncing on his toes', 'Idle_Fidget': 'tugs his cap, looks both ways'},
      likes_to_talk_to=['GirlPinafore', 'DockWorker'],
      dialogue=dict(
        greeting=['Oi, Elsie!', 'Times, sir?'],
        idle=['Times! Grey Harbour Times!', 'Bet you a Groten I can beat the tide to the boathouse.'],
        talk=['Paper says frogs fell on the next town over. Frogs!', 'Don\'t stare at the man at the pier end. He doesn\'t like it. I think.', 'Ned gave me a penny to fetch rope. I fetched two ropes.'],
        listen=['Nah.', 'Swear it?', 'Go on, then.'])),
]
LORE_RULES = ['Background extras: they never name, explain or guess the Watcher\'s employer or what he watches for.',
              'He is at most "the man at the pier end", mentioned vaguely, never approached in dialogue.',
              'Canon spellings: Grey Harbour, Groten, Bureau of Sand, Grey Harbour Times. No PSY-CORP or other anachronistic institutions in extras\' lines.',
              '1840s tone: no modern idioms; lines short and atmospheric (<= ~90 characters).']
out = dict(version='v5', world='The Watcher of Grey Harbour', lore_rules=LORE_RULES, characters=P)
for c in P:
    for k, v in c['dialogue'].items():
        for l in v: assert len(l) <= 95, l
json.dump(out, open(os.path.join(ROOT, 'personalities.json'), 'w'), indent=1, ensure_ascii=False)
md = ['# Grey Harbour townsfolk: personalities (v5)', '',
      'Background extras for *The Watcher of Grey Harbour*. Machine-readable copy: `personalities.json` (used by `godot/townsfolk_manager.gd` for subtitles).', '',
      '**Lore rules:**', ''] + ['- ' + r for r in LORE_RULES] + ['']
for c in P:
    md += ['## %s (`%s`)' % (c['name'], c['id']), '',
           '- **Role:** ' + c['role'], '- **Temperament:** ' + c['temperament'],
           '- **Habits:** ' + '; '.join(c['habits']), '- **Walk:** ' + c['walk'],
           '- **Idles:** ' + '; '.join('`%s_%s` (%s)' % (c['id'], k, v) for k, v in c['idles'].items()),
           '- **Likes to talk to:** ' + ', '.join(next(x['name'] for x in P if x['id'] == i) for i in c['likes_to_talk_to']), '',
           '**Lines**', '']
    for k in ('greeting', 'idle', 'talk', 'listen'):
        md.append('- *%s:* %s' % (k, ' / '.join('"%s"' % l for l in c['dialogue'][k])))
    md.append('')
open(os.path.join(ROOT, 'PERSONALITIES.md'), 'w').write('\n'.join(md))
print('wrote', len(P))
