"""Build local Godot atlas resources from the three original licensed sheets."""
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile
from subprocess import check_output

root = Path(__file__).resolve().parent
inbox = root / "assets_inbox"
game = root / "desync-starter"
sheets = game / "art/bosses"
resources = game / "visuals/bosses"

# Each pose uses a row-major start cell, count and frame rate.
packs = {
    "clockwork": ("Mecha-stone Golem 0.1.zip", "Mecha-stone Golem 0.1/PNG sheet/Character_sheet.png",
                  "ddba9071c456acf6aa640e04aa996480b036ab75dd5b8196a64f6a02476c27d1", 100, 10,
                  dict(idle=(0,4,6), guard=(10,8,10), attack=(20,9,12), hurt=(30,8,14), death=(70,14,13))),
    "depths": ("Dead.rar", "Dead_anin.png",
               "b20c1df3e0148a9ab5e62d4ac38932ff0be21601e3b9bfd9b719434cb7fcff9b", 80, 12,
               dict(idle=(0,8,9), attack=(12,8,14), hurt=(24,2,8), death=(36,12,12))),
    "timeline": ("NightBorne.zip", "NightBorne.png",
                 "ed65a2f186a1f963de99720d8cd5bf4317c4c3c54f69524dd6be0f5157876467", 80, 23,
                 dict(idle=(0,9,10), run=(23,6,12), attack=(46,12,16), hurt=(69,5,14), death=(92,23,16))),
}


def install(world, archive, member, expected, size, columns, clips):
    target = sheets / (world + ".png")
    if (inbox / archive).is_file():
        if archive.endswith(".rar"):
            data = check_output(["unrar", "p", "-inul", str(inbox / archive), member])
        else:
            with ZipFile(inbox / archive) as package:
                data = package.read(member)
    else:
        data = target.read_bytes()
    if sha256(data).hexdigest() != expected:
        raise ValueError(f"Unexpected sheet in {archive}. Review the source and frame layout.")
    if not target.exists() or target.read_bytes() != data:
        target.write_bytes(data)
    lines = ['[gd_resource type="SpriteFrames" format=3]',
             f'[ext_resource type="Texture2D" path="res://art/bosses/{world}.png" id="sheet"]']
    animations = []
    for clip, (start, count, fps) in clips.items():
        frames = []
        for i in range(start, start + count):
            x, y = (i % columns) * size, (i // columns) * size
            lines.extend([f'[sub_resource type="AtlasTexture" id="cell_{i}"]',
                          'atlas = ExtResource("sheet")', f'region = Rect2({x},{y},{size},{size})'])
            frames.append('{"duration": 1.0, "texture": SubResource("cell_%d")}' % i)
        loop = "true" if clip in ("idle", "run", "guard") else "false"
        animations.append('{"name": &"%s", "speed": %d, "loop": %s, "frames": [%s]}' %
                          (clip, fps, loop, ", ".join(frames)))
    lines += ["[resource]", "animations = [" + ", ".join(animations) + "]"]
    (resources / (world + ".tres")).write_text("\n".join(lines) + "\n")
    print(world, "OK")


if __name__ == "__main__":
    sheets.mkdir(exist_ok=True)
    resources.mkdir(exist_ok=True)
    for region, args in packs.items():
        install(region, *args)
