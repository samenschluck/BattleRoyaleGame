# Technical Specification — Project Arena
Revision 0.1 | Companion to GAME_DESIGN.md | 22 December 2026

## 0. Contract and delivery strategy
GAME_DESIGN.md is the product source of truth. This document proposes architecture, boundaries, data contracts, acceptance tests and a milestone roadmap. Numerical examples are test defaults, not final balance. If the technical design and a product requirement conflict, raise it and preserve the gameplay requirement. Track proposed decisions separately from owner-approved ones. Build and verify small vertical slices; don't claim later roadmap systems are implemented until they are functional. Maintain a README with exact run/test commands, developer dashboard instructions, a short changelog, and known limitations after every milestone.

Owner is usually using a phone. Make it possible to review code from a remote repository, and test from a browser link on desktop and phone as early as a suitable remote preview with a real game server is available. App packaging is later. Do not select or buy hosting, create public deployments/accounts, change domains, expose private profiles, or use production secrets without owner authorization. A frontend-only preview cannot demonstrate real multiplayer. Keep local development usable even if no remote runtime is available. Document what needs an owner action (e.g. repository connection and hosting access). Training and private multiplayer rooms are first-release requirements, not excuses to omit public multiplayer.

## 1. Recommended stack
- TypeScript strict across client, shared contracts and server.
- Vite + React for browser shell, responsive menus/HUD/build UI, router/state as needed; Phaser for 2D world/input/camera, procedural rendering and visual interpolation. Render world with WebGL and offer supported fallback/performance settings. No DOM-based physics/animation loop for all world entities.
- Node.js real-time authoritative game server using Colyseus rooms, schema/state replication and matchmaking. Use a candidate stable compatible version checked against its official documentation and lock dependency versions. Don't assume a feature from a different version.
- PostgreSQL with an appropriate migration layer for production persistent profiles, sessions, results, collection, archive and saved filters. For first local slice a memory repository is okay; clearly mark ephemeral. Use a testable persistence interface, not client-side localStorage as authoritative accounts. Local mocks/test DB must not accidentally connect to production.
- Capacitor wrapper for later Android and iOS mobile store packages: same web client and server, native networking/session lifecycle/safe area, app pause/resume and screen orientation. Test on real hardware; don't claim store acceptance or that a browser demo is already a native app. iOS signing/build and store submissions need appropriate Apple tooling/accounts. Keep backend URLs configurable.
- Vitest (or an equivalent unit suite) and browser E2E automation (Playwright or equivalent); real headless client/server integration; load harness and profiling. Use repository package manager/lockfile; choose one and document.
- Useful official documentation: https://phaser.io/oss/docs ; https://docs.phaser.io/phaser/concepts/input ; https://docs.colyseus.io/ ; https://capacitorjs.com/docs . Verify current stable versions and compatibility before installation; exact dependencies/versions must be reported in repo.

Architecture recommendation, not a requirement to migrate an existing project unnecessarily. In an empty repository use a small monorepo. If existing code, inspect first and propose equivalent structure.

## 2. Suggested repository boundaries

    /
      GAME_DESIGN.md
      TECHNICAL_SPEC.md
      CODEX_PROMPT.md
      README.md
      AGENTS.md              # repo-local working/test guidance if useful
      docs/
        DECISIONS.md         # approved requirements vs proposed tuning
        STATUS.md            # done, tested, blockers, next milestone
        CONTENT_AUTHORING.md
      apps/
        client/              # Phaser world, React menus/build HUD
        server/              # Colyseus room adapters, simulation orchestration, HTTP/account API
      packages/
        protocol/            # typed commands, events, public/private views, validation schemas
        sim/                 # framework-independent deterministic-ish game logic, unit testable
        content/             # data definitions, balance, registries, validation
      tests/
        integration/
        e2e/
        load/
      infra/
        local/               # local env sample, compose only as needed
        preview/             # opt-in deploy instructions, no secrets
      package.json
      [one package-manager lockfile]
      .env.example

Keep game simulation independent of Phaser, React, Colyseus transport and database, so server simulation and AI can run headlessly. No client physics state is authoritative. Client can share pure types and prediction-safe movement helpers and public content, never private match RNG or other players' hidden inventories/choices. Server imports content and simulation; Colyseus adapts state/event projections to transport. React consumes a stable view model/store from Phaser/network; avoid rebuilding React UI 60 times/sec. Centralized phase and input routing.

