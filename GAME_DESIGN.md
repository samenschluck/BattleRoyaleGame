# Game Design Document — Project Arena (working title)
Revision 0.1 | 22 December 2026 | English-first | Original game

This is the product specification for a cross-platform, round-based, solo action-RPG battle royale. The project name is a temporary label, not a cleared trademark. The owner's explicit decisions below are requirements. Sections marked **Proposed defaults** or **Examples** are starting points for testing, not final balance or content approvals. If an example conflicts with a requirement, the requirement wins. Keep a versioned decision log and do not silently change approved mechanics.

## 1. Vision and design principles

Create a game that is easy to understand and control on a phone but offers considerable build depth through interacting skills, supports, gear, specialization and augments. Combine short real-time PvP/PvE rounds with synchronized, peaceful build phases. The central distinction is that players never have to manage a build while under attack. Each match is a fresh run, not a permanent power progression.

- Inspirations are genre-level only: top-down .io arena combat, action-RPG build synergy, loot-driven battle royale, roguelite choices. Do not copy any existing game's code, assets, interface, map, exact skill tree, names/branding, sounds or proprietary content. Create original art, content and identity.
- Skillful aiming, movement and timing must matter; combat is a mix of tactical positioning and fast action.
- Reward adaptation to loot; planned builds are optional, not predetermined.
- PvE farming and PvP should both be viable ways to build. PvP has meaningful rewards without making an early kill guarantee a win.
- Offensive supports and specializations should retain a useful single-target purpose even in the final 1v1; not every choice must be equally good in every situation.
- Keep the interface comprehensible under a 30-second build timer. Few slots, few meaningful stats, comparison in one tap, no forced drag-and-drop.
- No pay-to-win, no permanent combat power between matches, no transferable gameplay equipment between matches. Monetization is not yet designed.
- Target: 24 participants per match (humans plus bots), solo free-for-all, last survivor wins. No teams or ranked at launch; preserve an extension path.
- Platforms: desktop web, phone/tablet web, Android and iOS apps later, all with the same gameplay backbone. Mobile is landscape; English UI/content first. No separate mobile game codebase. Mobile-first development/testing experience for the owner.

## 2. Match loop and phase rules

### 2.1 Lifecycle
Lobby → choose starting class and optional saved loot filter → spawn → Combat 1 → Build 1 → Combat 2 → Build 2 (specialization) → Combat 3 → Build 3 → ... → one remaining player wins → match results and one optional exhibition pin.
No character XP or character-level system. Skill levels use a separate point budget (§7).

A match is a continuous arena, not a series of fresh duels. Positions, surviving characters, equipped build and carried items persist across phases. At spawn place players in safe, reasonably separated positions around the perimeter of a randomly generated map; fair access to early resources. Do not spawn on walls, loot or other players. Death is final for the match. A match ends immediately when one survivor remains, even if a timer is running; no further mandatory selections. Handle zero-survivor ties explicitly (proposed: simultaneous deaths on the same authoritative tick resolve as a draw; never award two winners).

### 2.2 Combat: 60 seconds
- Move, aim, attack, use defense and dodge; kill mobs, destructibles, bosses and opponents; pick up eligible loot automatically on contact.
- No switching equipment, skills, supports, specialization, augment, skill allocation or loot filter while fighting. No dropping/trading/deleting carried loot while fighting. Manual reload is permitted.
- From the start of the second and later combat phases the first 3 seconds provide protection: players can move but cannot attack or inflict or receive damage (including hazards). The 3 s are part of the 60 s by proposed default. First-round spawn protection is optional, configurable and off by default for initial testing.
- At phase end freeze the authoritative simulation for everyone, not merely a local screen overlay. Freeze damage, movement, AI, projectiles, status/loot timers and hazards. Reject combat commands throughout Build.
- Respawn fresh destructibles/mobs/loot opportunities for the next round; do not reset surviving players' positions or wipe their inventories. New loot has higher rarity odds as rounds progress but the same per-definition stat roll ranges.
- Before a new combat phase clear stale projectiles/damaging ground effects to avoid unavoidable damage on resume. **Proposed:** clear short harmful statuses at the transition; persistent buff/shield behavior is individually defined, no ticking through Build. Clearly display protection countdown.

