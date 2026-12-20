extends "res://Cabinet.gd"
# Keep stable fight IDs for existing saves and AI profiles.
const SELECTABLE=[3,5,8,11,14,17,20,23,26,28]
var CAMPAIGN=SELECTABLE+[29]
const ROSTER={3: "Dev Ji", 5: "SELMON BHAI", 8: "BARROZ PAPPA", 11: "VIJAY NA", 14: "PUTTURUMEES", 17: "BALAYYA GARU", 20: "ODIYAN", 23: "RASHEED IKKA", 26: "SAMPOORNESH BABU", 28: "Rizz Khan", 29: "Pe10", 30: "GOVIND RAJ"}
const STAGES={3: "CHRISTMAS JUNCTION", 5: "CHRISTMAS DANCE MAHAL", 8: "CHRISTMAS CASTLE", 11: "CHRISTMAS WARRIOR ARENA", 14: "CHRISTMAS JUNCTION", 17: "CHRISTMAS MAHASABHA", 20: "THE MIDNIGHT MANA", 23: "IKKA'S POROTTA AND BEEF", 26: "CHRISTMAS CINEMA", 28: "CHRISTMAS WARRIOR ARENA", 29: "PE10'S THRONE", 30: "MIDNIGHT CLUB"}
const INTROS={3: "Ath eppo parayan kazhiyila", 5: "PEHLE DANCE DIKHAO BHAI.", 8: "WHO DARES APPROACH MY TREASURE?", 11: "CHRISTMAS SPECIAL AH? MASS SPECIAL AH?", 14: "ENTHA MONE / ORU KALI?", 17: "FIRST EARN THE ATTENDANCE.", 20: "NEE IRUTTU KANDITTUNDO?", 23: "MONE / POROTTAYUM BEEF FRYUM READY!", 26: "WITNESS THE COMPLETE MASS EXPERIENCE.", 28: "Ammayi!! fish fry", 29: "YOU SHOULD HAVE READ THE TERMS.", 30: "YOU HAVE TO GO THROUGH ME."}
const LOSS={3: "THE SPEECH IS NOT OVER.", 5: "BHAI KA RHYTHM.", 8: "THE TREASURE REMAINS MINE.", 11: "THALAPATHY ENTRY.", 14: "ENTHAYALUM CHRISTMAS KULAMAYI.", 17: "SUPPLEMENTARY EXAMS FOR YOUR AURA.", 20: "ENTE POWER BILL KURAVAANU.", 23: "BEEF FRY THEERNU / BILL KODUKKU!", 26: "CHRISTMAS MASS BEGINS WITH ME.", 28: "MY AURA IS UNMATCHED.", 29: "THE GIFT STAYS WITH ME.", 30: "MIDNIGHT BELONGS TO RAJ."}
const TAUNTS={3: "#DEVJIKKOPPAM", 5: "MUSIC BAND KARO.", 8: "I JUST WANT THE PRESENT.", 11: "NEXT TIME / LOUDER BGM.", 14: "I SHOULD HAVE STAYED IN THE HOSTEL.", 17: "ATTENDANCE IS ALREADY LOW.", 20: "HOSTELIL CURRENT POYAPPOL KANDITTUNDU.", 23: "POROTTAYUM BEEFUM PARCEL AAYI!", 26: "EVEN THE SEQUEL CANNOT EXPLAIN THIS.", 28: "EVEN RIZZ HAS ITS LIMITS.", 29: "OPEN IT. I DARE YOU.", 30: "THE PHANTOM NEEDS A REMATCH."}
const SUPERS={3: "DEV JI SPECIAL", 5: "BHAI KI CHRISTMAS", 8: "ETERNAL TREASURE", 11: "THALAPATHY UNLIMITED", 14: "MAXIMUM PUTTUR", 17: "UNLIMITED MASS", 20: "DOMAIN OF ABSOLUTE IRUTTU", 23: "UNLIMITED POROTTA AND BEEF", 26: "SUPREME MASS UNIVERSE", 28: "MAXIMUM RIZZ", 29: "CHRISTMAS APOCALYPSE", 30: "PHANTOM RAJ"}
const BOSS_ART={3: "dev_ji", 5: "selmon_bhai", 8: "barroz_pappa", 11: "vijay_na", 14: "putturumees", 17: "balayya_garu", 20: "odiyan", 23: "ikka", 26: "sampoornesh_babu", 28: "rizz_khan", 29: "pe10", 30: "govind_raj"}
const ARENA_ART={3: "christmas_junction", 5: "dance_mahal", 8: "christmas_castle", 11: "warrior_arena", 14: "christmas_junction", 17: "mahasabha", 20: "midnight_mana", 23: "street", 26: "christmas_cinema", 28: "warrior_arena", 29: "bg9", 30: "midnight_club"}
# Non-blocking, Romanized trash talk: each subtitle is present for a short
# part of its slot and alternates between the current boss and Festive Shadow.
const BANTER={
    3:["Ath eppo parayan kazhiyila", "VAA DA, NINTE DHAIRYAM KAANATTE!", "NINTE AURA IVIDE THEERUM!"],
    5:["ARRE BHAI, ITNA HI DUM HAI?", "BACHKE DIKHA!", "TERA GAME KHATAM!"],
    8:["ENTE MUNNIL NEE ONNUM ALLA!", "VAA, NINTE BALAM KAANATTE!", "ENTE NIDHI THOTTU POKARUTHU!"],
    11:["ENNA DA, IDHU DHAAN UN AATAM?", "VAA DA, PAATHUKALAM!", "INNUM KONJAM MASS VENAM!"],
    14:["ENTHA MONE, THOLKKAN VANNO?", "ADI KONDU MADUTTO?", "NINAKKU ITHRA DHAIRYAMO?"],
    17:["EM RA, IDHE NEE POWER AA?", "DAMMUNTE RAA, CHOOSTHA!", "NAA DEBBAKI PADIPOTHAAVU!"],
    20:["IRUTTIL NEE ENNE KAANILLA!", "NINTE VIDHI INNU THEERUM!", "ODIYANTE ADI THAANGUMO?"],
    23:["MONE, POROTTA BEEF FRY READY!", "NAALU POROTTA KOODI EDUKKATTE?", "EE BEEF FRY NINAKKU THAANGILLA!", "GRAVY VENAMO, ADI VENAMO?"],
    26:["AREY, NEEKU DAMMU UNDAA?", "NAA MASS KI NUVVU AAGALEVU!", "INKAA FIGHT MODALALEDU RA!"],
    28:["Ammayi!! fish fry", "ORU ADI POLUM KOLLILLA!", "NINAKKU AURA ILLA MONE!"],
    29:["SAMMANAM KITTUMENNU VICHARICHO?", "CHRISTMAS INNU ENTEYAA!", "AURA OKKE THEERNNU MONE!"],
    30:["MIDNIGHT CLUBIL NEE ONNUM ALLA!", "VAA, ORU ADI KAANATTE!", "NINTE KALI INNU THEERUM!"]
}
const SHADOW_BANTER=["VERUTHE SAMSARIKKATHE KALIKKU!", "NINTE AURA NJAN EDUTHOLAM!", "EDA, ORU ADI KOODI THARAAM!", "ITHRAYE ULLO NINTE POWER?"]