Use typed runtime schemas for every external message and content definition, not just TS assertions. Validate enum ids, finite numbers, value ranges, timestamps, entity ownership and lengths; reject invalid commands without side effects. Keep client/server protocol/content patch versions and fail gracefully on incompatible version. Pin dependency lockfile; record decisions. Avoid giant all-purpose files or hardcoded item-name conditionals.

## 3. Multiplayer model

### 3.1 Server ownership
One authoritative match room per solo game (24 slots including bots). Match entity IDs, server tick, phase, phase end time, alive/dead status, input admission, map collision, NPC behavior, movement, attacks/hitboxes, dodge/i-frames, cooldowns, resources, crit and RNG, damage, loot generation/rolling/reservations, inventory, point ledger, choices, boss damage credit and winner calculation reside on server. Client submits intentions only, never authoritative damage/hit/drops/skill level/positions. Validate inputs based on phase, alive status, ownership and current accepted build. Spawn and map generation use server seeds; visual decoration seed may be exposed, but never expose loot RNG/internal state.

### 3.2 Transport/timing
- Explicit state machine with authoritative monotonic clock and fixed simulation timestep. Proposed starting point 30 Hz simulation, 15–20 Hz outbound state patches, client render up to 60 FPS; profile with 24 participants and tune. These are starting settings, not measured promises.
- State transitions are server-driven; Broadcast phase deadlines relative to server clock; client displays calibrated countdown, never decides when to unfreeze. On server deadline resolve final valid commands in a deterministic order, commit the build, prepare/clear transition entities and reset once, then resume.
- Freeze uses simulation active-time for combat, reservation/CC/DoT and AI timers. Build timer uses wall/server monotonic time independently. No delayed attack command queued to fire across phase boundary: phase version/generation in commands, reject stale input, reset held flags on new phase unless deliberately re-requested. Avoid stale projectile/DoT ticks at transition.
- Use command IDs/sequence for deduplication and acknowledgements; rate-limit input events and expensive requests. Reliable high-level transactions for equip, claims, points, rerolls, pins. Idempotency for retries and reconnect. Snapshot/reconciliation and short interpolation buffer for motion, client-side local movement prediction if needed (collision-aware), server reconciliation. Do not blindly trust client timestamps; only bounded validation if lag compensation added later.
- Interest management/culling based on safe visibility; server spatial hash or grid for broadphase collisions, projectiles, pickups, nearby AI targeting. Use pooling and cap entity/proc counts; avoid O(n²) scanning all mobs/projectiles every tick. Separate world decoration from physics. Only broadcast needed visual events/collision/HP and public states, not opponent loadout inventories, precise hidden loot rolls, future random seeds, private filters and choices. Private messages or per-client state projections for these. Hidden loot may have server-authorized per-user views; no exposing everything and merely hiding in CSS.

### 3.3 Commands (illustrative, versioned)
Use normalized direction/aim vector, not screen coordinates, validate length, freshness and finite values. Command categories example:

| Command | Allowed phases | Server checks |
|---|---|---|
| joinQueue / leaveQueue / createPrivate / joinPrivate | menu/lobby | authenticated/guest session, room ID/code, platform pool, rate limit |
| selectClass / selectPreset | lobby | allowed IDs and eligibility, freeze on match start |
| move / aim / attack / defend / dodge / reload | Combat | phase generation, alive, current ability, protection, resource/cooldown, inputs |
| setLootFilter / selectPreset | lobby, Build | player's own preset, schema, permitted rules; no combat updates |
| equip / unequip / delete | Build | ownership, slot compatibility, class skill tags, capacities, no duplicates, atomic swap |
| skillPointDelta (+/-) | Build | equipped skill instance, cap, ledger/refund provenance, idempotency |
| claimTrophy | Build | claim owned/unresolved, victim snapshot choice, inventory space, one selected item |
| chooseSpec / chooseAugment / rerollAugmentOption | appropriate Build | correct checkpoint, class/pool eligibility, offered handle, token count, not already selected |
| ready | Build | mark UI ready, server remains phase authority |
| archivePin / publicExhibitUpdate | results/menu | eligibility, final snapshot, owner, one per match, public slot cap |