### 2.3 Build: 30 seconds, shared deadline
The build phase follows each completed combat round if more than one player is alive.
- Each surviving player gains one owned Skill Point (plus valid earned bonus points).
- All survivors can modify their build freely until deadline: swap equipment, skills/supports; allocate, reduce and redistribute owned points; delete unwanted items; change, disable or switch loot filter/preset.
- Players who earned PvP loot claims pick one item from each eliminated player's eligible items/skills before ordinary equipping.
- After Combat 2 choose a single permanent specialization from the player's starting class.
- After Combat 1, 3 and 5 choose an augment from its exact phase pool. PvP claim, specialization and augment screens occur before ordinary loadout choices, within the same 30 s; no private extra time. Non-blocking, quick selections; timer always visible; switch tabs quickly. If time runs out, keep the last valid loadout. Proposed defaults: unclaimed PvP trophy expires; if a required specialization/augment was not chosen, server selects an eligible offered option using a deterministic match RNG. No automatically replacing equipment. Show pending choice indicators and allow ready early but no early combat start unless everyone is ready and this is explicitly enabled later.
- Restore 30% of missing health between rounds (not 30% of max HP). Proposed anti-exploit semantics: preserve the health fraction while waiting for the committed new max HP, then heal exactly once at phase end; increasing/decreasing max HP during build cannot generate repeat healing. Example: 40/100 becomes 58/100 with unchanged max HP.
- **Proposed:** reset/replenish attack resources and defensive/dodge cooldowns once at the start of the next combat; decide via playtests. Individual status, shield and persistent effects may specify their reset policy. No free repeated resets by swapping.

### 2.4 Map and safe zone
- Seeded procedural map containing open pathways, indestructible and destructible obstacles, felling/breaking animations as appropriate, barrels, crates, normal monsters, elites and possible boss/event locations.
- Show next safe zone during Build; after resume/protection grace, current boundary shrinks continuously toward next target through Combat. Both round number and surviving player count influence next safe area. Outside danger damages over time after grace. Damage/zone timings are tunable. Ensure safe target is reachable; don't close onto an inaccessible obstacle.
- The physical map extent does not shrink; a shrinking safe boundary forces movement. Spawn points, resources, obstacles and target zones must be validated for clearance/reachability, no trapped pockets, no impossible first spawns. Prevent spawning refreshed destructibles on living players. Distribute loot opportunity fairly across starts.
- Suggested escalating safe area percentages: 100, 80, 60, 40, 25, 12, dynamic finale; actual schedule derives from participants and playtest results. Defensive builds cannot stall forever; hard final closure/overtime policy (configurable).
- Expected target duration ~8–12 min; not a hard cap. Playtest 60/30 cadence and population decay. Finish earlier whenever only one survivor remains.

## 3. Classes, loadout and controls

### 3.1 Starting classes (required)
Warrior, Mage, Archer. Different starting attributes and default attack/defense. Class-specific and universal active skills exist; class-specific active skills require the original starting class unless explicitly flagged universal. Specialization does not change original class. **Any starting class can equip any weapon, armor or amulet**, including items associated with other classes; irrelevant affixes may have no effect. Do not add a blanket class equipment restriction.
Recommended: the attack resource is determined by the equipped attack's resource type, not an arbitrary gear restriction. For universal attacks use explicit resource type (energy, mana, magazine, or explicitly special); display only relevant attack resource in HUD. The attack skill provides its base damage, equipment modifies it; equipping a weapon must not silently replace the chosen skill.

| Class | Identity | Suggested default attack | Suggested default defense |
|---|---|---|---|
| Warrior | melee, energy, durability | Slash, short arc | Guard, temporary damage reduction |
| Mage | magic, mana, spells | Mana Bolt, projectile | Arcane Barrier, temporary shield |
| Archer | ranged, magazine, mobility | Quick Shot, projectile | Windstep, temporary speed/slow cleanse |

Suggested baseline attributes for initial balance iteration only: Warrior HP 130, armor 15, MR 5, speed index 95, crit 5%; Mage HP 90, armor 5, MR 15, speed 100, crit 5%; Archer HP 100, armor 8, MR 8, speed 110, crit 10%. Actual baseline skill damage, ranges, attack rates, etc. must be verified by playtest. Do not interpret these as approved balancing values.

