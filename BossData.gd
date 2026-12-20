extends RefCounted

# Stable fight IDs match existing saves. ID 30 is the optional challenger.
const PROFILES={
    3: {"moves":[21,22,24,30], "range":90, "style":-22, "super":"rush"},
    5: {"moves":[30,21,24,20], "range":85, "style":-25, "super":"rush"},
    8: {"moves":[19,27,29,24], "range":165, "style":32, "super":"ghost"},
    11:{"moves":[30,20,22,24], "range":80, "style":-23, "super":"rush"},
    14:{"moves":[27,30,24,21], "range":90, "style":-12, "super":"rush"},
    17:{"moves":[28,29,24,22], "range":115, "style":-8, "super":"slam"},
    20:{"moves":[27,31,21,24], "range":105, "style":3, "super":"ghost"},
    23:{"moves":[19,24,25,26], "range":135, "style":18, "super":"feast"},
    26:{"moves":[28,30,20,29], "range":95, "style":-10, "super":"slam"},
    28:{"moves":[26,25,22,30], "range":125, "style":5, "super":"rush"},
    29:{"moves":[20,22,29,25], "range":105, "style":12, "super":"projectile"},
    30:{"moves":[27,31,30,24], "range":92, "style":-8, "super":"rush"}
}

const MOVE_NAMES={
    3:{21:"SPEECH SWEEP",22:"DEV JI DASH",24:"PUBLIC ADDRESS COUNTER",30:"DEV JI RUSH"},
    5:{30:"CHRISTMAS GROOVE",21:"DANCE FLOOR SWEEP",24:"BELT BUCKLE COUNTER",20:"SLEIGH SPIN"},
    8:{19:"BARROZ BLAST",27:"GHOST STEP",29:"PAPPA'S CURSE",24:"TREASURE GUARD"},
    11:{30:"THALAPATHY RUSH",20:"LEO KICK",22:"CHRISTMAS DASH",24:"MASS COUNTER"},
    14:{27:"CHRISTMAS CONFUSION",30:"PUTTURUMEES EXPRESS",24:"REACTION COUNTER",21:"PUTTUR SHOCK"},
    17:{28:"MASS MODE",29:"IMPERIAL STOMP",24:"ROYAL COUNTER",22:"GARU'S ENTRANCE"},
    20:{27:"IRUTTU",31:"MAYA ROOPAM",21:"KALARIPAYATTU SWEEP",24:"KARIMBANA COUNTER"},
    23:{19:"POROTTA DISC",24:"POROTTA SLAP COUNTER",25:"BEEF FRY BARRAGE",26:"COMBO MEAL TEMPTATION"},
    26:{28:"MOUSTACHE MODE",30:"MASS ENTRY",20:"BURNING STAR KICK",29:"CHRISTMAS MASS SHOCKWAVE"},
    28:{26:"RIZZ AURA",25:"CHARM BARRAGE",22:"AURA DASH",30:"RIZZ RUSH"},
    29:{20:"CANDY CANE UPPERCUT",22:"SLEIGH CHARGE",29:"PRESENT SLAM",25:"ORNAMENT BARRAGE"},
    30:{27:"PHANTOM STEP",31:"CHRISTMAS MIRAGE",30:"MIDNIGHT RUSH",24:"GOLDEN CHAIN COUNTER"}
}