Server-generated integer/entity IDs and unique item instance identifiers; no arbitrary client-defined IDs. Reject unknown target IDs. Never use display name as authoritative identity.

### 3.4 Rooms/pools
- Lobby/queue category PC includes desktop and mobile opt-ins; protected Mobile excludes desktop. Mobile-only toggle offered only when eligible. Server admission, including room invitation/reconnect, must preserve selected pool; when device is ambiguous don't admit to protected pool. Browser device evidence is not secure attestation; document limitation and improve native signals later. Never guarantee impossible anti-spoofing.
- Bot-fill queue after configurable wait; spawn exactly 24 participant slots for normal public game. Bots are server AI issuing the same validated gameplay actions, not external fake connected players or privileged damage. Training/private can have configurable player/bot counts for QA; separate reward eligibility.
- Private rooms with generated short join code or invite token, not public by default; host can start within test limits; actual multi-client tests. Training mode isolated with dev helpers available locally or authenticated dev role on private preview; never in public/ranked.
- Disconnect/resume with expiring reconnection handle; retain player in match, no resource refill, pause or i-frame grant; deny duplicate player instances; dead users reconnect to results/spectator. Define timeout and AFK cleanup. Server restarts during in-progress matches may abort in early prototype; report this limitation rather than fake persistence.
- Spectator data should not enable unfair remote intel (delayed/restricted as appropriate). No chat system initially unless owner explicitly requests one.

## 4. Data contracts and content pipeline

### 4.1 Definitions vs instances
All content definitions are versioned validated data; instances hold mutable state separate from definition. Item ID and definition ID distinct. Public definitions may be shared to display tooltips. Server-side generation uses actual vetted definitions, not client-provided stats. Save match content version; archives store immutable display snapshot as-is, so future balance patches do not rewrite old rolls.

Illustrative TypeScript shapes (not final API):

    type Rarity = "common"|"uncommon"|"rare"|"epic"|"legendary";
    type StatRoll = { stat: StatId; op: "flat"|"increased"|"more"|"set"; min: number; max: number; unit: string; condition?: EffectId };
    type ItemDef = { id: string; name: string; slot: "weapon"|"armor"|"amulet"; classAffinity?: ClassId[];
      fixedByRarity: Partial<Record<Rarity, StatRoll[]>>;
      affixPoolId?: string; legendaryEffects?: EffectRef[] };
    type ItemInstance = { uid: string; defId: string; rarity: Rarity; rolledStats: RolledStat[]; effectRefs: EffectRef[]; contentVersion: string };
    type SkillDef = { id: string; role: "attack"|"defense"; allowedStartClasses: ClassId[]|"all";
      tags: SkillTag[]; resourceType: "energy"|"mana"|"magazine"|"cooldown"; levelSpecs: [LevelSpec, LevelSpec, LevelSpec];
      supportCapacity: number; projectileOrHitSpec: HitSpec; effects: EffectRef[] };
    type SupportDef = { id: string; compatibility: TagPredicate; levelSpecs: [LevelSpec, LevelSpec, LevelSpec]; effects: EffectRef[] };
    type SkillInstance = { uid: string; defId: string; kind: "active"|"support"; ownUpgrades: number; inheritedUpgrades: number };
    type PointLedger = { totalOwnedEarned: number; availableOwned: number; allocatedOwnByUid: Record<string,number> };
    type AugmentDef = { id: string; group: 1|2|3; allowedStartClasses: ClassId[]|"all"; effects: EffectRef[]; description: string };
    type SpecializationDef = { id: string; startingClass: ClassId; primaryEffect: EffectRef; supportingEffects: EffectRef[] };
    type LootRule = { source: SourceId; rarityWeightsByRound: number[][]; categoryWeights: Record<string,number>; classAffinityWeight: number; rollsPerSource: Distribution; reserveSeconds: number };