### 3.2 Always exactly one offensive and one defensive active skill
- Both default skills are replaceable in Build; never permit two attacks or two defenses in the normal loadout.
- Defensive skill may cause damage only as a subordinate effect (e.g. counter, shield explosion); its main purpose is survival.
- Proposed initial support capacity: 2 slots attached to attack, 1 to defense. Support slots may remain empty; augments may explicitly change capacity. Supports modify compatible skills, never occupy the other active slot.
- Separate universal Dodge: short directed movement + brief invulnerability; modifiable via gear/augments (distance, cooldown, effects). Proposed initial cooldown 4 s; actual displacement, i-frame duration, collision and animation locks configure/test (shorter i-frame than total dash). No attacks during dodge; walls remain real collision boundaries. Avoid permanent invulnerability; clamp per-stat limits and validate overlaps. Dodge is not a third equipable skill.
- Defense primarily uses explicit cooldowns independent of depleted attack resource by proposed default; specific exceptions are stated in content.

### 3.3 Input and readability
Desktop WASD/arrows move, mouse aims, left mouse attack, right mouse defense, Space dodge, R manual reload. Make rebindable or clearly document defaults; provide optional hold-to-repeat respecting cooldown; no automation that bypasses server limits.
Mobile landscape browser/tablet/native: twin sticks (left movement, right aiming/attack), defense, dodge and reload buttons, support multi-touch and safe areas. Right stick can fire when deflected above threshold; release stops; enable usable melee aiming. Touch target sizes and one-tap cards; never rely only on hover, keyboard or precision drag. Prevent browser gesture conflicts on game surface, preserve accessibility on menus. Fit information to a phone; avoid showing all item detail constantly. Best-effort control parity; no unlockable statistical advantage for desktop. Camera/gameplay-visible range should not be unfairly expanded by different aspect ratios. Health bars and readable damage numbers for targets + self; combine bursts and cull excess numbers, cosmetic rendering only. Show resource, action cooldowns, phase countdown, round, alive count and minimap/zone. Use distinguishable silhouettes and icons in addition to colors.

## 4. Attack resource systems (required)

### 4.1 Energy for melee
Rapid attacks consume energy; with enough energy, short attack cooldown/interval enables quick combos. With insufficient energy, attacks are still possible but slower and deal reduced damage. This creates a natural combo end rather than a hard lockout. When the player stops attacking for a configurable delay, energy regenerates. Avoid negative energy. Whiffed or valid attempted attacks consume resources according to the skill's rules, not client-reported hits.
Modifiable maximum energy, consumption, regen rate, regen delay, attack interval, exhausted damage/interval, conditional gain on hit/crit. Suggested test values: 100 energy, cost 20, 0.25 s attack interval; exhausted interval 0.8 s, 60% damage. These are tuning examples.

### 4.2 Mana for spells
Mana passively regenerates continuously during active combat, independent of pauses in attack; spells have their own cooldown and mana cost. Cannot cast if insufficient mana (unless explicitly special). Modifiable max mana, cost, regeneration, cooldown, conditional restoration, scaling from mana. Cooldown reduction must have a safe minimum interval. No resource changes while frozen other than explicitly committed phase transition rules.

### 4.3 Magazine for ranged attacks
Gun/bow-style magazine has a defined capacity, fire interval, ammo cost and reload duration. Consume one ammo per normal attack by default, not per generated projectile (unless explicit skill rule). Automatic reload when empty; manual reload allowed when partially empty. Reload refills magazine at completion, firing unavailable during reload. Define interrupt behavior predictably (proposed: allow movement/defense/dodge, no attack until reload completes; no free reload by switching while fighting). Modifiable mag size, shots per second, reload time, ammo refund on crit, low/empty magazine conditional damage, first/last shot effects.
Order snapshot: capture spent ammo/remaining ammo per accepted attack to determine first/last/low-mag conditions, then process hit-based refunds server-side. Clamp magazine to capacity; prevent infinite refund loops by setting proc scopes (e.g. once per attack or cooldown) on effects that require it.

## 5. Damage, status and effect semantics

