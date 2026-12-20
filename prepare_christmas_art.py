"""Convert original generated source sheets into the runtime 20-pose format."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent
ART = ROOT / "art"
SOURCE = ROOT / "asset-source"
SHEETS = SOURCE / "bosses"
NAMES = ["selmon_bhai", "barroz_pappa", "vijay_na", "putturumees",
         "balayya_garu", "odiyan", "sampoornesh_babu", "govind_raj"]

def open_source(folder, name):
    with Image.open(folder / (name + ".png")) as image:
        return image.convert("RGBA")

def cut_grid(image, columns, rows):
    # Use low-alpha gutters near ideal row/column boundaries. The source
    # drawings vary slightly in spacing, so account for each row separately.
    alpha = image.getchannel("A").point(lambda a: 255 if a > 100 else 0)
    def cut_axis(mask, count, horizontal):
        size = mask.height if horizontal else mask.width
        cuts = [0]
        for n in range(1, count):
            center = round(n * size / count)
            radius = max(4, round(size / count * .09))
            def ink(i):
                strip = mask.crop((0, i, mask.width, i+1) if horizontal
                                  else (i, 0, i+1, mask.height))
                return strip.histogram()[255] + abs(i-center)*.07
            cuts.append(min(range(center-radius, center+radius+1), key=ink))
        return cuts + [size]
    ys = cut_axis(alpha, rows, True)
    result = []
    for y1, y2 in zip(ys, ys[1:]):
        xs = cut_axis(alpha.crop((0,y1,image.width,y2)), columns, False)
        for x1,x2 in zip(xs,xs[1:]):
            pose = image.crop((x1,y1,x2,y2))
            # Remove semi-transparent fringe before resizing. Retain opaque art.
            mask = pose.getchannel("A").point(lambda a: 255 if a>=128 else 0)
            bounds = mask.getbbox()
            if not bounds:
                raise ValueError("Empty pose cell")
            pose.putalpha(mask)
            result.append(pose.crop(bounds))
    return result

def make_atlas(name):
    initial = cut_grid(Image.open(SHEETS / (name+".png")).convert("RGBA"),4,3)
    extra = cut_grid(open_source(SHEETS, name+"_combat"),4,2)
    # Existing gameplay poses: idle, step, anticipation, punch, lunge,
    # crouch, crouch punch, sweep, uppercut, jump, knee, kick, high kick,
    # aerial kick, projectile, guard, recoil, falling, down, victory.
    frames = [initial[0],initial[2],initial[4],initial[5],initial[5],
              initial[3],extra[3],initial[8],extra[2],extra[0],initial[6],
              initial[7],initial[7],extra[1],initial[10],initial[9],
              extra[4],extra[5],extra[6],initial[11]]
    # Keep the character height consistent across all key poses. Weapons
    # and flying kicks may be larger than the standing body.
    scale = (122 if name=="balayya_garu" else 114) / initial[0].height
    atlas = Image.new("RGBA",(1040,512))
    for i, pose in enumerate(frames):
        factor=min(scale,190/pose.width,124/pose.height)
        pose=pose.resize((max(1,round(pose.width*factor)),
                          max(1,round(pose.height*factor))),Image.Resampling.NEAREST)
        # The lower part of the pose gives a stable anchor for standing
        # and lunging frames, while airborne/knockdown poses use center.
        anchor=pose.width//2
        if i not in [7,9,13,17,18]:
            bottom=pose.getchannel("A").crop((0,int(pose.height*.7),pose.width,pose.height)).getbbox()
            if bottom: anchor=(bottom[0]+bottom[2])//2
        x=max(0,min(208-pose.width,94-anchor))
        y=126-pose.height
        atlas.alpha_composite(pose,(i%5*208+x,i//5*128+y))
    atlas.save(ART/(name+".png"),optimize=True)
    print(name, "20 poses", atlas.size)

def make_grid_atlas(name):
    """Pack a generated 5x4 complete pose sheet into the shared runtime grid."""
    source = SHEETS / (name + "_sheet.png")
    if not source.is_file():
        return
    frames = cut_grid(Image.open(source).convert("RGBA"), 5, 4)
    scale = 114 / frames[0].height
    atlas = Image.new("RGBA", (1040, 512))
    for i, pose in enumerate(frames):
        factor = min(scale, 190 / pose.width, 124 / pose.height)
        pose = pose.resize((max(1, round(pose.width * factor)),
                            max(1, round(pose.height * factor))), Image.Resampling.NEAREST)
        anchor = pose.width // 2
        if i not in [7, 9, 13, 17, 18]:
            bottom = pose.getchannel("A").crop((0, int(pose.height * .7), pose.width, pose.height)).getbbox()
            if bottom:
                anchor = (bottom[0] + bottom[2]) // 2
        x = max(0, min(208 - pose.width, 94 - anchor))
        atlas.alpha_composite(pose, (i % 5 * 208 + x, i // 5 * 128 + 126 - pose.height))
    atlas.save(ART / (name + ".png"), optimize=True)
    print(name, "20 poses", atlas.size)


ARENAS=[
    ("dance_castle","dance_mahal","christmas_castle"),
    ("warrior_junction","warrior_arena","christmas_junction"),
    ("mahasabha_mana","mahasabha","midnight_mana"),
    ("cinema_club","christmas_cinema","midnight_club")
]

def make_arenas():
    for source,top,bottom in ARENAS:
        image=open_source(SOURCE / "arenas", source+"_arena").convert("RGB")
        for index,name in enumerate([top,bottom]):
            section=image.crop((0,index*image.height//2,image.width,(index+1)*image.height//2))
            # Runtime scroll textures are exactly 830x376. Fit without distortion.
            from PIL import ImageOps
            section=ImageOps.fit(section,(830,376),Image.Resampling.LANCZOS,centering=(.5,.62))
            section.save(ART/(name+".png"),optimize=True)
            print(name,section.size)

if __name__=="__main__":
    make_arenas()
    for name in NAMES:
        make_atlas(name)
    for name in ["dev_ji", "rizz_khan"]:
        make_grid_atlas(name)
