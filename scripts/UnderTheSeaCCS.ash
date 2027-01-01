import UnderTheSeaGlobals.ash;

// Attempt a free kill using available skills/items.
// Pass drop=true to skip items that interfere with item drops.
void free_kill(string ptext, boolean drop) {
    if (free_monster(last_monster()))
        return;
    if (highShiny()){
        if (contains_text(ptext, "Darts: Aim for the Bullseye")
            && my_location() != $location[mer-kin colosseum]) {
            // A refused cast leaves the round where it was.
            int lastRound;
            while (current_round() > lastRound && get_property("_dartsLeft").to_int() > 0) {
                lastRound = current_round();
                use_skill($skill[Darts: Aim for the Bullseye]);
            }
        }
        if (current_round() > 0 && contains_text(ptext, "Spit jurassic acid")
            && my_location() != $location[mer-kin colosseum])
                use_skill($skill[Spit jurassic acid]);
        return;
    }
    if (get_property("_curveballMonster") == last_monster()
        && to_int(get_property("_curveballFightsLeft")) > 0)
        return;

    boolean clubbed;
    foreach freeskill in $skills[Spit jurassic acid, Assert your Authority,
        Club 'Em Back in Time, Darts: Aim for the Bullseye,
        BCZ: Sweat Bullets, Chest X-Ray, Shattering Punch, Gingerbread Mob Hit] {
        if (current_round() == 0)
            return;
        // Assert your Authority kills for meat only, no items.
        if (freeskill == $skill[Assert your Authority] && drop)
            continue;
        if (my_location() == $location[mer-kin colosseum]
            && freeskill != $skill[Club 'Em Back in Time])
            continue;
        if (freeskill == $skill[Club 'Em Back in Time]
            && ((my_location() != $location[mer-kin colosseum] && !lowShiny()) || drop
                || to_int(get_property("_clubEmTimeUsed")) >= 5))
            continue;
        if (freeskill == $skill[BCZ: Sweat Bullets]
            && (my_basestat($stat[submoxie]) - 22500) < BCZcost("SweatBulletsCasts"))
            continue;
        if (contains_text(ptext, to_string(freeskill)))
            use_skill(freeskill);
    }

    foreach freecombat in $items[shadow brick, groveling gravel] {
        if (current_round() == 0) return;
        if (item_amount(freecombat) == 0) continue;
        if (freecombat == $item[groveling gravel] && drop) continue;
        if (freecombat == $item[shadow brick] && to_int(get_property("_shadowBricksUsed")) == 13) continue;
        if (my_location() == $location[Mer-kin Colosseum]) continue;
        throw_item(freecombat);
    }

    if (current_round() > 0
        && saberForcesFree() > 0
        && have_equipped($item[Fourth of May Cosplay Saber])
        && contains_text(ptext, "Use the Force")) {
        step("Use the Force: free-run of last resort");
        use_skill($skill[Use the Force]);
    }
}

// Attempt a free run using available skills/items.
// Pass banish=true to allow banishing skills/items.
void free_run_any(string ptext, boolean banish) {
    // Don't free run against an already free monster
    if (free_monster(last_monster()))
        return;
    if (get_property("_curveballMonster") == last_monster()
        && to_int(get_property("_curveballFightsLeft")) > 0)
        return;

    if (current_round() == 0) return;
    if (have_equipped($item[greatest american pants]) && (to_int(get_property("_navelRunaways")) < 3 || (to_int(get_property("_navelRunaways")) < 10 && highShiny())))
        runaway();
    if (current_round() == 0) return;
    if (my_familiar() == $familiar[Pair of Stomping Boots] && bootsRunaways() > get_property("_banderRunaways").to_int())
        runaway();

    foreach freeskill in $skills[spring away, Bowl a Curveball, creepy grin, Throw Latte on Opponent, Release the Boots, Feel Hatred, snokebomb] {
        if (!contains_text(ptext, to_string(freeskill))) continue;
        if (!banish && $skills[snokebomb, Bowl a Curveball, Feel Hatred, Throw Latte on Opponent] contains freeskill) continue;
        if (banish && banishUsedAtYourLocation("snokebomb") && freeskill == $skill[snokebomb]) continue;
        if ($locations[The Outskirts of Cobb's Knob, The Sleazy Back Alley,
            The Haunted Pantry] contains my_location()
            && freeskill == $skill[snokebomb])
            return;
        if (current_round() == 0) return;
        if (banish && freeskill == $skill[spring away])
            use_skill($skill[spring kick]);
        if (current_round() == 0) return;
        use_skill(freeskill);
    }

    foreach freecombat in $items[glob of Blank-Out,peppermint parasol, anchor bomb,
        handful of split pea soup,
        mer-kin pinkslip, ink bladder,stuffed yam stinkbomb] {
        if (item_amount(freecombat) == 0) continue;
        if (freecombat == $item[ink bladder] && highShiny()) continue;
        if (!banish && $items[anchor bomb, stuffed yam stinkbomb,
            handful of split pea soup] contains freecombat) continue;
        if (freecombat == $item[peppermint parasol]
            && to_int(get_property("parasolUsed")) >= 3) continue;
        if (freecombat == $item[mer-kin pinkslip]
            && last_monster().phylum != $phylum[mer-kin]) continue;
        if (current_round() == 0) return;
        throw_item(freecombat);
    }
}

// free_run_any, skipped for free fights.
void free_run(string ptext, boolean banish) {
    if (free_monster(last_monster()))
        return;
    free_run_any(ptext, banish);
}

// Throws a shadow brick before the gym's legacy kill when allocLiveBrickReady() allows.
void gymBrickFirst(string ptext) {
    if (!allocLiveBrickReady(ptext))
        return;
    print("Free fight: shadow brick on the " + last_monster() + ".", "gray");
    buffer thrown = throw_item($item[shadow brick]);
}

// Casts Gingerbread Mob Hit on a McTwisted monster when allocLiveMobHitReady() allows.
void mcTwistMobHit(string ptext) {
    if (!allocLiveMobHitReady())
        return;
    print("Free fight: Gingerbread Mob Hit on the McTwisted " + last_monster() + ".", "gray");
    buffer hit = use_skill($skill[Gingerbread Mob Hit]);
}

// BCZ refracted gaze helper — checks stat threshold before casting
boolean bcz_gaze_ready() {
    return (my_basestat($stat[submysticality]) - 40000) > BCZcost("RefractedGazeCasts");
}

// Ends a live free fight: Saucestorm while affordable, attacks while HP is safe,
// then a non-banishing run. Aborts if the fight is still live after that.
void finishFreeFight() {
    while (current_round() > 0 && have_skill($skill[saucestorm])
        && my_mp() >= mp_cost($skill[saucestorm])) {
        int round = current_round();
        use_skill($skill[saucestorm]);
        if (round == current_round())
            break;
    }
    int stuck = 0;
    while (current_round() > 0 && my_hp() > expected_damage() && stuck < 3) {
        int round = current_round();
        attack();
        stuck = current_round() == round ? stuck + 1 : 0;
    }
    if (current_round() > 0)
        free_run_any(to_string(visit_url("fight.php")), false);
    for i from 1 to 3 {
        if (current_round() > 0 && my_hp() > expected_damage())
            runaway();
    }
    if (current_round() > 0)
        abort("Could not finish or escape " + last_monster() + ". Finish the fight by hand.");
}

// Finish off the enemy with saucegeyser, guarded against infinite loops.
// A free fight left live at low MP goes to finishFreeFight.
void cleanUp() {
    int loopCount = 0;  // declared outside loop so the guard actually works
    if (item_amount($item[pulled red taffy]) > 0 && my_location().environment == "underwater")
        throw_item($item[pulled red taffy]);
    while (current_round() > 0) {
        int round = current_round();
        if (have_skill($skill[saucegeyser]) && last_monster() != $monster[Yog-Urt, Elder Goddess of Hatred]){
            use_skill($skill[saucegeyser]);
        } else {
            if (have_skill($skill[Stuffed Mortar Shell]))
                use_skill($skill[Stuffed Mortar Shell]);
            use_skill($skill[saucestorm]);
        }
        if (round == current_round()) {
            loopCount += 1;
            if (loopCount > 3)
                abort("May be stuck in an infinite saucegeyser loop");
        }
        if (my_mp() < 24)
            break;
    }
    // Out of MP with a free fight still live: finish it without a banish.
    if (current_round() > 0 && free_monster(last_monster()))
        finishFreeFight();
}

void attackCleanUp() {
    int loopCount = 0;
    while (current_round() > 0) {
        int round = current_round();
        attack();
        if (round == current_round()) {
            loopCount += 1;
            if (loopCount > 3)
                abort("May be stuck in an infinite attack loop");
        }
    }
}

// True once the item has been thrown this fight; _lastCombatActions lists throws as "it<id>;".
boolean itemUsedThisCombat(item it) {
    return contains_text(get_property("_lastCombatActions"), "it" + to_int(it) + ";");
}

// None when no deleveler is needed; aborts when one is needed and none is left.
item yogDeleveler(){
    // Null Afternoon zeroes enemy Attack and Defense; mafia's monster stats do not show it.
    if (have_effect($effect[null afternoon]) > 0)
        return $item[none];
    if (my_basestat($stat[moxie]) + 10 > monster_attack( ) && my_basestat($stat[muscle]) - 30 > monster_defense( ))
        return $item[none];
    foreach it in $items[Mer-kin mouthsoap,crayon shavings,table tennis ball,sea lasso,sea cowbell]{
        if (item_amount(it) > 0 && !itemUsedThisCombat(it))
            return it;
    }
    abort("Yog-Urt needs a deleveler and none is left.");
    return $item[none];
}

// None when every full heal has been used.
item yogHealing(){
    foreach it in $items[sea gel,mer-kin healscroll,waterlogged scroll of healing,soggy used band-aid,New Age healing crystal]{
        if (item_amount(it) > 0 && !itemUsedThisCombat(it))
            return it;
    }
    return $item[none];
}

boolean yogDocPair() {
    return item_amount($item[Doc Galaktik's Homeopathic Elixir]) > 0 && !itemUsedThisCombat($item[Doc Galaktik's Homeopathic Elixir])
        && item_amount($item[Doc Galaktik's Pungent Unguent]) > 0 && !itemUsedThisCombat($item[Doc Galaktik's Pungent Unguent]);
}

// One action under More Like a Suckrament. Nothing thrown may damage Yog-Urt.
void yogSuckramentAction(boolean needHeal) {
    item heal = yogHealing();
    if (needHeal && heal != $item[none]) {
        item dlv = yogDeleveler();
        if (dlv != $item[none])
            throw_items(dlv, heal);
        else
            throw_item(heal);
    } else if (!needHeal && yogDeleveler() != $item[none]) {
        throw_item(yogDeleveler());
    } else if (yogDocPair()) {
        throw_items($item[Doc Galaktik's Homeopathic Elixir], $item[Doc Galaktik's Pungent Unguent]);
    } else if (heal != $item[none]) {
        throw_item(heal);
    } else {
        abort("Yog-Urt: nothing harmless left to throw under More Like a Suckrament. Finish the fight by hand.");
    }
}

// Heal through More Like a Suckrament without touching Yog-Urt, then kill her.
void yogUrtFight() {
    int beads = min(equipped_amount($item[mer-kin prayerbeads]), 3);
    int stuck;
    while (current_round() > 0 && have_effect($effect[More Like a Suckrament]) > 0) {
        if (current_round() > 12)
            abort("Yog-Urt: More Like a Suckrament is still up past round 12. Finish the fight by hand.");
        if (stuck >= 3)
            abort("Yog-Urt: throws are not advancing the round. Finish the fight by hand.");
        int round = current_round();
        // She hits first each round; past the counted heals the last action only fills the round.
        yogSuckramentAction(round <= YogHealingsNeeded[beads]);
        stuck = current_round() == round ? stuck + 1 : 0;
    }
    boolean mortared;
    int guard;
    while (current_round() > 0 && guard < 40) {
        guard += 1;
        // Her own hits run up to about 11 once the effect is gone.
        if (my_hp() < 15 && yogDocPair()) {
            throw_items($item[Doc Galaktik's Homeopathic Elixir], $item[Doc Galaktik's Pungent Unguent]);
        } else if (my_hp() < 15 && yogHealing() != $item[none]) {
            throw_item(yogHealing());
        } else if (!mortared && have_skill($skill[Stuffed Mortar Shell])
            && my_mp() >= mp_cost($skill[Stuffed Mortar Shell])) {
            // Its damage lands next round; a recast while it is pending does nothing.
            use_skill($skill[Stuffed Mortar Shell]);
            mortared = true;
        } else if (have_skill($skill[saucestorm]) && my_mp() >= mp_cost($skill[saucestorm])) {
            use_skill($skill[saucestorm]);
        } else {
            // One swing per pass so the HP check above still runs.
            attack();
        }
    }
}

record itemPair { item a; item b; };
itemPair[int] candidates;
foreach it1 in $items[Mer-kin mouthsoap,crayon shavings,table tennis ball,sea lasso,sea cowbell]{
    foreach it2 in $items[Mer-kin mouthsoap,crayon shavings,table tennis ball,sea lasso,sea cowbell]{
        candidates[count(candidates)] = new itemPair(it1,it2);
    }
}

item bangA(){
    foreach it in $items[milky potion, swirly potion, bubbly potion, smoky potion, cloudy potion, effervescent potion, fizzy potion, dark potion, murky potion]{
        if (available_amount(it) > 0)
            return it;
    }
    return $item[none];
}

item bangB(){
    foreach it in $items[milky potion, swirly potion, bubbly potion, smoky potion, cloudy potion, effervescent potion, fizzy potion, dark potion, murky potion]{
        if (available_amount(it) > 0 && it != bangA())
            return it;
    }
    return $item[none];
}

// The diver's own kill. Shared by the copy guard and the monster switch so
// the two cannot drift apart. The egg is capped daily and a bare use_skill
// at the cap would set the error state and end the run mid-combat.
void killDiver(string page_text) {
    layMimicEgg(page_text);
    if (item_amount($item[spitball]) > 0)
        throw_item($item[spitball]);
    free_kill(page_text, true);
    cleanUp();
}

// KoL leaves the screech out of the skill dropdown while it recharges.
// Returns and records "true" or "false"; "" without the eagle or a dropdown.
string noteScreechReady(string page_text) {
    if (my_familiar() != $familiar[Patriotic Eagle] || current_round() < 1)
        return "";
    int start = index_of(page_text, "<select name=whichskill>");
    if (start < 0)
        start = index_of(page_text, "<select name=\"whichskill\">");
    if (start < 0)
        return "";
    int stop = index_of(page_text, "</select>", start);
    if (stop < 0)
        return "";
    string ready = contains_text(substring(page_text, start, stop), "value=\"7451\"") ? "true" : "false";
    set_property("_utsScreechReady", ready);
    return ready;
}

// ─── MAIN CCS ─────────────────────────────────────────────────────────────────

void main(int round, monster mob, string page_text) {
    // The postloop re-aims the Patriotic Screech onto a harmless phylum.
    // Cast it here rather than through a combat filter: use_skill hands back
    // the action's own response, so the caller reads a result instead of
    // inferring one from banishedPhyla.
    // Cast once only: the screech does not end the fight, and re-submitting a
    // skill KoL has stopped offering is rejected without advancing the round.
    if (get_property("_utsScreechReaim") == "true") {
        // Only the zone's natives are safe to banish; a wanderer would take
        // the banish onto its own phylum, and the pearl zones are fish.
        // A result left unset tells the caller no cast was attempted.
        if (get_property("_utsScreechFired") == ""
            && last_monster().phylum == $phylum[orc]
            && noteScreechReady(page_text) == "false") {
            set_property("_utsScreechFired", "unready");
        } else if (get_property("_utsScreechFired") == ""
            && last_monster().phylum == $phylum[orc]) {
            page_text = to_string(use_skill($skill[%fn, Release the Patriotic Screech!]));
            // The line mafia itself reads to register the banish.
            set_property("_utsScreechFired",
                contains_text(page_text, "releases an ear shattering screech")
                    ? "true" : "false");
        }
        free_kill(page_text, false);
        cleanUp();
        return;
    }
    if (get_property("_utsPearlFarm") == "true") {
        noteScreechReady(page_text);
        free_kill(page_text, false);
        cleanUp();
        return;
    }
    // spadeLasso() fights: the lasso goes first, then undead are killed as they are. A skeleton turned into
    // another monster costs the dig its free fight.
    if (get_property("_utsSpadeLasso") == "true") {
        if (skeletonStoreFlooded() && to_int(get_property("lassoTrainingCount")) < 20 && item_amount($item[sea lasso]) > 0)
            page_text = to_string(throw_item($item[sea lasso]));
        if (last_monster().phylum == $phylum[undead]) {
            for i from 1 to 3 {
                if (current_round() > 0)
                    attack();
            }
            cleanUp();
            return;
        }
    }
    // Any stray opener under More Like a Suckrament costs a heal round or kills.
    if (my_location() == $location[Mer-kin Temple (Right Door)]
        && last_monster() == $monster[Yog-Urt, Elder Goddess of Hatred]) {
        yogUrtFight();
        return;
    }
    // With the ball worn and no unthrown waffle, a banished Corral native gets a non-banishing run.
    if (current_round() > 0 && my_location() == $location[The Coral Corral]
        && have_equipped($item[miniature crystal ball])
        && $monsters[sea cow, sea cowboy, Mer-kin rustler] contains last_monster()
        && is_banished(last_monster())
        && !(item_amount($item[waffle]) > 0
            && !contains_text(get_property("_lastCombatActions"), "it11311"))) {
        free_run_any(page_text, false);
        if (current_round() == 0)
            return;
    }
    
    plantAcorn(page_text);
    acornBanish(page_text);
    if (current_round() == 0)
        return;
    if (!highShiny()){
        if (diverForce(last_monster(), page_text))
            return;
        if (healerForce(last_monster(), page_text))
            return;
        if (seaCowForce(last_monster(), page_text))
            return;
        if (researcherForce(last_monster(), page_text))
            return;
    }
    // +50% item drops for this fight, before anything has a chance to end it.
    becomeBat(page_text);
    // +200% item on the diver itself, three a day, before free_kill can end it.
    otoscope(last_monster(), page_text);
    // Free stench jelly off any stench monster; NCforce() spends it as a sneak.
    extractJelly(last_monster(), page_text);

    if (replaceEnemy(last_monster(), page_text)) {
        mob = last_monster();
        page_text = to_string(visit_url("fight.php"));
        run_combat();
    }

    lectureOnRelativity(last_monster(), page_text);
    while (available_amount($item[murky potion]) > 0 && current_round() > 0 && current_round() < 5 && last_monster() != $monster[sea cowboy]){
        if (have_skill($skill[Ambidextrous Funkslinging]))
            throw_items(bangA(),bangB());
        else
            throw_item(bangA());
    }
    if (available_amount($item[closed-circuit pay phone]) == 0 && item_amount($item[sea lasso]) > 5 && my_location().environment == "underwater" && to_int(get_property("lassoTrainingCount")) < 6)
        throw_item($item[sea lasso]);
    // A copied diver surfaces in whichever zone the route is adventuring in,
    // and that zone's logic transforms or re-rolls whatever it is handed,
    // spending the copy on that zone's own target. While the helmet chain is
    // short, kill it as a diver instead. The Wreck is excluded: there the
    // location block casts Be Gregarious and Uses the Force on it.
    if (current_round() > 0 && last_monster() == $monster[unholy diver]
        && diverHuntActive()
        && my_location() != $location[The Wreck of the Edgar Fitzsimmons]) {
        // backupLasso() trains in these zones and the zone case throws the
        // lasso as its first statement, so throw it here before returning.
        // Bounded at 20: taming spends a lasso at exactly that count.
        if (have_equipped($item[sea cowboy hat]) && have_equipped($item[sea chaps])
            && item_amount($item[sea lasso]) > 0
            && to_int(get_property("lassoTrainingCount")) < 20)
            throw_item($item[sea lasso]);
        killDiver(page_text);
        return;
    }
    // ── Location-based combat logic ───────────────────────────────────────────
    switch (my_location()) {
        case $location[The Skeleton Store]:
            cleanUp();
            break;
        case $location[The Outskirts of Cobb's Knob]:
        case $location[The Sleazy Back Alley]:
        case $location[The Haunted Pantry]:
            if (get_property("_curveballFightsLeft").to_int() > 0 && get_property("_curveballMonster") == "some fish"){
                use_if_have_skill(page_text, $skill[Sea *dent: Talk to Some Fish]);
                cleanUp();
            }
            if (!free_monster(last_monster())){
                free_run(page_text, false);
                if (have_equipped($item[greatest american pants]) || have_equipped(($item[navel ring of navel gazing])))
                    runaway( );
                if (current_round() > 0)
                    use_if_have_skill(page_text, $skill[Reflex Hammer]);
            }
            // Some fish isn't a free monster, so talking to a free one costs the turn.
            if (!free_monster(last_monster()))
                use_if_have_skill(page_text, $skill[Sea *dent: Talk to Some Fish]);
            use_if_have_skill(page_text, $skill[Prepare to reanimate your Foe]);
            darts();
            freeRunFallback(page_text);
            cleanUp();
            break;

        case $location[Madness Bakery]:
            if (!have_skill($skill[%fn, Release the Patriotic Screech!]))
                abort("Need patriotic eagle");
            use_skill($skill[%fn, Release the Patriotic Screech!]);
            use_if_have_skill(page_text, $skill[Sea *dent: Talk to Some Fish]);
            free_kill(page_text, false);
            cleanUp();
            break;

        case $location[Shadow Rift (The Misspelled Cemetary)]:
            if (my_primestat() == $stat[moxie]) steal();
            if (contains_text(get_property("_seadentWaveZone"), "Shadow Rift")
                && to_int(get_property("lassoTrainingCount")) < 20
                && item_amount($item[sea lasso]) > 0)
                throw_item($item[sea lasso]);
            if (last_monster() == $monster[shadow slab]) {
                if (item_amount($item[Septapus summoning charm]) > 0)
                    throw_item($item[Septapus summoning charm]);
                use_if_have_skill(page_text, $skill[swoop like a bat]);
                use_if_have_skill(page_text, $skill[Perpetrate Mild Evil]);
                // Douse Foe exists only while the Liquidizer is worn. A refused cast leaves the round where it was.
                if (have_equipped($item[Flash Liquidizer Ultra Dousing Accessory])) {
                    int lastRound;
                    while (current_round() > lastRound && to_int(get_property("_douseFoeUses")) < 3
                        && get_property("_douseFoeSuccess") == "false"
                        && current_round() < 25) {
                        lastRound = current_round();
                        use_skill($skill[douse foe]);
                    }
                }
            }
            if (last_monster() == $monster[tumbleweed])
                abort("Unexpected mob encountered in shadow rift");
            if (!can_still_steal() || available_amount($item[pristine fish scale]) < 6)
                use_if_have_skill(page_text, $skill[Sea *dent: Talk to Some Fish]);
            darts();
            cleanUp();
            break;

        case $location[an octopus's garden]:
            if (have_effect($effect[Citizen of a Zone]) == 0 && my_familiar() == $familiar[patriotic eagle] && !highShiny())
                use_skill($skill[%fn, let's pledge allegiance to a Zone]);
            if (last_monster() == $monster[neptune flytrap]) {
                if (have_effect($effect[Everything Looks Red, White and Blue]) == 0 && my_familiar() == $familiar[patriotic eagle])
                    use_skill($skill[%fn, fire a Red, White and Blue Blast]);
                if (my_familiar() == $familiar[sword of s words])
                    use_skill($skill[%fn, kill a lot of these guys]);
                darts();
                if ((have_equipped($item[McHugeLarge left pole]) || available_amount($item[mchugelarge left pole]) == 0)
                    && !contains_text(get_property("trackedMonsters"), "Neptune flytrap")) {
                    foreach sk in $skills[transcendent olfaction,
                        Gallapagosian Mating Call, MCHUGELARGE SLASH]
                        use_if_have_skill(page_text, sk);
                }
                free_kill(page_text, true);
                cleanUp();
            } else if (!free_monster(last_monster())) {
                if (have_equipped($item[spring shoes]) && !banishUsedAtYourLocation("Spring Kick") && highShiny()) {
                    use_skill($skill[spring kick]);
                    use_skill($skill[Sea *dent: Talk to Some Fish]);
                } else {
                    free_run(page_text, true);
                    freeRunFallback(page_text);
                }
            }
            cleanUp();
            break;
        case $location[The Wreck of the Edgar Fitzsimmons]:
            if (last_monster() != $monster[unholy diver] && !free_monster(last_monster())){
                free_run(page_text, true);
                if (last_monster() == $monster[Mer-kin scavenger]){
                    if (have_equipped($item[spring shoes]))
                        use_skill($skill[spring kick]);
                    else 
                        use_if_have_skill(page_text,$skill[Sea *dent: Throw a Lightning Bolt]);
                    use_skill($skill[Sea *dent: Talk to Some Fish]);
                }
                if (last_monster() == $monster[Mine crab]){
                    use_skill($skill[Heartstone: %banish]);
                    use_if_have_skill(page_text,$skill[Sea *dent: Throw a Lightning Bolt]);
                }
            }
            if (last_monster() == $monster[unholy diver]){
                if (get_property("beGregariousCharges").to_int() > 0 && get_property("beGregariousMonster") != "745")
                    use_skill($skill[Be Gregarious]);
                if (my_familiar() == $familiar[Melodramedary])
                    use_skill($skill[%fn, spit on them!]);
                if (have_equipped($item[pro skateboard]))
                    use_skill($skill[Do an epic McTwist!]);
                if (item_amount($item[pulled yellow taffy]) > 0 && highShiny())
                    throw_item($item[pulled yellow taffy]);
                if (have_equipped($item[Fourth of May Cosplay Saber]))
                    use_skill($skill[Use the Force]);
            }
            if (current_round() > 0)
                feelNostalgic(last_monster(), page_text);
            darts();
            free_kill(page_text, true);
            cleanUp();
            break;
        case $location[The Marinara Trench]:
        case $location[The Dive Bar]:
        case $location[Anemone Mine]:
            // Lasso training only counts with both trainer pieces worn.
            if (have_equipped($item[sea cowboy hat]) && have_equipped($item[sea chaps])) {
                throw_item($item[sea lasso]);
            }
            if (last_monster() == $monster[mer-kin miner]){
                steal();
                use_if_have_skill(page_text,$skill[swoop like a bat]);
            }
            // The corral gate applies to both targets: sniffing feeds the
            // step4 pearl hunt, which is over once the corral has started.
            if (((last_monster() == $monster[giant squid] && !contains_text(get_property("trackedMonsters"), "giant squid"))
                || (last_monster() == $monster[Mer-kin tippler] && !contains_text(get_property("trackedMonsters"), "Mer-kin tippler")))
                && $location[The coral corral].turns_spent == 0 && my_familiar() != $familiar[sword of s words]) {
                foreach sk in $skills[transcendent olfaction,
                    Gallapagosian Mating Call, MCHUGELARGE SLASH]
                    use_if_have_skill(page_text, sk);
            }
            if (free_monster(last_monster())) {
                use_if_have_skill(page_text, $skill[BCZ: Refracted Gaze]);
                cleanUp();
            }
            if (highShiny() && last_monster() == $monster[anemone combatant]){
                use_if_have_skill(page_text, $skill[Sea *dent: Throw a Lightning Bolt]);
            }
            if (get_property("_curveballFightsLeft").to_int() > 0 && get_property("_curveballMonster") == "some fish"){
                use_if_have_skill(page_text, $skill[Sea *dent: Talk to Some Fish]);
                cleanUp();
            }
            if (last_monster() == $monster[giant squid] && my_familiar() == $familiar[sword of s words] && to_int(get_property("swordOfSWordsMonster")) != 763)
                use_skill($skill[%fn, kill a lot of these guys]);
            if ((last_monster() != $monster[giant squid] || item_amount($item[comb jelly]) > 0)
                && last_monster() != $monster[Mer-kin tippler]
                && (last_monster() != $monster[Mer-kin miner] || item_amount($item[mer-kin digpick]) > 0)) {
                if (have_item($item[cosmic bowling ball]))
                    free_run(page_text, true);
                use_if_have_skill(page_text, $skill[Sea *dent: Talk to Some Fish]);
                darts();
                free_run(page_text, true);
                freeRunFallback(page_text);
                cleanUp();
            } else {
                free_kill(page_text, true);
            }
            cleanUp();
            break;

        case $location[The Mer-Kin Outpost]:
            if (highShiny()){
                if (last_monster() == $monster[mer-kin healer] && !get_property("trackedMonsters").contains_text("Mer-kin healer"))
                    use_skill($skill[transcendent olfaction]);
                if (have_equipped($item[legendary acorndion]) && !get_property("legendaryAcornsPlanted").contains_text("The Mer-Kin Outpost:SEA_COWS"))
                    use_skill($skill[Juvenile Refrain]);
                if (my_familiar() == $familiar[patriotic eagle] && item_amount($item[pristine fish scale]) >= 6 && get_property("screechCombats").to_int() == 0 && last_monster().phylum == $phylum[mer-kin]){
                    use_skill($skill[%fn, Release the Patriotic Screech!]);
                    if (item_amount($item[ink bladder]) > 0)
                        throw_item($item[ink bladder]);
                } else if (last_monster().phylum != $phylum[fish] && !free_monster(last_monster()) && have_equipped($item[monodent of the sea]) && item_amount($item[pristine fish scale]) < 6)
                    use_skill($skill[Sea *dent: Talk to Some Fish]);
                if (last_monster() == $monster[sea cow] && !seaCowNeeded()){
                    use_skill($skill[spring kick]);
                    if (item_amount($item[ink bladder]) > 0 && my_familiar() != $familiar[sword of s words])
                        throw_item($item[ink bladder]);
                }
                if (my_familiar() == $familiar[peace turkey] || (last_monster() == $monster[sea cow] && $location[The Mer-Kin Outpost].turns_spent >= 24 && get_property("merkinLockkeyMonster") == "" && item_amount($item[sea cowbell]) >= 3) && item_amount($item[ink bladder]) > 0)
                    throw_item($item[ink bladder]);
                free_kill(page_text, true);
                free_run(page_text, false);
                cleanup();
            } else {
                if (to_int(get_property("lassoTrainingCount")) < 20
                    && (my_path().id == 0 || (have_equipped($item[sea cowboy hat])
                        && have_equipped($item[sea chaps]) && item_amount($item[sea lasso]) > 0)))
                    throw_item($item[sea lasso]);
                // While its cowbell and leather are needed, a sea cow skips Talk to Some Fish and item-less kills.
                // A live golem Back-Up chain takes the cow instead.
                boolean golemChain = get_property("_monsterHabitatsFightsLeft") == "0"
                    && to_int(get_property("_monsterHabitatsRecalled")) >= 2
                    && to_int(get_property("_backUpUses")) < 7
                    && get_property("lastCopyableMonster") == "Black Crayon Golem"
                    && have_equipped($item[backup camera])
                    && ($location[The Mer-Kin Outpost].turns_spent < 24
                        || get_property("merkinLockkeyMonster") != "");
                if (last_monster() == $monster[sea cow] && seaCowNeeded() && !golemChain) {
                    free_kill(page_text, true);
                    cleanUp();
                    break;
                }
                // An Acorndion fight has no Monodent, so it skips the Sea *dent branches below.
                if (acornPlantFight() && last_monster() != $monster[time cop]
                    && last_monster() != $monster[black crayon golem]) {
                    if (last_monster() == $monster[Mer-kin burglar] || last_monster() == $monster[Mer-kin raider])
                        free_run(page_text, false);
                    free_kill(page_text, last_monster() == $monster[mer-kin healer]
                        && item_amount($item[mer-kin prayerbeads]) < 2);
                    cleanUp();
                    break;
                }
                if (last_monster() == $monster[time cop]) {
                    darts();
                    cleanUp();
                    break;
                }
                if (last_monster() == $monster[black crayon golem]) {
                    if (get_property("_monsterHabitatsFightsLeft") == "0"
                        && have_effect($effect[everything looks purple]) == 0
                        && to_int(get_property("_monsterHabitatsRecalled")) == 2)
                        use_skill($skill[Blow the Purple Candle!]);
                    else if (get_property("_monsterHabitatsFightsLeft") == "0"
                        && to_int(get_property("_monsterHabitatsRecalled")) < 2)
                        use_skill($skill[RECALL FACTS: MONSTER HABITATS]);
                    if (get_property("_monsterHabitatsFightsLeft") == "0"
                        && to_int(get_property("_monsterHabitatsRecalled")) >= 2
                        && my_familiar() == $familiar[Patriotic Eagle])
                        use_skill($skill[%fn, Release the Patriotic Screech!]);
                    darts();
                    cleanUp();
                    break;
                }
                if ($location[The Mer-Kin Outpost].turns_spent < 24
                    || get_property("merkinLockkeyMonster") != "") {
                    // Back-up to Black Crayon Golem if available
                    if (get_property("_monsterHabitatsFightsLeft") == "0"
                        && to_int(get_property("_monsterHabitatsRecalled")) >= 2
                        && to_int(get_property("_backUpUses")) < 7
                        && get_property("lastCopyableMonster") == "Black Crayon Golem"
                        && have_equipped($item[backup camera])) {
                        use_skill($skill[Back-Up to your Last Enemy]);
                        run_combat();
                    }
                    if (my_familiar() != $familiar[sword of s words] && (highShiny() || available_amount($item[closed-circuit pay phone]) == 0 || lowShiny()) && available_amount($item[pristine fish scale]) < 6 && !free_monster(last_monster())){
                        use_skill($skill[Sea *dent: Talk to Some Fish]);
                        free_kill(page_text,true);
                        cleanUp();
                    }
                    if (last_monster() == $monster[mer-kin healer]
                        && item_amount($item[mer-kin prayerbeads]) < 2) {
                        if (have_equipped($item[baseball diamond]) || (get_property("_curveballMonster") == "some fish"
                                && to_int(get_property("_curveballFightsLeft")) > 0))
                            use_skill($skill[Sea *dent: Talk to Some Fish]);
                        free_kill(page_text, true);
                        if (to_int(get_property("_backUpUses")) < 7 && have_equipped($item[backup camera])) {
                            use_skill($skill[Back-Up to your Last Enemy]);
                            run_combat();
                        }
                        free_run(page_text, false);
                        cleanUp();
                    } else if (last_monster() == $monster[Mer-kin burglar]
                        || last_monster() == $monster[Mer-kin raider]) {
                        if ((highShiny() || available_amount($item[closed-circuit pay phone]) == 0) && my_familiar() == $familiar[sword of s words] && !banishUsedAtYourLocation("Sea *dent"))
                            use_skill($skill[sea *dent: throw a lightning bolt]);
                        free_run(page_text, true);
                    }
                    if (!free_monster(last_monster()))
                        free_kill(page_text, false);
                    cleanUp();
                } else {
                    // turns_spent >= 24 and no lockkey monster
                    if (my_familiar() != $familiar[sword of s words] && (highShiny() || available_amount($item[closed-circuit pay phone]) == 0 || lowShiny()) && available_amount($item[pristine fish scale]) < 6 && !free_monster(last_monster())){
                        use_skill($skill[Sea *dent: Talk to Some Fish]);
                        free_kill(page_text,true);
                        cleanUp();
                    }
                    if (last_monster() == $monster[mer-kin burglar] || last_monster() == $monster[mer-kin raider])
                        free_run(page_text, true);
                    free_kill(page_text,
                        last_monster() == $monster[mer-kin healer]
                        && item_amount($item[mer-kin prayerbeads]) < 2);
                    cleanUp();
                }
            }
            break;

        case $location[The skate park]:
            attack();
            attack();
            cleanUp();
            break;

        case $location[cyberzone 1]:
            if (last_monster() == $monster[eye in the darkness] || last_monster() == $monster[slithering thing]) {
                // A refused cast leaves the round where it was.
                int lastRound;
                while (current_round() > lastRound) {
                    lastRound = current_round();
                    use_skill($skill[Throw Cyber Rock]);
                }
            } else {
                use_if_have_skill(page_text, $skill[Sea *dent: Throw a Lightning Bolt]);
            }
            break;

        case $location[The Coral Corral]:
            if (last_monster() == $monster[wild seahorse] && item_amount($item[sea cowbell]) >= 3 && item_amount($item[sea lasso]) >= 1 && to_int(get_property("lassoTrainingCount")) == 20){
                throw_items($item[sea cowbell], $item[sea cowbell]);
                throw_items($item[sea cowbell], $item[sea lasso]);
                if (current_round() != 0){
                    abort("For some reason seahorse wasn't tamed, check that out");
                }
            }
            if (have_equipped($item[sea cowboy hat]) && have_equipped($item[sea chaps]) && get_property("lassoTrainingCount").to_int() < 20 && item_amount($item[sea lasso]) > 0)
                throw_item($item[sea lasso]);
            if (get_property("_epicMcTwistUsed") == "false" && have_equipped($item[pro skateboard])) {
                if (have_equipped($item[backup camera])) {
                    if (last_monster() == $monster[mer-kin rustler])
                        use_skill($skill[spring kick]);
                    use_skill($skill[Back-Up to your Last Enemy]);
                    use_skill($skill[BCZ: Refracted Gaze]);
                    use_skill($skill[Do an epic McTwist!]);
                    mcTwistMobHit(page_text);
                    free_kill(page_text, true);
                    cleanUp();
                } else {
                    if (last_monster().phylum != $phylum[fish]){
                        if (last_monster() == $monster[mer-kin rustler])
                            use_skill($skill[spring kick]);
                        use_if_have_skill(page_text, $skill[Sea *dent: Talk to some fish]);
                        use_skill($skill[BCZ: Refracted Gaze]);
                        use_if_have_skill(page_text, $skill[Do an epic McTwist!]);
                        if (item_amount($item[pulled yellow taffy]) > 0)
                            throw_item($item[pulled yellow taffy]);
                    } else if (last_monster() == $monster[wild seahorse]){
                        runaway( );
                    } else if (item_amount($item[software glitch]) > 0){
                        throw_item($item[software glitch]);
                        if (last_monster() == $monster[Bugged bugbear]){
                            use_skill($skill[BCZ: Refracted Gaze]);
                            use_if_have_skill(page_text, $skill[Do an epic McTwist!]);
                            if (item_amount($item[pulled yellow taffy]) > 0)
                                throw_item($item[pulled yellow taffy]);
                        } else {
                            abort("Software glitch failed");
                        }
                    }
                    mcTwistMobHit(page_text);
                    free_kill(page_text, true);
                    cleanUp();
                }
            } else if (item_amount($item[sea cowbell]) >= 3 && item_amount($item[sea lasso]) > 0 && to_int(get_property("lassoTrainingCount")) == 20) {
                if (last_monster().phylum == $phylum[plant])
                    use_skill($skill[Tear Away your Pants!]);
                // A banished native gets the unthrown waffle first and never a second banish.
                boolean nativeBanished = $monsters[sea cow, sea cowboy, Mer-kin rustler] contains last_monster()
                    && is_banished(last_monster());
                if (nativeBanished && current_round() > 0 && item_amount($item[waffle]) > 0
                    && !contains_text(get_property("_lastCombatActions"), "it11311")) {
                    throw_item($item[waffle]);
                    run_combat();
                }
                if (get_property("seahorseName") == "" && !nativeBanished) {
                    if ((!contains_text(get_property("banishedMonsters"), "sea cow:")
                        && !contains_text(get_property("banishedMonsters"), "sea cowboy"))
                        || (!contains_text(get_property("banishedMonsters"), "Mer-kin rustler")
                        && !contains_text(get_property("banishedMonsters"), "sea cowboy"))
                        || (!contains_text(get_property("banishedMonsters"), "sea cow:")
                        && !contains_text(get_property("banishedMonsters"), "Mer-kin rustler"))){
                            if (last_monster() == $monster[Mer-kin rustler] && get_property("_curveballFightsLeft").to_int() > 0 && get_property("_curveballMonster") == "some fish"){
                                use_if_have_skill(page_text, $skill[Sea *dent: Talk to Some Fish]);
                                if (last_monster() == $monster[some fish])
                                    cleanUp();
                            }
                            if (item_amount($item[waffle]) > 0
                                && !contains_text(get_property("_lastCombatActions"), "it11311")) {
                                throw_item($item[waffle]);
                                if (last_monster() == $monster[wild seahorse])
                                    run_combat();
                            }
                            free_run(page_text, true);
                            if (last_monster() == $monster[mer-kin rustler]){
                                if (have_skill($skill[heartstone: %banish]) && get_property("heartstoneBanishUnlocked") == "true"){
                                    use_skill($skill[heartstone: %banish]);
                                } 
                            } else if (last_monster() == $monster[sea cowboy]){
                                use_skill($skill[Sea *dent: Throw a Lightning Bolt]);
                            } else if (last_monster() == $monster[sea cow]){
                                use_skill($skill[Sea *dent: Throw a Lightning Bolt]);
                            }
                        }
                }
                if (item_amount($item[waffle]) > 0
                    && !contains_text(get_property("_lastCombatActions"), "it11311")) {
                    throw_item($item[waffle]);
                    run_combat();
                }
                if (get_property("_curveballFightsLeft").to_int() > 0 && get_property("_curveballMonster") == "some fish"){
                    use_if_have_skill(page_text, $skill[Sea *dent: Talk to Some Fish]);
                    if (last_monster() == $monster[some fish])
                        cleanUp();
                }
                if (my_familiar() != $familiar[sword of s words] && item_amount($item[ink bladder]) > 0)
                    throw_item($item[ink bladder]);
                free_run(page_text, false);
                free_kill(page_text, false);
                cleanUp();
            } else {
                if (last_monster() == $monster[wild seahorse]) {
                    runaway( );
                } else if (last_monster() == $monster[mer-kin rustler]){
                    if (combatBan() != $skill[none]){
                        use_skill(combatBan());
                    } else {
                        free_run(page_text, true);
                    }
                } else if (last_monster() == $monster[sea cow] && doneWithSeaCow()){
                    if (combatBan() != $skill[none]){
                        use_skill(combatBan());
                    } else {
                        free_run(page_text, true);
                    }
                } else if (last_monster() == $monster[sea cowboy] && doneWithCowboy()){
                    if (combatBan() != $skill[none]){
                        use_skill(combatBan());
                    } else {
                        free_run(page_text, true);
                    }
                }
                // Fight being killed from here on -- the one safe moment for a
                // Feel Nostalgic charge on the cow's table.
                if (current_round() > 0)
                    feelNostalgic(last_monster(), page_text);
                // Club 'Em Across the Battlefield is 5/day and does nothing
                // once a noncombat has already been forced into a combat.
                if (have_equipped($item[legendary seal-clubbing club])
                    && to_int(get_property("_clubEmBattlefieldUsed")) < 5)
                    use_skill($skill[Club 'Em Across the Battlefield]);
                cleanUp();
            }
            break;

        case $location[The Caliginous Abyss]:
            if ((highShiny() || available_amount($item[closed-circuit pay phone]) == 0) && item_amount($item[sea lasso]) > 1 && to_int(get_property("lassoTrainingCount")) < 20 && have_equipped($item[sea cowboy hat]))
                throw_item($item[sea lasso]);
            if (last_monster() == $monster[peanut] && to_int(get_property("lastColosseumRoundWon")) < 15) {
                if (have_item($item[august scepter]) && have_item($item[2002 Mr. Store Catalog]) && have_skill($skill[just the facts]) && have_familiar($familiar[patriotic eagle]) && (available_amount($item[waffle]) > 1 || (available_amount($item[waffle]) == 1 && get_property("seahorseName") != "")))
                    throw_item($item[waffle]);
                else 
                    cleanUp();
                run_combat();
            } else if (free_monster(last_monster())) {
                cleanUp();
            } else {
                if (item_amount($item[spooky VHS tape]) > 0
                    && get_property("spookyVHSTapeMonster") == ""
                    && to_int(get_property("momSeaMonkeeProgress")) < 36
                    && $monsters[slithering thing, eye in the darkness,
                        school of many] contains last_monster())
                    throw_item($item[spooky VHS tape]);
                if (get_property("_monsterHabitatsRecalled") != "3" && get_property("_monsterHabitatsFightsLeft") == "0" && !highShiny() && (have_item($item[server room key]) || $location[The Mer-Kin Outpost].turns_spent < 29)) {
                    if ($monsters[slithering thing, eye in the darkness] contains last_monster())
                        use_skill($skill[RECALL FACTS: MONSTER HABITATS]);
                }
                if (last_monster() == $monster[school of many]) {
                    use_if_have_skill(page_text, $skill[Sea *dent: Throw a Lightning Bolt]);
                    for i from 1 to 4
                        use_skill($skill[garbage nova]);
                }
                free_kill(page_text, false);
                cleanUp();
            }
            break;

        case $location[Mer-kin Elementary School]:
            if (free_monster(last_monster())) {
                use_if_have_skill(page_text, $skill[BCZ: Refracted Gaze]);
                if (have_equipped($item[legendary seal-clubbing club]) && to_int(get_property("_clubEmBattlefieldUsed")) < 5){
                    use_skill($skill[Club 'Em Across the Battlefield]);
                } else {
                    cleanUp();
                }
            } else if (last_monster() == $monster[Mer-kin teacher]
                || last_monster() == $monster[Mer-kin punisher]
                || last_monster() == $monster[Mer-kin monitor]) {
                if (have_equipped($item[spring shoes])
                    && !banishUsedAtYourLocation("Spring Kick")) {
                    if ((last_monster() == $monster[mer-kin teacher]
                        && item_amount($item[mer-kin bunwig]) > 0)
                        || (last_monster() == $monster[mer-kin punisher]
                        && item_amount($item[mer-kin mouthsoap]) > 0))
                        use_skill($skill[spring kick]);
                }
                if (free_monster(to_monster(get_property("lastCopyableMonster")))
                    && to_int(get_property("_backUpUses")) < 11
                    && have_equipped($item[backup camera])) {
                    use_skill($skill[Back-Up to your Last Enemy]);
                    use_if_have_skill(page_text, $skill[BCZ: Refracted Gaze]);
                    if (have_equipped($item[legendary seal-clubbing club]) && to_int(get_property("_clubEmBattlefieldUsed")) < 5)
                        use_skill($skill[Club 'Em Across the Battlefield]);
                    if (free_monster(last_monster())) {
                        cleanUp();
                    } else {
                        abort("backed up to a nonfree monster?");
                    }
                }
            }
            if (my_familiar() == $familiar[peace turkey] && last_monster() != $monster[some fish])
                throw_item($item[ink bladder]);
            if (current_round() > 0)
                feelNostalgic(last_monster(), page_text);
            if (bcz_gaze_ready()) {
                use_skill($skill[Sea *dent: Talk to Some Fish]);
                if (to_monster(get_property("lastEncounter")) != $monster[none] && item_amount($item[mer-kin cheatsheet]) < 10)
                    use_skill($skill[BCZ: Refracted Gaze]);
                if (have_equipped($item[legendary seal-clubbing club]) && to_int(get_property("_clubEmBattlefieldUsed")) < 5){
                    use_skill($skill[Club 'Em Across the Battlefield]);
                }
            }
            free_kill(page_text, true);
            cleanUp();
            break;

        case $location[Mer-kin Library]:
            if (free_monster(last_monster())) {
                if (bcz_gaze_ready())
                    use_skill($skill[BCZ: Refracted Gaze]);
                cleanUp();
            }
            if (to_int(get_property("merkinVocabularyMastery")) >= 90) {
                while (get_property("dreadScroll2") == "0"
                    && item_amount($item[mer-kin healscroll]) > 0
                    && current_round() > 0)
                    throw_item($item[mer-kin healscroll]);
                while (get_property("dreadScroll5") == "0"
                    && item_amount($item[mer-kin killscroll]) > 0
                    && current_round() > 0 && last_monster().phylum == $phylum[mer-kin])
                    throw_item($item[mer-kin killscroll]);
                if (free_monster(last_monster())) {
                    if (bcz_gaze_ready())
                        use_skill($skill[BCZ: Refracted Gaze]);
                } else {
                    if (item_amount($item[mer-kin knucklebone]) == 0) {
                        if (bcz_gaze_ready()) {
                            use_skill($skill[Sea *dent: Talk to Some Fish]);
                            use_skill($skill[BCZ: Refracted Gaze]);
                        }
                    } else if (last_monster() == $monster[Mer-kin alphabetizer]) {
                        use_skill($skill[spring kick]);
                    } else if (last_monster() == $monster[Mer-kin drifter]) {
                        free_run(page_text, true);
                    }
                    free_kill(page_text, true);
                    cleanUp();
                }
            } else {
                if (free_monster(to_monster(get_property("lastCopyableMonster")))
                    && to_int(get_property("_backUpUses")) < 11
                    && have_equipped($item[backup camera])) {
                    use_skill($skill[Back-Up to your Last Enemy]);
                    use_skill($skill[BCZ: Refracted Gaze]);
                } else if (item_amount($item[mer-kin healscroll]) == 0 && YogHealingsNeeded[available_amount($item[mer-kin prayerbeads])] - YogHealingsOwned() > pulls_remaining( ) - reservedPulls()){
                    if (bcz_gaze_ready() && last_monster() != $monster[Mer-kin researcher])
                        use_skill($skill[BCZ: Refracted Gaze]);
                    free_kill(page_text, true);
                    cleanUp();
                }
            }
            if (my_familiar() == $familiar[peace turkey])
                throw_item($item[ink bladder]);
            cleanUp();
            break;

        case $location[Mer-kin Gymnasium]:
            while (get_property("dreadScroll2") == "0"
                && item_amount($item[mer-kin healscroll]) > 0
                && current_round() > 0)
                throw_item($item[mer-kin healscroll]);
            while (get_property("dreadScroll5") == "0"
                && item_amount($item[mer-kin killscroll]) > 0
                && current_round() > 0 && last_monster().phylum == $phylum[mer-kin])
                throw_item($item[mer-kin killscroll]);
            if (get_property("skateParkStatus") == "war" && get_property("_utsGymForceNC") == "true"){
                foreach sk in $skills[Launch spikolodon spikes, MCHUGELARGE avalanche]
                    use_if_have_skill(page_text, sk);
            }
            if (free_monster(last_monster())) {
                if (bcz_gaze_ready())
                    use_skill($skill[BCZ: Refracted Gaze]);
            } else {
                free_run(page_text, true);
                gymBrickFirst(page_text);
                if (current_round() > 0)
                    free_kill(page_text, false);
            }
            if (item_amount($item[ink bladder]) > 0)
                throw_item($item[ink bladder]);
            cleanUp();
            break;

        case $location[Mer-kin Colosseum]:
            // Colosseum rounds need WINS, so this drains free kills and never
            // Use the Force (which forfeits the win); the saber is not
            // equipped here, so its last-resort clause stays dead.
            // A champion's specials take hold from round 2, so one Saucegeyser must kill it. When it can't, leave
            // the fight rather than lose it.
            if (current_round() > 0 && last_monster().boss && have_skill($skill[saucegeyser])) {
                // championCheck() reads _utsChampionRanEst to stop a rerun before the turn.
                if (geyserLowRoll() < monster_hp()) {
                    set_property("_utsChampionRanEst", to_string(geyserLowRoll()));
                    string why = "UTS: " + last_monster() + " has " + monster_hp() + " HP and one Saucegeyser is estimated at "
                        + geyserLowRoll() + ". Raise Mysticality or spell damage, or fight it by hand, then rerun.";
                    free_run_any(page_text, false);
                    if (current_round() > 0)
                        runaway();
                    if (current_round() > 0)
                        why += " The fight is still in progress: finish it by hand.";
                    print(why, "red");
                    abort(why);
                }
                int castRound = current_round();
                use_skill($skill[saucegeyser]);
                if (current_round() > castRound)
                    set_property("_utsChampionRanEst", to_string(geyserLowRoll()));
            } else if (current_round() > 0)
                free_kill(page_text, false);
            if (to_int(get_property("lastColosseumRoundWon")) < 15)
                cleanUp();
            break;

        case $location[Mer-kin Temple (Right Door)]:
            yogUrtFight();
            break;

        case $location[Mer-kin Temple (Left Door)]:
            if (have_effect($effect[null afternoon]) == 0){
                if (item_amount($item[crayon shavings]) >= 8){
                    for i from 1 to 4
                        throw_items($item[crayon shavings], $item[crayon shavings]);
                } else {
                    while (delevelers() > 0 && (my_basestat($stat[moxie]) + 10 < monster_attack( ) || my_basestat($stat[muscle]) - 30 < monster_defense( ))){
                        foreach _, pair in candidates {
                            if (item_amount(pair.a) > 0 && item_amount(pair.b) > 0) {
                                if (pair.a == pair.b && (item_amount(pair.a) < 2 || pair.b == $item[sea lasso]))
                                    continue;
                                if ((pair.a == $item[sea lasso] || pair.b == $item[sea lasso]) && itemUsedThisCombat($item[sea lasso]))
                                    continue;
                                throw_items(pair.a, pair.b);
                                break;
                            }
                        }
                        boolean lassoSpent = item_amount($item[sea lasso]) > 0 && itemUsedThisCombat($item[sea lasso]);
                        if (delevelers() == 1 || (lassoSpent && delevelers() == 2)){
                            foreach it in $items[Mer-kin mouthsoap,crayon shavings,table tennis ball,sea cowbell]
                                if (item_amount(it) == 1)
                                    throw_item(it);
                            if (delevelers() == 1 && item_amount($item[sea lasso]) > 0)
                                break;
                        }
                        if (current_round() == 0)
                            break;
                    }
                }
            }
            while (current_round() > 0)
                attack();
            break;

        case $location[Mer-kin Temple (Center Door)]:
            // Raise Backup Dancer is a Pastamancer skill; it is only a damage boost
            // here, so skip it rather than erroring out on accounts without it.
            if (have_skill($skill[raise backup dancer])) {
            use_skill($skill[raise backup dancer]);
            use_skill($skill[raise backup dancer]);
            }
            cleanUp();
            break;

        case $location[Mer-kin Temple]:
            if (last_monster() == $monster[Yog-Urt, Elder Goddess of Hatred]){
                if (my_maxhp() > 311)
                    abort("Too much HP to beat Yogurt (need < 312 after debuff) — check what's granting HP");
                if (available_amount($item[crayon shavings]) >= 9)
                    throw_items($item[crayon shavings], $item[mer-kin healscroll]);
                else 
                    throw_items($item[table tennis ball], $item[mer-kin healscroll]);
                throw_items($item[Mer-kin mouthsoap], $item[waterlogged scroll of healing]);
                throw_item($item[sea gel]);
                if (equipped_amount($item[mer-kin prayerbeads]) < 3)
                    throw_item($item[New Age healing crystal]);
                if (equipped_amount($item[mer-kin prayerbeads]) < 2)
                    throw_item($item[soggy used band-aid]);
                cleanUp();
                attack();
                attack();
                attack();
            }
            if (last_monster() == $monster[Shub-Jigguwatt, Elder God of Violence]){
                for i from 1 to 4
                    throw_items($item[crayon shavings], $item[crayon shavings]);
                while (current_round() > 0)
                    attack();
            }
            if (last_monster() == $monster[Dad Sea Monkee]){
                cli_execute("dad");
                abort("execute spells in the above order, can use shrap instead of toynado and volcanometeor instead of awesome balls of fire");
            }
            break;
    }

    // ── Monster-based logic (runs after location logic) ───────────────────────
    switch (last_monster()) {
        case $monster[black crayon golem]:
            if (get_property("_monsterHabitatsFightsLeft") == "0"
                && to_int(get_property("_monsterHabitatsRecalled")) < 3)
                use_skill($skill[RECALL FACTS: MONSTER HABITATS]);
            // trackedMonsters records mafia's own capitalisation, so compare
            // lowercased rather than guessing at it.
            if (!contains_text(to_lower_case(get_property("trackedMonsters")),
                "black crayon golem:mchugelarge slash")) {
                foreach sk in $skills[Gallapagosian Mating Call, MCHUGELARGE SLASH]
                    use_if_have_skill(page_text, sk);
                use_skill($skill[Club 'Em Into Next Week]);
            }
            // In-place summons (the Shub shavings fallback) reach this case
            // with no location logic to finish the fight; a no-op when a
            // location case already resolved it.
            cleanUp();
            break;
        case $monster[unholy diver]:
            killDiver(page_text);
            break;
        case $monster[sea cowboy]:
            use_skill($skill[%fn, kill a lot of these guys]);
            free_kill(page_text, true);
            cleanUp();
            break;
        case $monster[rotten dolphin thief]:
            cleanUp();
            break;
        case $monster[kid who is too old to be Trick-or-Treating]:
        case $monster[suburban security civilian]:
        case $monster[vandal kid]:
            cleanUp();
            break;
    }
}