- Flat, Increased (additive) and More (multiplicative) damage. Baseline example: (base + applicable flat) × (1 + sum of increased modifiers) × product of individual more multipliers; apply crit, conversion and mitigation with documented typed order. Allow negative/increased reductions within defined limits.
- Damage categories: physical, fire, cold, lightning, poison (initial taxonomy). Armor mitigates physical; one Magic Resistance mitigates elemental and poison. No five individual player resistances initially. Suggested diminishing returns: rating/(rating+100), validated positive and bounded; actual caps/constant configurable. Do not let resistance/armor get to permanent invulnerability. Distinguish item wording for percentage-point crit chance vs relative increased crit chance. Start crit multiplier example 150%, not hard-coded universal.
- Each projectile and each eligible direct hit rolls crit independently on server, not one roll for a whole attack. Periodic status ticks do not crit by default unless defined. All projectiles of an attack may hurt the same opponent unless content-specific exceptions (hit cap, damage falloff for repeated same-attack hits, cannot re-hit on bounce, etc.) exist for balancing. Damage numbers/visuals must match server events.
- Damage conversion allowed (e.g. physical to fire). Explicit type conversion ordering; conserve converted base amount and cap outgoing conversion at 100% (or validate and normalize deliberately). Apply appropriate modifiers to destination and any explicitly intended source-tag modifiers while preventing the same modifier from applying twice; never create recursive conversion loops. Display conversion and damage breakdown in developer tools.
- Suggested effects: bleed (physical DoT), burn (fire DoT), poison (stackable DoT with cap), chill (slow), freeze (brief movement stop), shock (increased damage taken), stun (brief action lock). Not every hit of a type automatically applies status. Apply chance/conditions defined in skill/effect; durations and stack/refresh policy configurable. Repeated crowd-control must have temporary immunity or diminishing returns, never permanent freeze/stun. Clear or pause correctly across Build.
- On attack/cast, on hit, on crit, on kill, on damage taken, on dodge/avoidance, on reload, on phase start and on resource change are explicit events. Use event provenance (attack ID, hit ID, projectile ID, source/owner), proc scopes and recursion guard so no effects loop indefinitely. Effects that grant resources or repeat an attack may be per-attack or internal cooldown rather than every projectile; this does not change independent crit rolls.
- PvE and PvP can use distinct, explicit tuning coefficients (not hidden arbitrary rules). PvP time-to-kill must permit tactical reaction, not unavoidable screen wipes; test burst and CC separately. Skill hitboxes and telegraphs match visual geometry. Projectiles obey terrain collisions unless special penetration/reflection.

### 5.1 Single-target viability (required design rule)
No chain-only or group-only offensive support/specialization should become a dead choice in the 1v1 finale. Make risky narrow builds viable and preserve tradeoffs, not uniform power.
Examples and initial recommended behavior:
- Chain: +1/2/3 allowed jumps at levels 1/2/3. At each hit, find next eligible distinct target in range; consume a jump if actually chaining. If no valid target or no remaining jumps, finish the chain. For every unused possible jump, increase the terminal hit by 10% (e.g. two jumps unused in 1v1 → 120% damage). Apply before terminal damage; evaluate locally at that hit, no retroactive healing/damage; terminal modifier and scope configurable. Never chain between same targets by default. Per projectile budget for multishot. Chain still excels at spreading damage; don't make it universally best.
- Pierce: additional penetrations; possible direct single-target resistance/armor penetration benefit rather than retroactively awarding future collision damage.
- Multishot: extra projectiles with per-projectile damage tradeoff, spread/overlap and skill-specific hit cap. In close range multiple can hit same target; in distant range spread helps coverage.
- Area increase improves hit reliability in 1v1; no automatic flat damage needed.
- Explosion: periodic/threshold-triggered explosion on sustained hits, in addition to on-kill effect where appropriate; avoid relying on final kill to trigger.
- Necromancer can spawn minions from sustained damage even with no neutral monsters; cap minions and enforce ownership.
- Ranger ammo refund from repeated hit/crit pattern works on single target. Stormcaller unused jump benefit. Pyromancer stacking burn can trigger burst without an elimination.
These are examples, not mandatory final content except the explicit single-target principle and user's Chain direction.

## 6. Specializations and augments

### 6.1 Specializations: after Combat 2, once
Choose exactly one out of 3 options for starting class. Permanent for the match. Each has one central mechanic and at most two thematically relevant supplementary properties; not a large passive tree.
Proposed content names/ideas (original treatment and tuning required):
- Warrior Berserker: low-life damage/combo; supporting energy or attack-speed bonuses. Paladin: recharging shield; supporting max-life/defense scaling. Duelist: sequential hits/crit and dodge interaction.
- Mage Pyromancer: fire/burn stacking burst viable single target. Stormcaller: chaining or lightning tempo with unused-jump benefit and cooldown/mana interaction. Necromancer: temporary summon engine from kills AND sustained damage so viable in finale.
- Archer Sharpshooter: distance or strong last-shot precision; crit variant. Ranger: +1 projectile; larger magazine or hit-based refund. Trickster: dodge leaves a temporary attacking decoy; reload mobility or partial refill.
Stats/effects and names remain provisional. No class-specific specialization after second one unless explicitly future mode.