var stage=0
var unlocked=0
var tour_score=0
var arcade=true
var mark=0
var secret_unlocked=false
var secret_pending=false
var chapter_continues=0

# Timing is derived from the fight clock; pause, KO and Training are silent.
func match_banter():
    if mode!="fight" or sim.training or sim.cinematic>0 or sim.transform_time>0 or sim.elapsed<90 or not BANTER.has(stage):
        return []
    var tick=sim.elapsed-90
    if tick%360>=180: return []
    var slot=floori(tick/360.0)
    var line_index=floori(slot/2.0)+round_no-1
    if slot%2==0:
        var lines=BANTER[stage]
        return [names[1],lines[posmod(line_index,lines.size())]]
    var responses=SHADOW_BANTER if stage!=23 else ["IKKA, POROTTA MATHI, ADI VENDA!", "BEEF FRY PARCEL AAKKI VEKKU!", "BILL PINNE, FIGHT IPPO!", "GRAVY OZHIKKU, AURA NJAN NOKKAM!"]
    return [names[0],responses[posmod(line_index,responses.size())]]

func load_stage(n):
    stage=n
    fight_number=CAMPAIGN.find(n)+1
    arena_id=10 if n==30 else n/3
    names[1]=ROSTER[n]
    street=load("res://art/"+ARENA_ART[n]+".png")
    sheets[1]=load("res://art/"+BOSS_ART[n]+".png")
    intro=INTROS[n]
    outcome=LOSS[n]
    reply=TAUNTS[n]
    super_name=SUPERS[n]
    enemy_color=Color.WHITE
    sim.stage=n
    sim.ai_style=sim.BOSS.PROFILES[n].style

