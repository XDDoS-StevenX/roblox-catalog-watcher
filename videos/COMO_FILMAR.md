# How a video with characters is filmed (method of Gingerbread Pal and the price video)

1. `set.luau` builds the place (map, people, light, sky). `actor.luau` moves everybody, one function of time per scene, 30 fps.
   In `precio/`, `mk_actor.py` joins the shared part, `steps.luau` and `scenes.luau` into `actor.luau`.
2. Compile both with `luau-compile --null`, commit, and load that commit in the filming copy (never in the real game).
3. In Play, on the client: `ReplicatedStorage.Do:Invoke("film", {scenes})` while Studio records. At most 30 s per take.
4. `gingerbread/gcut.py take.mp4 OUT 1,2,3` turns the take into numbered frames, one folder per scene. Add a word at the end for a quick half-size draft.
5. Check before mounting: `revisor/audit.luau` in Play (bodies), `revisor/revisar.py OUT 1,2,3` (flashes, jump cuts) and
   `revisor/sheet.py OUT SCENE FROM TO STEP sheet.jpg - COLUMNS WIDTH` to see consecutive frames side by side.
6. `montar.py` adds texts, cards and sounds. Render a few single frames first, then the whole video, and look at frames of the finished file.

Reusable: the walk, the gestures and the face swap of `gingerbread/actor.luau`; the market and the animated chart of `precio/`.

## Natural acting: `movimiento/motion.luau` (use it in every new video)

The old poses were sums of sines: every joint arrived together and the legs were frozen. `Motion` replaces them.

**Act by hand with `Mo.hold`; use emotes only for walking and idle.** Steven found the version acted with emotes (`pelea_v1.luau`) "un poco raro": emotes fold block arms through themselves and tear the waist.

- `Mo.hold(body, side, t, {second, pose, second, pose...}, S, snap)`: a pose is where the hand is, from the chest: {outwards, up, forwards (negative), palm=V}. It winds up, goes past and settles.
- Few clear beats. One acts while the other listens; each gesture answers the one before.
- Open the bodies to the camera; keep a raised arm below the faces behind it.

1. `node movimiento/clips.mjs` downloads the emotes; `node movimiento/ensayo.mjs movimiento/pelea.luau OUT 0 999 3` rehearses without Studio (about 20 s). Look at every frame around each join.
2. `Mo.plant(body, function(t) Mo.perform(body, root, {clips...}, t, S, {add=...}) end, t, len, S, groundY)`: acting whose feet stay put and take steps.
   `add` puts turns on top (`Mo.turns`), timed with `Mo.snap`: wind up, 3 frames of movement, a little past, settle.
3. `Mo.stride` gives the speed at which a walk does not skate. `Mo.height` gives the root height with straight legs: never type it by hand.
4. Then `Mo.reach` (hands, by the shortest way: the far hand, so that no arm crosses chest or face), then `Mo.look` (head) and the eyes.
5. Example of a whole scene: `movimiento/pelea.luau` (acting, logic gate) and `movimiento/pelea_studio.luau` (scene 66 on the real bodies, set and faces).
   `movimiento/cargar.luau` loads actor, Motion, acting and emotes in a COPY of the filming place.
6. Traps: turn bodies about 45 degrees towards the camera; two people never mirror each other (other clip, other second, other height of the hand);
   in a handover the receiver's hand waits beside the giver's and only closes in when the giver lets go; `T*(v)*S` scales the world position, write `T*(v*S)`.

### Action, faces and waiting (motion.luau sections 5 to 7; example: movimiento/salto.luau, scene 67)
- `Mo.rows(t,names,rows)`: a table of keys, one row per moment. `Mo.figure(M,S,k,at,q)`: body from hips, chest, head and the two feet said in world units (k = .8 for a child). `Mo.falls(list,X,k)`: steps that land and stay where they land.
- Hold the top of a jump and of a kick with a story-time `warp`: 8 to 12 frames almost still, the rest fast. Wind-up first, the other person reacts while the hit still lasts.
- `Mo.face(t,{second,"name",...},blinks)` + `Mo.gaze`: brows first, mouth after, big changes behind a blink. Set FaceControls with it directly (see salto_studio.luau); LidTightener does not exist there.
- `Mo.wait(t,seed)`: somebody waiting moves unevenly and never in a loop; give him something to do and a reaction of his own.
- Side silhouettes: nobody dressed in the same colour behind; look for posts between the camera and the faces (ray from the camera).
- Skin in hands and feet only shows with a real shirt and trousers; painting the parts paints the whole limb.
- New props and people of a set: salto_set.luau, in Edit, then cargar.luau.
- **Calm heads, always** (Steven: "muy rapidos"; they reached 2800 degrees a second, now 150 at most, 170-185 where the chest carries them). The acting asks for a turn, `Mo.calm(rec)` takes the jerks out of the whole path first and `Mo.headAt` puts it on the body, a little after the eyes; then `Mo.gaze`. Example: the two lines with `S_.heads` in salto.luau. audit.luau says HEAD TURNS TOO FAST above 200.
- **Real clothes on everybody** (Steven, 1 Jan 2027): a shirt and trousers from the catalog, never a body painted in plain colours, background people too. audit.luau says NO REAL CLOTHES.
- **Nobody walks backwards** unless he steps away from something. Facing right is yaw -pi/2 (or 3pi/2), facing the camera pi, facing left pi/2: turning from the camera to the right is PLUS pi/2. audit.luau says WALKS BACKWARDS.