### 6.2 Augments: exact stage-specific pools
After completed combat rounds 1, 3, 5 (only if match continues), select one out of three distinct eligible augments. There are exactly three groups; each definition has a fixed effect and group membership. Group 1 offers only after round 1, Group 2 only after round 3, Group 3 only after round 5. They are NOT variable-strength rarity rolls; stronger or tradeoff mechanics may enter later pools because early versions would be too strong. No accidental cross-pool fallback. Each pool must contain enough universal/eligible options; content validator catches insufficient variety.
- Some are restricted by STARTING class; many universal. Eligibility is not limited by current build, so players can pivot. Exclude only truly illegal mechanics; no mandatory weighting by current gear.
- Three starting reroll tokens PER MATCH. Each player elimination reward: +1 token. Reroll ONE selected option (not all 3), draw a different eligible option not present in the other two slots, consume one token atomically on success. If no candidate remains, don't waste token. Carry unused rerolls to later checkpoints. No reroll after selection. Never reroll a selected augment. Choices permanent.
- Suggested types: offensive, defensive, resource, progression and transformative. Examples: Group 1 Perfectionist (30% chance to max-roll all numeric rollable stats on eligible newly found item, define generation scope); Scholar (+skill point); resource boost. Group 2 Unburdened (+25% More Damage per empty armor/amulet slot, no weapon bonus; evaluate dynamically, not snapshot/exploitable); Unlinked Power variant for unused support slot(s); Echo Attack; armor conversion. Group 3 exceptional late build mechanics (extra support capacity, final stand; higher skill cap is only a speculative future exception — normal cap remains 3).
- Avoid isolated PvE-only augments as dominant late choices; early farming augments can be purposeful tradeoffs.

## 7. Skill/support items and level-point ownership (critical)

Skills and supports are lootable items, with no rarity-based versions. Fresh loot starts at level 1. Each definition specifies fixed per-level effects, maximum level 3 by default. Every completed combat round grants one owned Skill Point to survivors (bonus owned points possible from defined augments and special PvE boss kills). No character experience. Allocate these points freely between equipped attack, defense and support skills ONLY in Build. Each can increase by 1 up to cap. Level effects need not be raw damage (lower costs, extra projectiles, extra jumps, stronger shield, etc.).
Every skill instance has baseLevel=1, ownUpgrades and inheritedUpgrades. Actual level = 1 + ownUpgrades + inheritedUpgrades. A point ledger tracks owned points earned, allocated and available. Never infer owned points from the displayed level. Bound the total independently from the player's own budget.

| Action | Rule |
|---|---|
| Fresh skill | own=0, inherited=0, level=1 |
| + increment | consume 1 available OWN point, own++ if below cap |
| – decrement with own>0 | own--, refund OWN point first |
| – decrement with own=0 and inherited>0 | inherited--, permanently lose that inherited upgrade, NO refund |
| Swap/unequip skill during Build | refund only its ownUpgrades and clear own allocation; proposed: keep inheritedUpgrades attached to item in backpack |
| Delete item in Build | refund any owned upgrades; destroy its inherited upgrades |
| Loot defeated player's selected skill | create/transfer a single valid trophy skill instance, with own=0 and inherited equal to defeated snapshot's active upgrades (own+inherited), up to normal cap; do not add owned points to winner |
| Reallocate | use +/− individual controls; users may preserve inherited levels while moving their own points; cannot refund more than earned |

Invariant: availableOwned + sum(ownUpgrades on all allocated active slots) = totalOwnedEarned; all terms nonnegative. Unequipped items should have ownUpgrades=0. Inherited upgrades count toward skill level, not owned budget. No duplication of inherited content or points by swapping repeatedly, deletion, reconnection, claim retries or re-looting. Server transactions enforce this. Multiple PvP claims may provide substantial inherited skill power; measure snowballing but do not erase the user's intended reward.

