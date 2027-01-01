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
