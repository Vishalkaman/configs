from kitty.fonts import family_name_to_key
from kitty.fonts.common import all_fonts_map

# Priority order: mononoki -> JetBrains Mono -> 0xProto
PRIORITY_FONTS = [
    "mononoki",
    "Mononoki Nerd Font",
    "JetBrains Mono",
    "JetBrainsMono Nerd Font",
    "0xProto Nerd Font",
    "0xProto",
]

family_map = all_fonts_map(True)["family_map"]

selected = None
for name in PRIORITY_FONTS:
    if family_name_to_key(name) in family_map:
        selected = name
        break

if selected:
    print(f"font_family      {selected}")
    print("bold_font        auto")
    print("italic_font      auto")
    print("bold_italic_font auto")