Worked example: after round 2 the player has earned 2 owned points, attack base 1 + 1 own, support A base 1 + 1 own. Kill opponent whose support B is level 3 with 2 upgrades. After round 3, gain third own point and swap A for B; A refunds 1, B arrives level 3 (0 own, 2 inherited). Attack still owns 1; owned points available=2. Reducing B grants zero owned points. If a level-2 inherited skill (1 inherited) receives 1 own upgrade, it becomes level 3; pressing minus first refunds that own point and leaves inherited level 2; second minus destroys inherited without refund.

Level previews in UI show own vs inherited segments, +/−, current/next stats and remaining owned points. Show explicit warning before discarding an inherited upgrade (proposed instant undo only within same Build if tracked transactionally; otherwise confirmation). No broad reset that accidentally destroys inherited progress without warning.

## 8. Equipment and loot

### 8.1 Equipment: exactly 3 slots
Weapon, Armor, Amulet. Any class may equip all item types in their appropriate slot. Each base item recognizable by name and its predefined stat identities. Keep stat lines few (1–4 normally).
- Common = 1 predefined stat, 0 random.
- Uncommon = 1 predefined, 1 random.
- Rare = 1 predefined, 2 random.
- Epic = 2 predefined, 2 random.
- Legendary = individual predefined properties only (no random affix identity); may include unique, build-enabling effects. For each property explicitly specify a fixed numerical value OR a rollable range; not all Legendary stats must be fixed numbers.

Both predefined and randomly chosen normal stats generally have numeric min/max ranges. Server randomly rolls each within its definition's range; base types have curated compatible affix pools. No duplicate affix unless explicitly designed. Values may be positive, negative, conditional or tradeoffs; use clear wording. A higher rarity is not guaranteed better for every build. The ranges and item stats do NOT automatically inflate with round number; only rarity/loot-type probability evolves.

Example Precision Bow: Common always +10–15 percentage points critical chance (illustrative wording/numbers, not final). Uncommon adds one random bow-appropriate stat (mag size +1–3, reload speed 8–20%, etc.); Rare adds 2; Epic another predefined stat (e.g. crit damage) plus 2 random. A legendary may lock magazine to 1 and give unique last-shot functionality with rolled damage range and fixed magazine rule. All classes can equip Precision Bow if useful; do not force attack resource based on weapon alone.

### 8.2 Loot sources and rarity
Barrels/crates (quick, low risk), normal mobs (routine), elites (special modifiers, better odds), optional world bosses/events (risk/reward, possible bonus point), defeated opponents (claim). Fresh weapons skew towards initial eligible player's starting class; occasional off-class weapons. Armor/amulet universal. Active skill pool biases toward own-class/universal with occasional other-class loot; no automatic unlock of illegal class-specific skills. Supports available via shared pool subject to compatibility. Use configurable source weights, drop quantity and rarity distributions independent of filter; late waves raise Rare/Epic/Legendary odds not base roll range. Proposed test target ~3–6 interesting pickups per combat; no flood like large PC ARPGs.

### 8.3 Pickup, claim and inventory
- Environmental/monster loot reserved briefly for player that destroyed source/killed enemy; after reservation becomes public. Proposed 5 active combat seconds, paused during Build. World boss credit goes to living eligible participant with greatest actual attributable damage dealt (include owned minions but not overkill/artificial damage; deterministic ties; define if all contributors dead). Assign boss loot reservation to that winner, not last hit. Reservation is enforced by server. Others can see eligible labelled/locked loot but cannot claim before expiration. Simultaneous pickups must resolve atomically (first valid contact processed by server).
- Automatic pickup on overlap IF not blocked by current user's loot filter, eligible/available, inventory space. Do not auto-equip. If backpack full, leave item on ground; indicate full. **Proposed initial capacity 12 backpack slots**, separate from equipped items, configurable; equipment swap must be atomic, avoid making items disappear. No arbitrary drop/transfer during combat. Build deletion is allowed and confirmed for rare/high-level items. No direct trading or team-sharing in initial solo mode.
- PvP kills: winner receives one trophy selection claim for each defeated opponent, plus one reroll token. Choose ONE eligible equipped or carried equipment/skill/support instance from immutable final victim snapshot, in next Build before routine equipping. Skill levels transfer per §7. Multiple kills yield multiple separate claims. No augments/specializations are lootable. Unchosen items vanish from active match; do not also drop the same trophies physically. If killer dies before claim, no claim remains payable. Determine player kill attribution on server; suggested final credited damage (including owned damage-over-time/minions), no token for NPC/zone kill without valid player credit. No duplicate claims upon reconnect.
- If inventory full during trophy pick, allow discard in Build first or explicit swap; no loss without notice. At match end all combat inventory is discarded, with non-playable exhibition snapshot optional (§11).

