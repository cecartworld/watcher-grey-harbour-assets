# Grey Harbour townsfolk: personalities (v5)

Background extras for *The Watcher of Grey Harbour*. Machine-readable copy: `personalities.json` (used by `godot/townsfolk_manager.gd` for subtitles).

**Lore rules:**

- Background extras: they never name, explain or guess the Watcher's employer or what he watches for.
- He is at most "the man at the pier end", mentioned vaguely, never approached in dialogue.
- Canon spellings: Grey Harbour, Groten, Bureau of Sand, Grey Harbour Times. No PSY-CORP or other anachronistic institutions in extras' lines.
- 1840s tone: no modern idioms; lines short and atmospheric (<= ~90 characters).

## Abel Crane (`FishermanOilskin`)

- **Role:** old net-fisherman, mends nets on the east beach
- **Temperament:** weary, patient, few words; kind under the salt
- **Habits:** puffs a clay pipe that is mostly out; stops to look at the water when the fog moves; counts the tide by the posts
- **Walk:** weary heavy trudge: slow, short low steps, stooped, arms hanging (0.42 m/s)
- **Idles:** `FishermanOilskin_Idle` (slow breathing, stooped); `FishermanOilskin_Idle_Pipe` (lifts the clay pipe, draws, lowers it); `FishermanOilskin_Idle_Sea` (turns and stares out to sea)
- **Likes to talk to:** Mrs Martha Pell, Tobias Wren

**Lines**

- *greeting:* "Evenin'." / "Mind the wet sand."
- *idle:* "Tide keeps its own ledger." / "Fog came in with the second bell. It'll not lift by morning." / "Forty years on this beach, and it still surprises me."
- *talk:* "Nets came up full of weed and one boot. Not my size." / "Gulls were shouting over the far rocks since noon. Let them gossip." / "Wind's backing west. Bring your washing in, Martha."
- *listen:* "Aye." / "Mm." / "That so."

## Tobias Wren (`FishermanKnit`)

- **Role:** young line-fisherman who works the pier
- **Temperament:** shy, earnest, cold to the bone; eager to please his betters
- **Habits:** hands jammed in his pockets; stamps his feet against the cold; glances along the pier, then away
- **Walk:** hunched, hands in pockets, quick short shuffle, little arm swing (0.63 m/s)
- **Idles:** `FishermanKnit_Idle` (shoulders up against the cold); `FishermanKnit_Idle_Sea` (leans and peers over the water); `FishermanKnit_Idle_Stamp` (stamps one foot, then the other)
- **Likes to talk to:** Mr Josiah Thorne, Abel Crane

**Lines**

- *greeting:* "Evening, sir." / "Cold one, isn't it?"
- *idle:* "Cod's thin this week." / "Line's been tugging at nothing all day."
- *talk:* "I've a fine mackerel for your table, Mr Thorne. Only two Groten." / "The boards are slick past the lantern, sir. Watch your step." / "Father says the fog gives back what it takes. Mostly."
- *listen:* "Yes, sir." / "I'll remember, sir." / "Right you are."

## Jack Marlow (`SailorStriped`)

- **Role:** merchant sailor ashore between voyages
- **Temperament:** cheerful, boastful, restless on dry land
- **Habits:** hitches up his trousers; tells tall tales of far ports; sways as if the quay were a deck; climbs to the cliff top to read the weather
- **Walk:** rolling sea-legs gait: wide stance, side-to-side sway, loose swinging arms (0.63 m/s)
- **Idles:** `SailorStriped_Idle` (weight rolling foot to foot); `SailorStriped_Idle_Hitch` (hitches his trousers by the belt); `SailorStriped_Idle_Sea` (shades his eyes and reads the horizon)
- **Likes to talk to:** Ned Harrow, Elsie Pell

**Lines**

- *greeting:* "Ahoy, Ned!" / "Fair winds."
- *idle:* "Ground won't stop moving. Never does, ashore." / "Smell that? Weather by Thursday."
- *talk:* "Seen fog thicker'n this off the Banks. Ate a biscuit out of it." / "Ship I came in on is three days late for the next one. Suits me." / "Tavern says no harpoons inside. I asked about belaying pins."
- *listen:* "Ha! Go on." / "Never!" / "You don't say."

## Ned Harrow (`DockWorker`)

- **Role:** quay porter, carries sacks from the quay to the boathouse
- **Temperament:** laconic, dogged, dry humour; complains about fees
- **Habits:** never sets the sack down if he can help it; shrugs the load higher; grumbles about the Bureau of Sand
- **Walk:** hunched under a sack on his right shoulder, one hand steadying it, slow plodding steps (0.43 m/s)
- **Idles:** `DockWorker_Idle` (catches his breath under the load); `DockWorker_Idle_Shrug` (shrugs the sack higher on his shoulder)
- **Likes to talk to:** Jack Marlow, Abel Crane