func form_change():
    if stage==29:
        enemy_color=[Color.WHITE,Color("ffe18f"),Color("ffa3de")][sim.form]

func story():
    backdrop(95)
    fill_view(Color("0a0618ae"))
    rect(0,0,640,44,INK)
    rect(0,284,640,76,INK)
    var line=""
    if mode=="intro":
        var i=mini(4,age/135)
        var text=["2069 BC / CHRISTMAS EVE","PE10 ASKED AI FOR MAXIMUM AURA.","IT ATE EVERY BRAIN CELL BUT ONE.","ELEVEN DUELS FOR ONE GOLDEN GIFT.","SHADOW ACCEPTED WITHOUT READING THE TERMS."]
        line=text[i]
        say("THE LAST BRAIN CELL",320,15,2,GOLD)
        if i<3:
            sprite(1,14 if i==1 else 0,330,280,-1,2)
        else:
            sprite(0,0,260+min(60,age-405),280,1,2)
    elif mode=="gift":
        say("THE MEANING OF LIFE / PREMIUM EDITION",320,15,2,GOLD)
        sprite(0,0,135,283,1,1.5)
        sprite(1,0,512,283,-1,1.5)
        var y=min(214,age*2)
        rect(285,y,70,59,GOLD)
        rect(280,y-7,80,17,Color("fff086"))
        rect(314,y-7,12,66,HOT)
        for i in [-1,1]:
            draw_circle(Vector2(320+i*11,y-15),12,HOT)
            draw_circle(Vector2(320+i*11,y-15),6,INK)
        line="YOU HAVE RESTORED CHRISTMAS." if age<110 else "PRESS START TO OPEN YOUR PRESENT"
    else:
        say("RICKROLLED",320,11,3,HOT)
        var f=[0,10,1,19,10,15,1,19][age/9%8]
        sprite(1,f,320+sin(age*0.08)*51,279-abs(sin(age*0.16))*17,-1 if age/36%2 else 1,1.8)
        line=["ALL THAT FIGHTING FOR THIS?","BRAIN CELLS 0 / PLACEMENT OFFERS 0","PERHAPS THE REAL GIFT WAS THE BRAINROT.","SHADOW / UNINSTALLING."][mini(3,age/126)]
    say(line,320,311,2)
    say("SLOP FIGHTER   /   CHRISTMAS EVE",320,341,1,GOLD)

func stage_select(training=false):
    backdrop(95)
    fill_view(Color("080916c7"))
    tag("TRAINING / SELECT BOSS" if training else "STAGE SELECT",22)
    sprite(1,0,487,298,-1,1.75,enemy_color)
    var fights=SELECTABLE.duplicate()
    if secret_unlocked: fights.append(30)
    for i in fights.size():
        var number="??" if fights[i]==30 else "%02d"%(i+1)
        say(number+"  "+ROSTER[fights[i]],34,66+i*24,2,GOLD if selected==i else MILK,0)
    say(STAGES[fights[selected]],478,315,1,ICE)
    say("LEFT / RIGHT   SELECT      START   TRAIN" if training else "LEFT / RIGHT   SELECT      START   FIGHT",320,339,1)