### 8.4 Loot filters and saved Build Presets
Create named presets in main menu, select preset during class selection. Edit/switch/disable during Build if pivoting build. Presets can include item categories, class affinity, rarity, rolled stat identities/tags, skill/support tags, optional always-show Legendary override. A hidden/nonmatching item is neither shown nor auto-picked for that user; filters must not alter generation/drop chance, reservation, boss attribution or other users' pickups. Match against actual rolled stat keys and defined skill tags (default OR within chosen stat group, AND between enabled categories; make logic understandable). Allow explicit no-filter view. Show short preview of example matching item cards so player doesn't accidentally hide essentials. Presets can be private; future share codes optional. Filter changes apply going forward to still-existing unclaimed ground loot and new drops, not retroactively grant missed items.

## 9. PvE, environment and event examples

- Basic roster: Charger (telegraphed dash), Caster (ranged projectile), Guardian (slow tank/area attack), Swarm (fast small mobs). Different readable attacks, movement, hitboxes and threat. Elites can add auras/shields/elemental attacks, with better loot. Boss attacks are clearly telegraphed; multi-phase behavior optional.
- Boss credit based on most attributable damage, not last hit, as described above. Bonus skill points only if specified as boss reward, not every monster kill. Boss ownership and loot reservation must not depend on client claim.
- Environmental hazards, marked elite/boss events, rare chest reveal or healing station are optional content, not all required for prototype. Avoid untelegraphed RNG deaths. For late-game behavior ensure monsters don't prevent final PvP or create uncontrollable luck.
- Irregular rocks and walls obstruct movement/projectiles (consistent authoritative collision). Some obstacles destructible; players cannot see/shoot through solid obstacles unless skill allows. Destructibles may produce loot. No impossible collision corners. Seed map generation, deterministic decor separate from authoritative collision.

## 10. Art direction, UX, UI

Original stylized 2D top-down world, more detailed than plain geometric circles, without requiring hand-drawn custom sprite assets. Use procedural rendering: layered shape silhouette, color/brightness highlights and shadows, textured materials and visible details; barrel wood grain/planks, metal rings/nails; irregular rocks with jagged edges and differing bright/dark facets; crates with timber braces; plants/bushes/ground patches. Procedural textures can be baked/cached for performance. Shadows are subtle, silhouettes remain legible; own visual language. Choose one biome first (proposed temperate woodland/ruin), later other biomes only once base readable and performant. Character classes visually recognizable, weapon silhouette distinct, specialization appearance optional. Avoid excessive particles, screen shake, tiny labels; high contrast and reduced effects option. No third-party copyrighted assets.

Menu: Play (solo unranked), private lobby, training, Build Presets, legendary encyclopedia, exhibition, match history, profile/stats, settings, sign in/register or play as guest. Ranked not available at launch; no fake or inert buttons. Mobile landscape throughout play and build; desktop responsive. English text stored in localization-ready catalog (not German at launch). Settings for audio, graphics/performance, controls, optional mobile crossplay.

Build UI priority: countdown, unclaimed trophy choices, required augment/spec, then equipped items/active/support slots and newly found loot. One tap to compare/equip; show stat ranges and rolled values (min/max indicator optional), tags and incompatible slots; tooltips usable on touch; owned/inherited skill bars and point +/- controls; simple filter preset selector + edit; deletion with confirmation where relevant. No sprawling tree or dozens of stats visible during action. Menus accessible via keyboard where practical; do not rely on color alone. End screen placement, kills, survival and build summary, spectator/exit, optional pin.

## 11. Persistence, collecting and account flow