**Lines**

- *greeting:* "Jack." / "Mind your back."
- *idle:* "My back's older than the pier." / "One more sack. Always one more."
- *talk:* "Bureau of Sand wants two Groten more for the landing. Crabs with ledgers." / "Boathouse door's swollen shut again. Damp gets in everything." / "Tavern's serving that pretend beef again. I'll have the bread."
- *listen:* "Hm." / "If you say so." / "Tall tale, that."

## Mr Josiah Thorne (`GentlemanTopHat`)

- **Role:** shipping agent and clerk of the harbour office
- **Temperament:** stiff, punctual, proper; secretly fond of gossip
- **Habits:** checks his pocket watch; walks with a cane he does not need; keeps his free hand behind his back; surveys the quay as if inspecting it
- **Walk:** stiff, upright, long even strides; the cane swings forward and plants with the opposite foot; no bounce (0.80 m/s)
- **Idles:** `GentlemanTopHat_Idle` (upright, both hands on the cane); `GentlemanTopHat_Idle_Watch` (consults his pocket watch); `GentlemanTopHat_Idle_Survey` (slow look along the quay)
- **Likes to talk to:** Tobias Wren, Mrs Martha Pell

**Lines**

- *greeting:* "Good evening." / "Dreadfully damp."
- *idle:* "Seven minutes past. The bell is slow again." / "The Times says the packet is overdue."
- *talk:* "Punctuality, Tobias, is the only courtesy the sea respects." / "I shall take the mackerel. Wrap it in yesterday's Times." / "Do keep to the lit side of the quay after dark, young man."
- *listen:* "Indeed." / "Quite so." / "Is that a fact."

## Mrs Martha Pell (`WomanBonnet`)

- **Role:** laundress and fish-seller, mother of Elsie
- **Temperament:** brisk, sharp-tongued, warm to those she likes; the town's best-informed gossip
- **Habits:** clutches her shawl tight; walks too fast for company; counts coins twice; keeps an eye out for Elsie
- **Walk:** brisk, quick short steps under a long skirt, upright, hands clasping the shawl (0.6 m/s)
- **Idles:** `WomanBonnet_Idle` (hands folded at the shawl); `WomanBonnet_Idle_Shawl` (pulls the shawl tighter, glances about)
- **Likes to talk to:** Abel Crane, Mr Josiah Thorne

**Lines**

- *greeting:* "Abel." / "Evening, Mr Thorne."
- *idle:* "Elsie! Not past the bench, I said!" / "Washing won't dry in this. Nothing dries in this."
- *talk:* "The gulls know everything first, and tell it worse." / "There's a bottle come up by the steps. No, I'd not open it." / "The baker's boy says the tide left a door on the sand. A door, Abel."
- *listen:* "Well!" / "I never." / "Mm-hm."

## Elsie Pell (`GirlPinafore`)

- **Role:** Martha's daughter, about nine; collects shells
- **Temperament:** curious, chatty, fearless in daylight
- **Habits:** skips everywhere; fiddles with her pinafore; shows everyone what she has found
- **Walk:** skipping: a hop on every step, high knees, big arm swing (0.68 m/s)
- **Idles:** `GirlPinafore_Idle` (rocks on her heels); `GirlPinafore_Idle_Fidget` (twists her pinafore, scuffs a foot)
- **Likes to talk to:** Pip Doyle, Jack Marlow

**Lines**

- *greeting:* "Pip! Pip, look!" / "Hello!"
- *idle:* "This one hums if you hold it to your ear." / "Mother says not past the bench after the lamp is lit."
- *talk:* "I found a shell with a little face in it." / "The gulls were all looking the same way. All of them." / "Who's the man at the pier end? He never fishes."
- *listen:* "Really?" / "Liar!" / "Show me!"

## Pip Doyle (`BoyCap`)

- **Role:** errand boy and paper boy for the Grey Harbour Times
- **Temperament:** quick, cheeky, can't keep still
- **Habits:** darts off in bursts, then stops dead; shouts the headlines; bets Groten he does not have
- **Walk:** darting: fast short steps, leaning forward, sudden bursts and stops (0.96 m/s)
- **Idles:** `BoyCap_Idle` (bouncing on his toes); `BoyCap_Idle_Fidget` (tugs his cap, looks both ways)
- **Likes to talk to:** Elsie Pell, Ned Harrow

**Lines**

- *greeting:* "Oi, Elsie!" / "Times, sir?"
- *idle:* "Times! Grey Harbour Times!" / "Bet you a Groten I can beat the tide to the boathouse."
- *talk:* "Paper says frogs fell on the next town over. Frogs!" / "Don't stare at the man at the pier end. He doesn't like it. I think." / "Ned gave me a penny to fetch rope. I fetched two ropes."
- *listen:* "Nah." / "Swear it?" / "Go on, then."
