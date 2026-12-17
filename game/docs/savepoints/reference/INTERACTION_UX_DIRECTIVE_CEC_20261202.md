<!-- Verbatim from CEC, 2026-12-02 11:44 AM PT (t356u). Canon interaction rule; replaces verb menu and Eye/Mouth/Hand/Anchor verbs. -->
Interaction & Puzzle UX Directive: The Watcher of Grey Harbour

Role & Context for Grokbot:
You are assisting a solo developer in building The Watcher of Grey Harbour in Godot 4 using the Popochiu framework.

While classic LucasArts adventures like Maniac Mansion relied on 12-verb grids and trial-and-error interfaces, our game adopts the streamlined, modern design philosophy championed by Ron Gilbert and Dave Grossman in Return to Monkey Island: context-sensitive clarity, frictionless exploration, immediate character voice, and fair, logical puzzle design.

Apply the following UX and scripting standards whenever writing Popochiu room scripts, hotspot interactions, inventory logic, or character-swapping code.

1. Core Interaction Philosophy (Context Over Verb-Hunting)

- Eliminate Verb Grids: Do not build multi-verb UI menus (Push, Pull, Turn On, Unlock). Players interact with the world through direct, context-sensitive mouse/cursor actions (Left-Click for primary contextual action/use/pick up, Right-Click for examine/character thought).
- Immediate Character Thought on Hover: When hovering over a 3D -colonly hotspot in a room, display a concise, context-aware action prompt (e.g., "Inspect weathered lantern" or "Manifest through iron gate") so the player immediately understands what the Revenant or The Watcher can do with that object.
- Distinct Character Lenses:
  - The Revenant: Hovering and examining hotspots triggers ghostly, atmospheric observations, memory echoes, and supernatural interaction prompts.
  - The Watcher: Hovering and examining the exact same hotspots triggers grounded, investigative deductions and physical tool interactions.

2. Puzzle Design Guardrails ("Aha!" Over Obscurity)

When evaluating or scripting puzzle chains across Acts 1, 2, and 3, enforce these four rules:

1. Clarity of Goals and Tools:
   - The player should always understand what obstacle is blocking them and what their inventory items actually do.
   - Never rely on obscure wordplay, "moon logic," or guessing which arbitrary verb a developer intended. Challenge comes from logical cause-and-effect—especially when coordinating actions between the Revenant and The Watcher in Act 3.
2. "Aha!" Moments, Not Interface Friction:
   - If a player gets stuck, the solution should make them think "I should have thought of that," never "How was I supposed to know I could click that?"
   - Keep hotspot hitboxes (-colonly meshes in Blender) generous and clearly readable against the coastal fog and lighting—no pixel hunting.
3. Streamlined Exploration Loop:
   - Design room interactions around three clean behaviors: inspecting what an object is, collecting portable items, and testing how tools or ghostly abilities affect the environment.
   - Keep non-essential flavor responses snappy, atmospheric, and distinct per character so examining the environment rewards curiosity without bogging down pacing.
4. Fairness & Safe State Management (Zero Dead-Ends):
   - Never allow the player to consume, destroy, or lock away a required puzzle item before its puzzle is solved.
   - In Act 3 (Dual-Character Synthesis), ensure that any state change triggered by the Revenant or The Watcher leaves the room in a recoverable, logical state regardless of the order in which the player swaps characters.

3. Godot 4 & Popochiu Implementation Rules for Grokbot

Whenever generating GDScript for rooms, props, or inventory items, follow these conventions:

- Popochiu Hotspot Standardization:
  - Map on_interact() to the single logical primary action for the active character (e.g., picking up an item, opening a door, or triggering a Revenant spectral shift).
  - Map on_look() to immediate, character-specific internal monologue that subtly reinforces the object's role or lore without giving away the solution outright.
- Smart Inventory Drag/Use Feedback:
  - When using an inventory item on a hotspot (on_item_used(item)), provide tailored, character-authentic feedback when an attempt is close to the right logic, rather than generic "That doesn't work" lines.
- Visual & Cursor Signposting:
  - Ensure cursor icons and hover labels dynamically update based on both the hovered hotspot's affordance and the currently active protagonist (Revenant vs. Watcher).