Guest play instantly, without registration. Offer optional account to keep history, filters, collection and exhibition across desktop/mobile. Guest session and optional local/pseudonymous persisted profile can be upgraded/linkable without losing eligible progress (proposed server-side guest ID + transactional migration, documented retention). No fake cross-device guest sync. No persistent combat stats, unlockable power, or transfer of match loot into future games.
- Legendary collection/encyclopedia: discover every Legendary personally found/acquired (not just seeing it); store discovery count and actual best/record rolls (define score or retain per-stat maxima without implying they belong to the same item). Show silhouettes/unknown entries and possible ranges after discovery.
- Separate private exhibit: unlimited collection from match-end pin decisions, paginated; one optional actual equipment item from final carried inventory including equipped items can be pinned after each match, both victory and elimination. This is a read-only archival snapshot including exact rolled stats, rarity, name, match date/placement/class/spec as available. Snapshot victim at elimination BEFORE PvP claim transfer; victim may archive item but never gain a playable copy. No fabricated or client-submitted item stats; server records final inventory. Proposed allow all item rarities, equipment only for v1 (skill item exhibits optional later). One pin per account/guest per match, idempotent. Allow choosing which archived items appear publicly; **public exhibit has limited slots** (proposed initial 8, configurable), private collection is unlimited. Never expose private item list, guest IDs or account credentials publicly. Allow unpin/delete from public selection; archive removal optional.
- Match history and stats per class (wins, kills, placement; no persistent power); account-level progression/cosmetics optional later. No payment system or ranked mode in v1.
- Spectate after death or leave; no spectator intelligence relayed to active player; use delay/limited camera if needed. Proposed disconnected players remain in world, can reconnect using session until match ends, no pause or free protection on reconnect.

## 12. Matchmaking and modes

24 participant slots. Fill empty slots with clearly identifiable bots after configurable queue timeout; human players can fill available slots before starting, no late join as participant mid-match by default. Bots play by same damage, resources, build/loot, augmentation and skill rules; use AI that cannot see hidden loot/filter or enemy internals unfairly. Personal training mode and private test/friend rooms in first planned release; training cannot award durable match statistics/exhibit/collection to prevent farming; decide private room progression policy (proposed disabled by default).
- Desktop pool: desktop users and mobile/tablet users who explicitly opt into PC crossplay.
- Protected mobile pool: only mobile/tablet users not opted into PC; desktop users cannot choose or enter it. Toggle offered only on mobile; default OFF (proposed). Match pool fixed at queue/join. Server enforces eligibility and prevents invitations circumventing rule. Browser identity/input can be spoofed; use best-effort classification and do not promise foolproof attestation, especially cross-platform browsers. If uncertain, route to PC pool or ask before joining, never silently send PC to mobile. No changing pool mid-match. Optional app-side signals improve classification later.
- Public solo unranked only in v1. Ranked definitely planned once fun/balance/netcode/player population are proven; teams and trading/sharing optional future modes. Future modes not required for initial build.

## 13. Scope and open decisions

**Requirements**: all decisions stated without proposed/example qualification above, especially phase loop, 24 players, one attack+one defense+dodge, resources, 3 equipment slots, rarity/roll model, owned/inherited skill-point ledger, three phase-exclusive augment groups, individual rerolls (3+PvP kills), one PvP trophy, filter editing only during Build, protected mobile pool, English, guest/accounts, private/training, pin/collection, procedural art and no persistent power.

**Proposed configuration to test and record, not silently hard-code as final**:
- Exact time-to-kill, skill damage, armor resistance scaling constant/caps, resource rates, HP baselines, cooldowns, status durations/stacks/CC immunity, boss damage credit tie rule.
- Starting map biome/size, loot density, rarity weights, reservation seconds (5), backpack capacity (12), public pin limit (8), mobile view/camera limits and bot fill wait.
- Exact specializations, item/skill/augment/monster names, numbers and effects; early examples are independent original content seeds, not immutable final balance. Build cutover status/reset policies, idle selection defaults, simultaneous elimination/tie, reconnect/spectate, guest merging, inventory full/trophy.
- Skill cap 3; do not introduce level-4 augment without explicit approval or isolate as later configurable design test.
- A small initial content target, not a promise: 3 classes, 9 specs, ~12 attacks, 6 defenses, 12 supports, 15 equipment bases, 6 legendaries, 12+ augments (enough eligible options per pool/class), 4 monster families, 1 boss. Expand only after core is playable/balanced. Content volumes and numerical examples are adjustable.
- Public game name, logo, sound identity, monetization, production hosting/vendor and account provider are not chosen. No paid services, publish or real-money systems without owner approval. Prefer remote test preview early because owner works mostly on a phone; deployment credentials/access and infrastructure still need setup.
- First milestone should be a working networked arena slice; full feature scope is a phased roadmap. See TECHNICAL_SPEC.md and CODEX_PROMPT.md.