Use runtime and build-time schemas to check unique IDs, references, stat operation/units, exact normal rarity fixed/random counts, no invalid min/max, valid affix pools, nonempty pool by class/checkpoint sufficient for rerolls, valid tags, class eligibility, 3 level definitions, support capacity, specialization count and effect counts. Legendary affix identity fixed; fixed stat can use min=max; random affix pool not applied to Legendary. Drop config separate from roll config. A new combination of existing effects should require content data only. Truly new effect semantics require a new tested handler, not eval or executing strings from content.

### 4.2 Effect engine
Explicit stat graph/effect registry with typed parameters and conditions (e.g. modifiers, conversion, apply status, extra projectile, chain, refund resource, repeat attack, heal/shield, summon). Model events with source actor/owner and unique attack/cast/projectile/hit/event IDs, tags, current phase, per-attack snapshot, source chain depth. Effects install/uninstall/recompute on committed build changes and phase transitions; conditions evaluated at well-defined times. Derived stat cache invalidation for gear/status/specialization/augment/remove; never stack modifiers a second time on re-equip. No arbitrary script evaluation, content-supplied JS, global registry mutation in hot loop.

Damage pipeline (document exact final semantics; initial default):
1. Accept attack, verify eligibility, charge resource, set cooldown, snapshot relevant offensive variables, generated projectile count and spread.
2. On eligible collision, create per-hit context with target, distance, current resources if condition requires dynamic, and remaining chain/penetration. Check hit limits, dodge/phase protection and friendly/owner rules.
3. Build typed base+flat components, apply validated conversion once, group additive and multiplicative modifiers without duplicate application when source/destination tags overlap.
4. Server RNG roll crit for this hit, apply multiplier to eligible components, defender armor/MR per component, shield/HP, clamp bounded values. Avoid negative damage, divide-by-zero, NaN and overkill credit.
5. Apply allowed statuses/events/conditional procs. Process damage attribution, death and one kill/loot claim exactly once. Enforce proc scopes and recursion/damage-event budgets to avoid unbounded loops; explain whether secondary hits can crit/trigger effects by content. Separate cosmetic damage feedback from authoritative event.
6. Reconcile resource refund only once and clamp. Test simultaneous projectiles, multi-target, one target receiving many hits, status DoT and minion owner attribution.
Chain terminal logic: select valid next target before applying terminal damage; maintain visited target IDs and remaining jumps for each projectile. When no eligible next target exists, add proposed 10% per unused jump to terminal hit. No recalculation of previous hit, no re-hit same target unless special. Other content-specific per-target caps/damage falloff controlled data-side.

### 4.3 Skill ledger invariants (high-risk)
Implement pure reducer/transaction layer with tests before full loadout UI. Maintain owned and inherited upgrade counts independently. On equip/unequip/remove, refund only own upgrades; preserve inherited on item when moved to reserve (unless explicitly dropped/deleted); inherited decrement destroys, never refunds. In minus operations refund own first. PvP trophy transfer sets own=0, inherited=previous displayed level-1; no copying owned budget; claim only one item from final immutable victim snapshot. All mutation validates cap and equipment layout. Unit-tested invariant available + allocated owned = earned, where inheritance is outside equation. If item receives an extra slot or level-cap exception in future, change typed content/test/invariant explicitly, never permit cap overflow accidentally.

