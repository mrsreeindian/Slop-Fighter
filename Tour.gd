extends "res://Cabinet.gd"
const ROSTER=[
    "MIDNIGHT CAROLER","ALARM CLOCK DISCIPLE","TUNG TUNG TUNG SAHUR",
    "BIRIYANI INSPECTOR","DANCE MAHAL GUARD","SELMON BHAI",
    "TREASURE COURIER","GHOSTLY SENTINEL","BARROZ PAPPA",
    "WARRIOR APPRENTICE","STONE ARENA CHAMPION","VIJAY NA",
    "HOSTEL TECHNICIAN","BAKERY ENFORCER","PUTTURUMEES",
    "PROTEIN MERCHANT","MEWING CHAMPION","BALAYYA GARU",
    "KARIMBANA GUARDIAN","MAYA WARRIOR","ODIYAN",
    "CHRISTMAS CAKE MERCHANT","CHAYAKADA GUY","RASHEED IKKA",
    "CINEMA GUARD","MASS ENTRY DISCIPLE","SAMPOORNESH BABU",
    "SANTA'S ROYAL GUARD","KRAMPUS PRIME","OMEGA SIGMA SANTA","GOVIND RAJ"]
const STAGES=["MIDNIGHT VILLAGE","CHRISTMAS DANCE MAHAL","CHRISTMAS CASTLE","CHRISTMAS WARRIOR ARENA","CHRISTMAS JUNCTION","CHRISTMAS MAHASABHA","THE MIDNIGHT MANA","KERALA THATTUKADA","CHRISTMAS CINEMA","SANTA'S THRONE","MIDNIGHT CLUB"]
const INTROS=["YOU IGNORED MY ALARM THREE TIMES.","PEHLE DANCE DIKHAO BHAI.","WHO DARES APPROACH MY TREASURE?","CHRISTMAS SPECIAL AH? MASS SPECIAL AH?","ENTHA MONE / ORU KALI?","FIRST EARN THE ATTENDANCE.","NEE IRUTTU KANDITTUNDO?","MONE / ORU POROTTAYUM BEEFUM?","WITNESS THE COMPLETE MASS EXPERIENCE.","CHRISTMAS IS ABOUT ENGAGEMENT.","YOU HAVE TO GO THROUGH ME."]
const LOSS=["SNOOZE DISABLED.","BHAI KA RHYTHM.","THE TREASURE REMAINS MINE.","THALAPATHY ENTRY.","ENTHAYALUM CHRISTMAS KULAMAYI.","SUPPLEMENTARY EXAMS FOR YOUR AURA.","ENTE POWER BILL KURAVAANU.","PARCEL EDUKKATTE?","CHRISTMAS MASS BEGINS WITH ME.","I HAD ALREADY WON.","MIDNIGHT BELONGS TO RAJ."]
const TAUNTS=["I HAVE AN EXAM TOMORROW.","MUSIC BAND KARO.","I JUST WANT THE PRESENT.","NEXT TIME / LOUDER BGM.","I SHOULD HAVE STAYED IN THE HOSTEL.","ATTENDANCE IS ALREADY LOW.","HOSTELIL CURRENT POYAPPOL KANDITTUNDU.","YES. TWO PARCELS.","EVEN THE SEQUEL CANNOT EXPLAIN THIS.","WHERE IS MY PRESENT?","THE PHANTOM NEEDS A REMATCH."]
const SUPERS=["THE FINAL ALARM","BHAI KI CHRISTMAS","ETERNAL TREASURE","THALAPATHY UNLIMITED","MAXIMUM PUTTUR","UNLIMITED MASS","DOMAIN OF ABSOLUTE IRUTTU","UNLIMITED POROTTA WORKS","SUPREME MASS UNIVERSE","CHRISTMAS APOCALYPSE","PHANTOM RAJ"]
const BOSS_ART=["sahur","selmon_bhai","barroz_pappa","vijay_na","putturumees","balayya_garu","odiyan","ikka","sampoornesh_babu","r9","govind_raj"]
const ARENA_ART=["bg0","dance_mahal","christmas_castle","warrior_arena","christmas_junction","mahasabha","midnight_mana","street","christmas_cinema","bg9","midnight_club"]
var stage=0
var unlocked=0
var tour_score=0
var arcade=true
var active_form=-1
var mark=0
var preview_stage=-1
var secret_unlocked=false
var secret_pending=false
var chapter_continues=0

