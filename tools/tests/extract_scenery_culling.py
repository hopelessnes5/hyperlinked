import re
import sys
from pathlib import Path

source = Path("src/hyperlib/renderer/culling.cpp").read_text(encoding="utf-8")
names = ("draw_a_scenery", "commit_scenery", "commit_scenery_flares", "info_has_markers", "commit_flares", "create_transform")
pattern = r"(?ms)^    (?:bool|void) grand_scenery_cull_info::(" + "|".join(names) + r")\(.*?^    \}"
matches = list(re.finditer(pattern, source))
if len(matches) != len(names) or {match.group(1) for match in matches} != set(names):
    sys.exit("Could not uniquely extract scenery culling methods")
Path(sys.argv[1]).write_text("namespace hyper {\n" + "\n".join(match.group(0) for match in matches) + "\n}\n", encoding="utf-8")