### 4.4 Loot, boss and filter transactions
Authoritative spawn uses weighted seeded server RNG independent of filters. Choose exact affix count and distinct keys, roll in per-def ranges (Perfectionist effect defined on acquisition-generation boundary; choose and document when applied, not rerolling someone else's boss/PvP item). Boss damage ledger: actual attributable HP/shield damage policy consistent; no overkill, count owner minions, deterministic ties, living eligible winner. Reservation stored with simulation-time expiration, server denies competing pickup until public; collision pickup atomically verifies filter, space, alive, phase, world item instance. Unique item removed from world exactly once. Hidden by filter for one client does not prevent other valid pickups. Reserve view filters server-side to avoid unnecessary metadata leaks. Combat cannot equip/delete/drop/modify filter. Build changes filter using validated declarative rules; never eval arbitrary user expressions.
Victim final snapshot frozen before deleting playable state; trophy claim record contains eligible handles and immutable roll/level snapshot. Claim result one item, all other claims/handles revoked for that kill as appropriate. No physical duplicate of trophy; archive is non-playable snapshot, not an item instance. Each claim and kill reward idempotent. Allow explicit deletion/swap to make space. Archive pin may occur after victim eliminated or after winning, associated with result and final snapshot; no client-supplied fake rolls.

## 5. UI/rendering design

- World rendered independently with Phaser, camera focused on local player. Procedural graphics created by layered basic paths, deterministic irregular shapes, material-pattern fills, highlights/shadows, low-cost particles. Generate texture atlas/cached draw output from seeds where useful (not custom imported sprite dependency). Server collision geometry independent of cosmetic detail. No copyrighted game assets, branding, replica maps or UI. One original biome initially; visual distinction between loot grades (icon/text + color), players, friendly minions, enemies, danger telegraphs.
- Landscape smartphone safe area, no mandatory hover, browser context menus/scroll/zoom do not interfere with game input. Mobile build phase has touchable card compare/equip and +/− controls; adaptive view model, virtualized archive/inventory when large; no tiny text. Desktop and mobile camera limits ensure fairness. UI strings in English localization catalog.
- Client prediction/smoothing and pre-cached graphics enable mobile responsiveness. Avoid massive canvas rebuild each tick, unbounded particle generation, high-DPI performance death. Adaptive resolution/quality and animation limits; use reduced motion settings. Target 60 FPS desktop and playable 30–60 FPS on representative mobile, test and report measured results instead of guaranteeing them.
- Build staged flows must share same 30-s server deadline. Augment options include individual reroll control and token count. Item tooltip shows actual rolled value and legal range, fixed/random distinction, flags for unique effect/compatibility. Skill owns/inherits preview and refund warning. Trophy overlay not modal lock that prevents choices at deadline. UI actions await server response; display rejection rather than optimistic permanent inventory changes.
- Public menus separate from game HUD. Training tools gated in local/dev/private training only; production UI must not expose arbitrary spawn/give commands. Keep diagnostics visible to owner in developer test mode: ping/tick/FPS, resource and damage breakdown, map seed, entity counts, phase/time, skill ledger (self only), event log. Never publicly broadcast private info or hidden opponent stats.

## 6. Persistence and account lifecycle
Use stable server-generated guest session token and optional real account. Persist account using well-tested auth library/provider and established password/session patterns if email/password chosen; no custom crypto/plain-text passwords. API auth and websocket join both enforce same session identity. Store auth secrets in host environment; only public service URLs in frontend; no credentials in repository, artifact or debug output. Production uses HTTPS/WSS, secure cookie/token policy, rate limits, origin allowlist, schema validation and scoped access. Profile display name length/sanitization and privacy. No real sign-in credentials requested from owner unless needed for explicit deployment action.
Account flow: guest can play immediately; if registering/linking, atomically attach eligible guest presets/history/collection to authenticated owner with unique dedup IDs; document what happens if account already exists (merge policy with no duplicates, explicit consent where needed). Game power is never permanent. Local-only guest config may be lost on device/storage clear; cross-device sync requires account.
Suggested DB tables/collections (normalized or typed JSON where justified):
- accounts, sessions/guest identities, profiles/settings, presets (private), matches (authoritative results), player_match_results, final_inventory_snapshots (short retention unless pinned/required), legendary_discoveries, exhibit_pins, public_exhibit_slots.
- Unique match-player result and one pin per owner/match; pin has immutable item snapshot incl. exact stats/content version; separate public slots relation and cap. Private archive paginated, no arbitrary fixed total cap; public selection default 8 configurable; expose only selected public entries. Legendary best-roll records avoid claiming a composite perfect item if maxima on different instances. Count acquisition idempotently; training/private-test progress ineligible by default. Keep deletion/account privacy policies explicit; no production collection write until match result validated.
- Commit match result with transaction/idempotency and unique match ID; do not perform DB network writes on every simulation tick. Persist profile asynchronously and retry safely, handle interrupted save without falsely displaying success. Separate match room temporary state from persistent collection. Dev/staging fake users separate from live data.

## 7. Development roadmap and acceptance gates

Do not build the whole roadmap in the first Codex run. Ship tested milestones. Each phase must supply exact local/preview instructions, runnable tests, current STATUS.md, changes, and known blockers. Preserve central contracts and backwards migration; test before proceeding. A milestone can include small prerequisites from later sections if necessary, but don't add fake menu entries for unimplemented systems.

| Milestone | Work and completion evidence |
|---|---|
| M0 — Bootstrap | Read design and repo, choose compatible stable stack, strict TS workspace, lockfile, shared protocol and sim stubs, lint/typecheck/unit/build scripts, env sample, private preview plan. No production service required. |
| M1 — Networked arena vertical slice | Functional client+server run command, real websocket room with two distinct browser clients (not client-only fake bots), seeded original arena with walls and simple destructibles, procedural art, class selection placeholder with real defaults, movement/aim/hit/HP/death server authority, desktop and touch landscape controls, camera, latency/connection status. Minimal private join code or dev test room. Real remote server-backed preview if owner already provided access, otherwise repeatable deploy instructions. Basic automated two-client and input validation tests. |
| M2 — Combat systems | Energy exhausted slowdown & damage penalty/recovery, mana/cooldowns, finite-mag reload, defensive and dodge i-frames, typed hit/crit/conversion/armor/MR/status/proc engine. At least one real attack and defense per class; tests independent of renderer. Initial 24-entity load scenario. |
| M3 — Complete round loop | 60 s combat/30 s Build authoritative phase freeze, 3 s protection, healing 30% missing once, dynamic zone, map refresh, PvE/destructible drops, elimination/last survivor. Timer/late input/phase tests; spectators/basic reconnect. |
| M4 — Loot/build and skill ledger | Equipment rarity/rolled affixes, legendary mechanism hooks, automatic reserved/public loot, PvP claim, filter presets/edit in Build, inventory capacity/compare/delete/equip, compatible attack/defense/supports, own/inherited upgrade +− budget and PvP level transfer. Comprehensive transaction tests, functional touch UI. |
| M5 — Specialization/augments | One of 3 specs per class after round 2, exact fixed-group augments after 1/3/5, 3 initial tokens +1 PvP kill, reroll one option, chosen irreversible; data validation and meaningful single-target variants. Expand examples carefully. |
| M6 — Matchmaking and modes | Exactly 24 public slots with bot fill wait, PC and protected mobile queues with opt-in rule, bot fairness and AI, private invite room and isolated developer training. Two physical devices if possible and bot/load harness; report simulated vs real users. |
| M7 — Guest/account and persistence | Guest immediately playable, upgrade/account sync, profile/private presets, results snapshot, Legendary discoveries, private archive unlimited pagination and public limited slots, pin one item per match, non-playable archives, history. Real persistence and authorization/migration tests. Training/private-test rewards disabled by default. |
| M8 — Playtest and hardening | Content target expansion, real mobile usability and performance, balancing (PvP 1v1 and farming, no lethal unavoidable spawn bursts, fair starts, proc limits), persistence/queue/reconnect stress, error handling, accessibility/readability, privacy/security review. Deployment setup with authorized credentials, logs/metrics, backups, rate limits. |
| M9 — App packaging | Wrap same web client in Capacitor, landscape, lifecycle/networking/auth, Android/iOS device tests, app metadata/signing/store review plan. Do not imply app store publication without owner approval and actual verification. |
| Later | Ranked, teams/sharing, cosmetic monetization, more biomes/content, seasons, additional language. No ranked before balance and population validation. |

### Required regression tests
Write actual tests, not just descriptions. For fixtures use tiny adjustable test timers and deterministic RNG; production timers must remain 60/30/3. Prioritize pure domain and integration tests plus real browser flow.
- Reject client teleport, excessive input/attack rate, NaN/vector abuse, stale sequence/phase commands, client-supplied damage/stats/loot, wrong-room actions; duplicate messages never duplicate awards. Disconnect/reconnect identity doesn't create second actor.
- 2 browser clients observe same movement/hit/death/timer. Simulated 24 entities/bots run under defined tick budget without runaway entity count; report ping/CPU/tick/p95/memory measured and environment. Actual mobile touch controls and aim usable; report only devices tested.
- All entities and combat timers frozen during Build, exactly one point & one heal per survivor per completed round; phase clock not editable by client. Old projectiles cannot hit through transition; initial 3s subsequent combat protection cannot be used to attack; movement allowed. End immediately on last alive.
- Attribute conversion preserves intended total and modifier not double-applied; crit independent per hit seed; multi-hit caps/content exceptions; chain no revisit, unspent jump bonus single target; dodge correct i-frame and no attack; DR caps, CC nonpermanent and procs bounded. Energy fallback (slow/low damage) and delayed regen, mana insufficient cast, manual/auto reload, mag cap/refund. No infinite mana/ammo/regen/re-equip exploit.
- Rarity exact counts/ranges, valid affix pool, Legendary predefined property identity, fixed/rollable per stat, rarity distribution separate from ranges, max-roll augment scoped; deterministic RNG test. Reserved drop denied to rival until active-time expires, freeze keeps timer, public afterwards; boss highest damage not last hit; duplicate pickup atomic, filter changes future unclaimed visibility but never alter RNG; full injury/inventory behavior safe.
- Class weapon free; wrong active role denied; class-specific active and support compatibility enforced; no combat build edits; no drops/trading. Equip/swap/delete/refund atomically.
- Owned/inherited cases in GAME_DESIGN §7: own + inherited level 3, subtract own first, subtract external without refund; replacement refunds old own only; repeatedly swap, delete, loot level 3, re-equip, kill/reconnect/retry; point conservation with bonus points; maximum cap. Trophy snapshot one per kill, no duplicate; PvP grants one reroll; boss only if configured.
- Group1 only round1, group2 only round3, group3 only round5; class-restricted or universal valid; initial 3 tokens, individual reroll changes exactly one valid option, no duplicate current options, no token loss if no candidate, carryover and kill addition, no reroll after choose; permanent spec after round2.
- PC cannot join protected mobile under normal server policy; mobile default separate, opt-in can join PC; queue invite can't circumvent; ambiguous browser limitation documented; bots count toward exact 24. Training/private non-reward by default.
- Guest can enter without account, eligible progress merges once; user A cannot read user B private exhibit/presets or mutate archive; one pin actual final item per match regardless of placement; public capped, private paginated, archived item never appears in new match inventory. Historical stats unchanged on patch. No secrets committed.

## 8. Preview/hosting and phone-first workflow

Owner is mostly on phone. Aim for easy remote collaboration:
1. Use a private code repo or existing owner-approved project; don't publish source by default. Store the three design files at root. Make small commits with human-readable status; optional code review/checklist between milestones.
2. Single documented local dev start (e.g. package manager dev, launches client and server; exact commands based on chosen setup). Provide env sample: game websocket endpoint, HTTP API base, environment mode, origin allowlist. No required paid account for local unit/integration.
3. Early shareable development preview needs both client and reachable long-running multiplayer websocket backend. Prefer an owner-approved host with TLS/WSS, persistent process/connection support and eventually DB. Local phone test possible via LAN (PC dev server binds LAN only when owner permits; do not expose to internet by opening router ports). Remote preview isn't guaranteed by browser static hosting or Codex environments.
4. If no host/repo authorization, prepare reproducible deployment config/instructions and stop before account actions/costs. Explain whether owner needs PC for signing, platform SDK, or setup. Don't promise the owner never needs a computer; web playtesting can be phone-first, native iOS builds/signing require appropriate tooling.
5. Record an explicit URL only after successful verified deployment; verify actual websocket from two distinct clients, private room, phone-sized UI, status endpoint. Test different connections if available. Never call a static mock multiplayer.
6. Later production: isolate dev/staging/prod, logs without private data, room liveness/health checks, metrics tick/latency/players, backups and migrations, graceful shutdown, cost controls and region selection (latency). No one-platform client-side authority or security through obfuscation.

## 9. Definition of done and limitations
A feature is implemented only if a real user can execute it, state is enforced server-side, tests pass and known limitations are recorded. Do not claim tests/devices/hosting/store review not actually exercised. Separate content completeness from core mechanics. No placeholder menu pretending a future system works. Don't add unrelated paid integrations, AI-generated/copied proprietary game art, speculative ranking, real money or trading. Owner wants an original game and a maintainable editable codebase; protect their approved decisions and ask before irreversible infrastructure choices.
