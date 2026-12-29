#!/usr/bin/env bash
# Runs every test and play-through at the same time, then the frame rate test alone.
# bash tests/run_all.sh     (set GODOT=/path/to/godot_console.exe if it is not found)
cd "$(dirname "$0")/.." || exit 1
. tools/env.sh
G=$GODOT; L=.godot/test_logs; T=$SECONDS; mkdir -p $L; rm -f $L/*.log
if [ ! -e .godot/tested ] || [ -n "$(find . -path ./.godot -prune -o \( -name '*.png' -o -name '*.gd' -o -name '*.ogg' -o -name '*.tscn' -o -name project.godot \) -not -path './shots/*' -newer .godot/tested -print -quit)" ]; then
	touch .godot/tested
	"$G" --headless --path . --import > $L/import.log 2>&1; echo "import $((SECONDS - T)) s"
fi
# a typo would make every part wait for its time limit, so look for one first
for f in view/main.gd tests/run_tests.gd tests/screens.gd; do "$G" --headless --path . --check-only -s $f > $L/check_$(basename $f .gd).log 2>&1 & done; wait
if grep -hE -A1 "SCRIPT ERROR" $L/check_*.log | head -12 | grep .; then echo "SCRIPTS DO NOT LOAD"; exit 1; fi
# at most 12 at a time, so the computer stays usable
export G L
{ for p in shapes rules items heroes skills combat bosses kitchen barracks mirrors gardens forge library cathedral court weapons_{shovel,dagger,axe,spear,sword,greatsword,mace,halberd,cleaver,spit,branch,candle,crosier,marrow,saber,hammer,beacon,rapier,shard,mirror,thorn,sickle,scythe,brand,maul,crucible,quill,tome,inkwell,nail,cross,censer,regent,spade,gravelamp,headsman,stake,furnace,lance,splitter} floor{1..100} style{1,5,7,10,11,12,14,16,18,20,21,23,25,28,30,31,33,35,37,40,41,43,45,47,50,51,55,57,60,61,64,66,69,70,71,74,76,78,79,80,81,84,87,89,90,91,92,94,95,97,99,100}{roll,parry} mage{1,5,10,15,20,25,30,31,33,36,40,41,45,48,50,51,53,56,57,59,60,61,63,65,67,69,70,71,73,75,77,79,80,81,83,85,87,89,90,91,92,93,94,95,96,97,98,99,100} weak{7,8,9,13,16,19,20,21,23,25,27,30,33,35,37,40,42,43,44,45,46,47,48,50,53,56,60,61,63,64,65,66,67,68,69,70,71,73,74,76,77,78,79,80,81,83,85,87,88,89,100} throne{91..99} throne{92,94,96,98,99}mage haunt{91..99} {spider,rat,villager,guard,warrior,wretch,drowned,eel,cantor,scullion,butcher,tallow,hound,stoker,deserter,arbalest,halberdier,drummer,sapper,shardling,porcelain,silver,chamberlain,graft,pruner,sower,strawman,briar,striker,thrall,clinker,bellows,hollow,inkling,scribe,folio,lector,binder,snuffer,penitent,thurifer,seraph,votary,templar,bishop}{2..5}; do echo "$p --headless tests/run_tests.gd $p"; done
  for p in title magic village door ladder arms rungs items jewels menus loot floor elite death tower tour foes bones boss widow souls cleaver moves water bones12 deep eels tide choir abbot abbot_fight larder ovens cooks gristle gristle_fight barracks trenches soldiers captain captain_fight gallery banquet guests faceless faceless_fight stairs garden halls6 gardener forge_{striker,thrall,clinker,bellows,hollow,rest} halls7{a,b,c} iron{62,63,64,65,67,68,69,70} smith smith_more book_{scribe,inkling,folio,lector,binder,snuffer,rest} halls8{a,b,c} ink{71,72,73,75,76,77,78,79,80} archivist archivist_more holy_{penitent,thurifer,seraph,votary,templar,bishop,rest} halls9{a,b,c} hymn{81,82,83,84,85,86,87,88,89,90} choir90 choir90_more halls10{a,b,c} throne{91..99} souls10 king100 king100_more again{20,30,40,50,60,70,80,90,100} wing{12,13,17,24,28,33,37,44,46,47,51,53,55,57,59,62,65,67,68,69,71,73,74,76,78,79,81,83,84,86,87,88,89,91,92,93,94,95,96,97,98,99}; do echo "play_$p --verbose tests/screens.gd $p"; done; } | sort -r |
xargs -P 12 -L 1 bash -c 'S=$SECONDS; timeout 280 "$G" ${1#--verbose} --audio-driver Dummy --path . -s $2 -- $3 > $L/$0.log 2>&1 || echo "exit code $?" >> $L/$0.log; echo "time $((SECONDS-S)) s" >> $L/$0.log'
echo "parallel parts done at $((SECONDS - T)) s"
timeout 60 "$G" --audio-driver Dummy --path . -s tests/screens.gd -- light > $L/play_light.log 2>&1 || echo "exit code $?" >> $L/play_light.log
# Godot says this when a sound is cut off by the end of a test. It is not a problem of the game.
sed -i "/ERROR: [0-9]* resources still in use at exit/d" $L/play_*.log
sed -i "/ERROR: Parse JSON failed/d" $L/heroes.log # it opens a broken file on purpose
for f in $L/*.log; do echo "== $(basename $f .log)"; grep -E "ok  |FAIL|PASSED|ERROR|Error|exit code|^time|clears|wins|:" $f | grep -vE "^Godot|OpenGL"; done
echo "all done in $((SECONDS - T)) s"
if grep -qE "FAIL|ERROR|exit code" $L/*.log; then echo "SOMETHING FAILED"; exit 1; fi