func load_stage(n):
    stage=n
    arena_id=10 if n==30 else n/3
    names[1]=ROSTER[n]
    street=load("res://art/"+ARENA_ART[arena_id]+".png")
    var major=n%3==2 or n==30
    if major:
        sheets[1]=load("res://art/"+BOSS_ART[arena_id]+".png")
    elif n==22:
        sheets[1]=preload("res://art/chaya.png")
    else:
        # Two distinct supporting opponents per chapter, sharing existing art families.
        var family=[[6,0],[5,1],[8,2],[2,3],[0,4],[1,5],[8,6],[6,5],[4,8],[0,6]][arena_id][n%3]
        sheets[1]=load("res://art/r%d.png"%family)
    enemy_color=Color.WHITE if major else [Color("8dc7ff"),Color("ffae97")][n%3]
    intro=INTROS[arena_id] if major else ["YOU ARE NOT ON THE LIST.","TURN BACK WHILE YOU STILL CAN."][n%3]
    outcome=LOSS[arena_id] if major else "NEXT TIME / BRING BACKUP."
    reply=TAUNTS[arena_id] if major else "ONE STEP CLOSER."
    super_name=SUPERS[arena_id]
    if n==22:
        enemy_color=Color.WHITE
        intro="MONE / STRONG CHAYA VENO?"
        outcome="TOLD YOU IT WAS STRONG."
        reply="ORU CHAYA KOODI."
        super_name="METRE CHAYA"
    sim.stage=n
    sim.ai_style=sim.BOSS.PROFILES.get(n,{}).get("style",[-14,-22,32,8,25,-25,6,18,34,12,5][arena_id])
    active_form=0

func form_change():
    if stage!=29 or active_form==sim.form: return
    active_form=sim.form
    sheets[1]=load("res://art/r%d.png"%(9+sim.form))
    names[1]=["OMEGA SIGMA SANTA","SANTA PRIME","ELDRITCH SANTA"][sim.form]

func story():
    backdrop(95)
    rect(0,0,640,360,Color("0a0618ae"))
    rect(0,0,640,44,INK)
    rect(0,284,640,76,INK)
    var line=""
    if mode=="intro":
        var i=mini(4,age/135)
        var text=["2069 BC / CHRISTMAS EVE","SANTA ASKED AI FOR MAXIMUM AURA.","IT ATE EVERY BRAIN CELL BUT ONE.","THIRTY DUELS FOR ONE GOLDEN GIFT.","SHADOW ACCEPTED WITHOUT READING THE TERMS."]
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
        line=["I PLANNED ALL THIRTY FIGHTS FOR THIS.","BRAIN CELLS 0 / PLACEMENT OFFERS 0","PERHAPS THE REAL GIFT WAS THE BRAINROT.","SHADOW / UNINSTALLING."][mini(3,age/126)]
    say(line,320,311,2)
    say("SLOP FIGHTER   /   CHRISTMAS EVE",320,341,1,GOLD)

func stage_select():
    backdrop(95)
    rect(0,0,640,360,Color("080916c7"))
    tag("STAGE SELECT",22)
    sprite(1,0,487,298,-1,1.75,enemy_color)
    for i in 10:
        var n=selected/10*10+i
        if n>=30 and not (n==30 and secret_unlocked): continue
        say(("%02d  "%(n+1))+ROSTER[n],34,72+i*23,2,GOLD if selected==n else MILK,0)
    say(STAGES[10 if selected==30 else selected/3],478,315,1,ICE)
    say("LEFT / RIGHT   PAGE      START   FIGHT",320,339,1)
