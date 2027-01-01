import UnderTheSeaGlobals.ash;

// ─── PER-ACCOUNT CONFIG ───────────────────────────────────────────────────────
// Set with the mafia CLI; all default to off.
// uts_godRunGuard, uts_postloopCommand, uts_usePilsners, uts_postLoopRunOutEagleBanish, uts_postLoopFarmPearls, uts_postLoopCloverFishy, uts_postLoopPrepCodpiece and uts_pearloArgs
// uts_acornOutpost=true plants the Outpost Acorndion Refrain and banishes.
// uts_saveSeadentWave=true never floods the Shadow Rift or the Skeleton Store, leaving Summon a Wave for later in the day.
// uts_spadeLasso=true trains the lasso on the Archaeologist's Spade's skeletons even with a pay phone.
// see the README for what each does.
familiar chosenFamiliar = $familiar[none]; //For 

// ─── MOOD ─────────────────────────────────────────────────────────────────────
    void use_familiar(string mod){
        if (mod == "-combat"){
            foreach fam in $familiars[peace turkey, disgeist]{
                if (have_familiar(fam)){
                    switchFamiliar(fam);
                    return;
                }
            }
        }
        if (mod == "combat"){
            foreach fam in $familiars[Jumpsuited Hound Dog]{
                if (have_familiar(fam)){
                    switchFamiliar(fam);
                    return;
                }
            }
        }
        if (mod == "exp"){
            //This is for the bosses to get some exp out of them, has to be a no attack fam
            foreach fam in $familiars[chest mimic,Melodramedary,cooler yeti,cookbookbat,none]{
                if (have_familiar(fam)){
                    switchFamiliar(fam);
                    return;
                }
            }
        }
        familiar fam;
        if (mod == "itdrop"){
            if (chosenFamiliar != $familiar[none])
                fam = chosenFamiliar;
            else if (have_familiar($familiar[Red-Nosed Snapper]))
                fam = $familiar[Red-Nosed Snapper];
            else if (have_effect($effect[driving waterproofly]) > 0 && have_familiar($familiar[jill-of-all-trades]))
                fam = $familiar[jill-of-all-trades];
            else if (jellyfishReady())
                fam = $familiar[Space Jellyfish];
        }
        if (fam == $familiar[none]){
            fam = $familiar[grouper groupie];
        }
        // The familiar command errors on one you do not own, and an
        // uncaptured error ends the script.
        if (!have_familiar(fam)) {
            print("No " + fam + " to switch to; keeping " + my_familiar() + ".", "red");
            return;
        }
        switchFamiliar(fam);
        // Prince George goes on whichever familiar the item setup just settled on, and only the first time, since the costume is once a day and lasts until rollover.
        if (mod == "itdrop")
            mummery();
        return;
    }

    void mood(string mod) {
        effect [int] itdrop;
        int i;
        switch (mod) {
            case "superitdrop":
                foreach ef in $effects[Hustlin',Steely-Eyed Squint,Party Soundtrack,Best Pals]{
                    itdrop[i] = ef;
                    i += 1;
                }
            case "itdrop":
                foreach ef in $effects[Who's Going to Pay This Drunken Sailor?,Fat Leon's Phat Loot Lyric,Lubricating Sauce,Thoughtful Empathy,Singer's Faithful Ocelot,
                    Leash of Linguini,Empathy,donho's bubbly ballad,the ballad of richie thingfinder]{
                    itdrop[i] = ef;
                    i += 1;
                }
                foreach i, ef in itdrop {
                    if (to_skill(ef) != $skill[none] && !have_skill(to_skill(ef)))
                        continue;
                    if (ef == $effect[Party Soundtrack] && available_amount($item[Cincho de Mayo]) == 0)
                        continue;
					if ((ef == $effect[Thoughtful Empathy] || ef == $effect[Lubricating Sauce]) && !have_item($item[April Shower Thoughts Shield]))
						continue;
                    if (have_effect(ef) == 0)
                        cli_execute(ef.default);
                }
                // Free +item from the Source Terminal. Guarded internally, so
                // calling it on every itdrop setup just tops the buff back up
                // when it lapses and is a no-op the rest of the time.
                sourceEnhance();
                // Same idea for the briefcase's +50% item tab buff: internally
                // guarded, so this just re-acquires it when the 50 turns lapse.
                briefcase();
                print("Item drop is " + numeric_modifier("item drop"));
                break;
            case "-combat":
                foreach ef in $effects[the sonata of sneakiness, ultra-soft steps,
                    Wild and Westy!, hiding from seekers, life goals,
                    Smooth Movements, Apriling Band Patrol Beat,
                    silent running, feeling lonely] {
                    if (have_effect(ef) == 0) {
                        if (ef == $effect[ultra-soft steps]
                            && item_amount($item[ultra-soft ferns]) == 0) continue;
                        if (ef == $effect[life goals]
                            && item_amount($item[Life Goals Pamphlet]) == 0) continue;
                        if (ef == $effect[Wild and Westy!]
                            && (to_int(get_property("_photoBoothEffects")) >= 3 || !loungeHas("photobooth.gif"))) continue;
                        if (ef == $effect[Apriling Band Patrol Beat] && (available_amount($item[apriling band helmet]) == 0 || total_turns_played() < to_int(get_property("nextAprilBandTurn")))) continue;
                        if (to_skill(ef) != $skill[none] && !have_skill(to_skill(ef))) continue;
                        cli_execute(ef.default);
                    }
                }
                print("Combat rate is " + numeric_modifier("Combat Rate"));
                break;
            case "combat":
                foreach ef in $effects[Carlweather's Cantata of Confrontation,
                    Fresh Breath, Musk of the Moose, Crunchy Steps, Apriling Band Battle Cadence,
                    Towering Muscles, Attracting Snakes, Bloodbathed] {
                    if (have_effect(ef) == 0) {
                        if (ef == $effect[Crunchy Steps]
                            && item_amount($item[crunchy brush]) == 0) continue;
                        if (ef == $effect[Towering Muscles]
                            && (get_property("yogUrtDefeated") == "false"
                                || to_int(get_property("_photoBoothEffects")) >= 3 || !loungeHas("photobooth.gif"))) continue;
                        if (ef == $effect[Fresh Breath]
                            && (get_property("_aug6Cast") == "true" || highShiny())) continue;
                        if (ef == $effect[Bloodbathed]
                            && lowShiny() == true) continue;
                        if (ef == $effect[Apriling Band Battle Cadence] && (available_amount($item[Apriling band helmet]) == 0 || total_turns_played() < to_int(get_property("nextAprilBandTurn")))) continue;
                        if (to_skill(ef) != $skill[none] && !have_skill(to_skill(ef))) continue;
                        cli_execute(ef.default);
                    }
                }
                print("Combat rate is " + numeric_modifier("Combat Rate"));
                break;
            case "hotres":
            case "spookyres":
            case "stenchres":
                foreach ef in $effects[Astral Shell, Minor Invulnerability,
                    Elemental Saucesphere] {
                    if (ef == $effect[Minor Invulnerability]
                        && item_amount($item[scroll of minor invulnerability]) == 0) continue;
                    if (to_skill(ef) != $skill[none] && !have_skill(to_skill(ef))) continue;
                    if (have_effect(ef) == 0) cli_execute(ef.default);
                }
                break;
            case "sleazeres":
            case "coldres":
                foreach ef in $effects[Astral Shell, Minor Invulnerability,
                    Elemental Saucesphere, scarysauce] {
                    if (ef == $effect[Minor Invulnerability]
                        && item_amount($item[scroll of minor invulnerability]) == 0) continue;
                    if (to_skill(ef) != $skill[none] && !have_skill(to_skill(ef))) continue;
                    if (have_effect(ef) == 0) cli_execute(ef.default);
                }
                break;
            case "colosseum":
                foreach ef in $effects[Ultraheart, Carol of the Hells,
                    Elron's Explosive Etude, Big, Favored by Lyle,
                    The Magical Mojomuscular Melody,
                    Tubes of Universal Meat, Mariachi Moisture,Everybody Calls Him Gorgon] {
                    if (to_skill(ef) != $skill[none] && !have_skill(to_skill(ef))) continue;
                    if (ef == $effect[Ultraheart] && get_property("heartstoneBuffUnlocked") == false) continue;
                    if (ef == $effect[Everybody Calls Him Gorgon] && have_effect(ef) == 0
                        && (!lowShiny() || get_property("_clanFortuneBuffUsed") == "true" || !loungeHas("fortuneteller.gif"))) continue;
					if ((ef == $effect[Tubes of Universal Meat] || ef == $effect[Mariachi Moisture]) && !have_item($item[April Shower Thoughts Shield]))
						continue;
                    if (have_effect(ef) == 0) cli_execute(ef.default);
                }
                break;
            case "shub":
                foreach ef in $effects[ruthlessly efficient,Juiced Out,Juiced,Starry-Eyed,Gummiheart,Carol of the Bulls,Song of Bravado,Quiet Desperation,Stevedave's Shanty of Superiority,Rage of the Reindeer] {
                    if (to_skill(ef) != $skill[none] && !have_skill(to_skill(ef))) continue;
                    if (effect_to_item(ef) != $item[none] && item_amount(effect_to_item(ef)) == 0) continue;
                    if (ef == $effect[Starry-Eyed] && get_property("telescopeUpgrades") == "0") continue;
                    if (have_effect(ef) == 0) cli_execute(ef.default);
                }
                break;
        }
    }

// ─── POST ADVENTURE ───────────────────────────────────────────────────────────
    void blackGlass(){
        use_familiar("itdrop");
        equip($item[really, really nice swimming trunks]);
        visit_url("monkeycastle.php?who=1");
        if (available_amount($item[black glass]) == 0) 
            buy($coinmaster[Big Brother], 1, $item[black glass]);
    }

    // MP for one fight's kill: three casts of the spell cleanUp() leads with, at most half of max MP.
    int fightMP() {
        skill kill = have_skill($skill[saucegeyser]) ? $skill[saucegeyser] : $skill[saucestorm];
        return min(my_maxmp() / 2, 3 * mp_cost(kill));
    }

    // MP up to goal that meat buys in Doc Galaktik's tonics at their low roll of 9, after selling drops the run
    // never uses. Never under fightMP(), and stops the run when even that is out of reach.
    int affordableMP(int goal) {
        int price = npc_price($item[Doc Galaktik's Invigorating Tonic]);
        if (price <= 0)
            return goal;
        if (my_meat() < price * ((goal + 8) / 9)) {
            foreach it in $items[Eye Agate, Azurite, Lapis Lazuli, dense meat stack]
                if (item_amount(it) > 0 && !autosell(item_amount(it), it))
                    print("Couldn't autosell the " + it + ".", "red");
        }
        int fight = min(goal, fightMP());
        int afford = my_meat() / price * 9;
        if (afford < fight && my_mp() < fight && (!restore_mp(fight) || my_mp() < fight)) {
            string why = "UTS: " + my_mp() + " MP and " + my_meat() + " meat can't cover the " + fight
                + " MP of the next fight. Get MP or meat, then rerun.";
            print(why, "red");
            abort(why);
        }
        return min(goal, max(fight, my_meat() / price * 9));
    }

    // The MP recovery target setMPRecovery() last wrote.
    string mpTargetSet;

    // MP recovery up to 250 or what meat buys, starting before a fight's kill casts run short.
    void setMPRecovery() {
        float mpTar = min(1, affordableMP(250) / to_float(my_maxmp()));
        float mpLow = min(mpTar, max(mpTar * 0.5, fightMP() / to_float(my_maxmp())));
        string mpAutoRecovery = to_float(round(mpLow * 10000))/10000;
        string mpAutoRecoveryTarget = to_float(round(mpTar * 10000))/10000;
        set_property("mpAutoRecovery",       mpAutoRecovery);
        set_property("mpAutoRecoveryTarget", mpAutoRecoveryTarget);
        mpTargetSet = mpAutoRecoveryTarget;
    }

    void post_adv() {
        if (get_property("_lastCombatLost") == "true"){
            if (have_effect($effect[beaten up]) > 0){
                if (have_skill($skill[Tongue of the Walrus]))
                    use_skill($skill[Tongue of the Walrus]);
                else
                    cli_execute("campground rest");
            }
            set_property("_lastCombatLost", "false");
            abort("It appears you lost the last combat, look into that");
        }
        if (have_effect($effect[really quite poisoned]) > 0)
            cli_execute("uneffect really quite poisoned");
        if (have_effect($effect[Marked by the Don]) > 0 && have_skill($skill[disco nap]))
            use_skill($skill[disco nap]);
        modes = "";
        if (get_property("NCtoC") == "true")
            set_property("NCtoC", "false");

        if (get_property("isMerkinHighPriest") == "false" && get_property("seahorseName") != "")
            dreadSeedCheck();
        if (get_property("autumnatonQuestLocation") == "" && item_amount($item[autumn-aton]) > 0)
            useAutumnaton();
        if (to_int(get_property("_universeCalculated")) < min(2, to_int(get_property("skillLevel144"))) && (reverse_numberology() contains 69))
            cli_execute("numberology 69");
        if (to_int(get_property("trainsetPosition")) >= to_int(get_property("lastTrainsetConfiguration")) + 42) {
            visit_url("campground.php?action=workshed");
            trainset();
        }
        if (have_effect($effect[resined]) == 0 && item_amount($item[inflammable leaf]) > 50)
            use($item[distilled resin]);
        if (item_amount($item[whirled peas]) >= 2)
            retrieve_item($item[handful of split pea soup]);
        if (have_skill($skill[Summon Taffy]))
            if (mp_cost($skill[Summon Taffy]) < my_mp() && get_property("_taffyYellowSummons") == 0)
                use_skill($skill[Summon Taffy]);
        // The Seaceress kill sets questL13Final to finished; the run's end block takes over from there.
        if (my_path().id == 55 && get_property("questL13Final") != "finished"){
            if (my_adventures() == 0) {
                if (item_amount($item[astral six-pack]) > 0) 
                    use($item[astral six-pack]);
                if (item_amount($item[astral pilsner]) > 0) {
                    cli_execute("shrug Donho's Bubbly Ballad");            
                    if (have_skill($skill[The Ode to Booze]))
                        use_skill($skill[the ode to booze]);
                    drink($item[astral pilsner]);
                } else {
                    abort("no more easy diet");
                }
            }
            if (have_effect($effect[Driving Waterproofly]) == 0) {
                if (get_workshed() == $item[Asdon Martin keyfob (on ring)]){
                    if (get_fuel() == 0 && !pulledToday($item[pie man was not meant to eat])){
                        if (pullSequence($item[pie man was not meant to eat])
                            && !cli_execute("asdonmartin fuel 1 pie man was not meant to eat"))
                            print("Could not fuel the Asdon Martin with the pie.", "red");
                    }
                    if (get_fuel() >= 37)
                        cli_execute("asdonmartin drive Waterproofly");
                    else
                        abort("Asdon Martin owners, fuel car manually until I can get some guidance on which foods are best");
                }
            }
            if (have_effect($effect[fishy]) == 0) {
                if (have_item($item[fishy pipe]) && item_amount($item[closed-circuit pay phone]) > 0 && have_item($item[Monodent of the Sea]) && have_item($item[Platinum Yendorian Express Card]) && get_property("_fishyPipeUsed") == "false" && lowShiny() == false && highShiny() == false){
                    if (item_amount($item[fishy pipe]) == 0)
                        cli_execute("pull fishy pipe");
                    use($item[fishy pipe]);
                } else if (((highShiny() || lowShiny()) && eatSardines()) || heldFishy()) {
                } else {
                    int fishSauceCost = mall_price($item[fish sauce]) + valueOfSpleen();
                    item cheapest = fishSauceCost <= mall_price($item[cuppa Gill tea]) ? $item[fish sauce] : $item[cuppa Gill tea];
                    if (!pulledToday($item[fish sauce]) && !pulledToday($item[cuppa Gill tea]) && pulls_remaining() > reservedPulls()
                        && fishyPullOpen(cheapest) && pullSequence(cheapest) && !useFishy(cheapest))
                        print("The " + cheapest + " gave no Fishy.", "red");
                    if (have_effect($effect[fishy]) == 0 && fullness_limit() - my_fullness() >= 2 && retrieve_item($item[white rice]))
                        eatSushi();
                }
                if (have_effect($effect[fishy]) == 0 && !lastFishy())
                    abort("Out of Fishy with nothing left to give it. " + fishyReport());
            }
        } else if (my_path().id == 0){
            if (item_amount($item[sea lasso]) == 0)
                retrieve_item($item[sea lasso]);
            if (my_adventures() == 0) {
                abort("Out of adventures, run consume");
            }
            if (have_effect($effect[fishy]) == 0) {
                if (have_item($item[fishy pipe]) && get_property("_fishyPipeUsed") == "false"){
                    use($item[fishy pipe]);
                } else if (my_spleen_use() < spleen_limit()) {
                    retrieve_item($item[fish sauce]);
                    chew($item[fish sauce]);
                } else {
                    abort("get fishy");
                }
            }
        }

        if (available_amount($item[bat wings]) > 0
            && (my_mp() < (my_maxmp() - 1000) || my_mp() < 150)) {
            equip($item[bat wings]);
            use_skill($skill[rest upside down]);
        }

        // The buffer holds one item and the next theft overwrites it, so this
        // has to act now.
        item stolen = to_item(get_property("dolphinItem"));
        // Not for high shiny, which would rather spend the turn elsewhere, and not
        // while falling-down drunk, when the next adventure fails anyway.
        if ((whistleWorthy contains stolen) && stillWanted(stolen) && !highShiny()
            && my_adventures() > 0 && my_inebriety() <= inebriety_limit()) {
            boolean refused;
            if (item_amount($item[dolphin whistle]) == 0 && !durableWhistleReady()
                && item_amount($item[sand dollar]) > sandDollarsOwed())
                refused = !buy($coinmaster[Big Brother], 1, $item[dolphin whistle]);
            item whistle;
            if (durableWhistleReady())
                whistle = $item[durable dolphin whistle];
            else if (item_amount($item[dolphin whistle]) > 0)
                whistle = $item[dolphin whistle];
            // use() returns true having used nothing mid-fight, and true on a lost
            // thief fight, so the emptied buffer is what says the whistle blew.
            boolean ignored;
            if (whistle != $item[none])
                ignored = use(whistle);
            boolean blew = get_property("dolphinItem") == "";
            string why;
            if (blew)
                why = "blew the " + whistle;
            else if (whistle != $item[none])
                why = "the " + whistle + " would not blow";
            else if (refused)
                why = "Big Brother would not sell a whistle";
            else
                why = "no whistle, and " + item_amount($item[sand dollar])
                    + " sand dollars against " + sandDollarsOwed() + " owed";
            if (stolen != dolphinSaid || why != dolphinSaidWhy) {
                step("a dolphin took " + stolen + "; " + why + ".");
                dolphinSaid = stolen;
                dolphinSaidWhy = why;
            }
            // A later theft of the same item is a new event.
            if (blew) {
                dolphinSaid = $item[none];
                dolphinSaidWhy = "";
            }
        }
        if (my_meat( ) < 300){
            foreach it in $items[dull fish scale, rough fish scale]{
                autosell(item_amount(it), it );
            }
        }

        // VHS tape monster follow-up
        if (total_turns_played() >= to_int(get_property("spookyVHSTapeMonsterTurn")) + 8
            && get_property("spookyVHSTapeMonster") != "") {
            if (doSWord()) {
                switchFamiliar($familiar[sword of s words]);
                mood("itdrop");
                tempEquipment("item drop,sea",if_equip($item[legendary seal-clubbing club]) + "shark jumper,scale-mail underwear," + bathysphere($item[toy cupid bow]));
            } else {
                use_familiar("itdrop");
                tempEquipment(pearlRes[ps] + ",sea",if_equip($item[legendary seal-clubbing club]) + "shark jumper,scale-mail underwear," + bathysphere($item[none]));
            }
            adv1(pearlLoc[ps]);
        }

        // VHS tape recording window
        if (item_amount($item[spooky VHS tape]) > 0 && get_property("spookyVHSTapeMonster") == ""
            && to_int(get_property("momSeaMonkeeProgress")) < 33 && to_int(get_property("momSeaMonkeeProgress")) >= 20) {
            string conditional;
            if (highShiny()){
                switchFamiliar($familiar[sword of s words]);
                mood("itdrop");
            } else {
                use_familiar("itdrop");
                conditional += (gotPeriled($location[The Caliginous Abyss]) ? "" : if_equip($item[peridot of peril]));
            }
            if (!contains_text(get_property("banishedMonsters"), "school of many"))
                conditional += "monodent of the sea,";
            // A Peridot spent here frees its slot for the Sheriff props. The Monodent goes before the pistol, so it keeps a hand.
            tempEquipment("item drop,sea,-equip peridot","shark jumper,scale-mail underwear,black glass,"
                + conditional + freeKill($location[The Caliginous Abyss]) + bathysphere($item[toy cupid bow]));
            adv1($location[The Caliginous Abyss]);
        }

        // Club em next week monster follow-up
        if (total_turns_played() >= to_int(get_property("clubEmNextWeekMonsterTurn")) + 8
            && get_property("clubEmNextWeekMonster") != "") {
            if (my_location() != $location[mer-kin elementary school]
                && !(my_location() == $location[mer-kin library])) {
                use_familiar("itdrop");
                tempEquipment(pearlRes[ps]+",sea","legendary seal-clubbing club," + bathysphere($item[none]));
                adv1(pearlLoc[ps]);
            }
        }

        float hpTar;
        if (my_location() == $location[mer-kin colosseum]){
            hpTar = 1;
        } else if (my_location() == $location[mer-kin gymnasium]){
            hpTar = min(1, 800 / to_float(my_maxhp()));
        } else {
            hpTar = min(1, 570 / to_float(my_maxhp()));
        }
        string hpAutoRecovery = to_float(round(hpTar * 0.75 * 10000))/10000;
        string hpAutoRecoveryTarget = to_float(round(hpTar * 10000))/10000;
        set_property("hpAutoRecovery",       hpAutoRecovery);
        set_property("hpAutoRecoveryTarget", hpAutoRecoveryTarget);
        setMPRecovery();
    }

    void adv(location loc) {
        // Re-caps MP recovery at the meat on hand, unless a phase has set its own target since.
        if (get_property("mpAutoRecoveryTarget") == mpTargetSet)
            setMPRecovery();
        adv1(loc);
        post_adv();
    }

// ─── INITIALIZATION ───────────────────────────────────────────────────────────
    void initialization() {
        if (get_revision() < 29057)
            abort("Please update mafia to newer than 29057");
        if (my_path().id == 55 && in_hardcore())
            abort("UnderTheSea only supports softcore runs.");
        // A screech rundown that aborted mid-loop leaves this set, and a stuck
        // "true" reduces the whole CCS to cleanUp(); in-run zones need the
        // full consult.
        set_property("_utsPearlFarm", "false");
        // Likewise: a stuck re-aim flag screeches in every in-run fight.
        set_property("_utsScreechReaim", "false");
        set_property("_utsSpadeLasso", "false");

        if (lockFamiliar)
            print("-100fam: keeping " + my_familiar() + " out for the whole run; no familiar switches.", "blue");
        if (chosenFamiliar != $familiar[none] && !lockFamiliar){
            switchFamiliar($familiar[none]);
            int itdrop1 = numeric_modifier("item drop");
            switchFamiliar(chosenFamiliar);
            if (numeric_modifier("item drop") <= itdrop1){
                if (!user_confirm("Chosen familiar is not +item, would make some RNG worse. Continue?"))
                    abort();
            }
        }
        if (get_property("autoSatisfyWithNPCs") == "false")
            abort("set autoSatisfyWithNPCs = true, the script isn't going to work if it's false");

        iotmChecklist();
        skillChecklist();
        if (my_path().id == 55)
            pullChecklist();

        write_ccs(to_buffer("consult UnderTheSeaCCS.ash \n abort"), "temp");
        set_ccs("temp");
        set_property("battleAction", "custom combat script");

        if (get_property("questS01OldGuy") == "unstarted")
            visit_url("place.php?whichplace=sea_oldman&action=oldman_oldman");
        if (available_amount($item[black glass]) == 0 && item_amount($item[sand dollar]) > 13)
            blackGlass();

        // The key is a free pull, and the lounge needs it in inventory.
        if (item_amount($item[Clan VIP Lounge key]) == 0 && storage_amount($item[Clan VIP Lounge key]) > 0
            && !take_storage(1, $item[Clan VIP Lounge key]))
            print("Couldn't pull the Clan VIP Lounge key from storage.", "red");

        // The borrow counter only advances when the booth reports a grab, so it
        // can fall behind what is actually in inventory. Possession decides:
        // gating on the counter skips the retry for exactly the account that
        // holds a duplicate and is short a prop. A spent booth just declines.
        if (!sheriffOutfit() && item_amount($item[Clan VIP Lounge key]) > 0){
            int clan = get_clan_id( );
            try {
                visit_url("showclan.php?whichclan=90485&action=joinclan&confirm=on");
                foreach it in $items[sheriff pistol, sheriff moustache, sheriff badge]
                    if (available_amount(it) == 0 && loungeHas("photobooth.gif") && !cli_execute("photobooth item " + it))
                        print("Couldn't borrow the " + it + " from the photo booth.", "red");
            } finally {
                visit_url("showclan.php?whichclan="+clan+"&action=joinclan&confirm=on");
            }
        }
        // The props only buy three free kills, so a run without them is a run
        // three turns longer. Every site that would dress them checks for them.
        if (!sheriffOutfit())
            print("No Sheriff outfit -- either its props are not unlocked, or today's "
                + "three prop borrows are spent. Skipping the Assert your Authority "
                + "free kills; the run costs up to three more turns.", "blue");

        if (my_path().id == 55){
            if (get_property("questM05Toot") == "started") {
                council();
                visit_url("tutorial.php?action=toot");
                council();
            }

            // Use/open daily items
            foreach it in $items[letter from King Ralph XI, pork elf goodies sack,sushi-rolling mat, 2002 Mr. Store Catalog] {
                if (it == $item[2002 Mr. Store Catalog]
                    && get_property("_2002MrStoreCreditsCollected") == "true")
                    continue;
                if (item_amount(it) > 0)
                    use(it, item_amount(it));
            }

            if (have_item($item[wardrobe-o-matic]))
                use($item[wardrobe-o-matic]);

            if (have_item($item[SongBoom&trade; BoomBox]) && get_property("boomBoxSong") != "Total Eclipse of Your Meat")
                use($item[SongBoom&trade; BoomBox]);

            // Daily skills
            foreach sk in $skills[Aug. 24th: Waffle Day!, Summon Kokomo Resort Pass] {
                if (sk == $skill[Aug. 24th: Waffle Day!] && highShiny())
                    continue;
                if (have_skill(sk))
                    use_skill(sk);
            }
            if (my_class() == $class[pastamancer]){
                //Do not bind Lasagmbie, damage will screw up boss fights
                foreach sk in $skills[Bind Spice Ghost,Bind Vermincelli,Bind Angel Hair Wisp]{
                    if (have_skill(sk)){
                        use_skill(sk);
                        break;
                    }
                }
            }

            sourceEnhance();

            // Slot duplicate.edu now so the skill is in hand for the first
            // fat table the route kills (the golem recall, or sooner on
            // saberless kits), and claim the day's embers.
            sourceEducate();
            cargoPocket();
            garbageTote();
            censer();

            // One free saber upgrade per day. Choice 1386 is answered in
            // UnderTheSea_Choice.ash; we take the familiar weight option, since
            // the elemental resistance one only matters for farming unblemished
            // pearls and those are smuggled in via the codpiece.
            if (available_amount($item[Fourth of May Cosplay Saber]) > 0
                && get_property("_saberMod") == "0") {
                // mafia may auto-resolve the choice this visit redirects
                // into (choiceAdventure1386 steers it to option 4, the +10
                // familiar weight chip). Only answer a choice that is still
                // open, and only with an option the page actually offers --
                // otherwise leave via Maybe Later.
                step("initialization: saber daily upgrade (choice 1386)");
                set_property("choiceAdventure1386", "4");
                visit_url("main.php?action=may4");
                if (handling_choice() && last_choice() == 1386) {
                    if (available_choice_options() contains 4)
                        run_choice(4);
                    else
                        run_choice(5);
                }
            }

            // Autosell junk gems
            foreach it in $items[hamethyst, baconstone, porquoise, kokomo resort pass] {
                if (it == $item[porquoise] && have_item($item[portable pantogram]))
                    continue;
                autosell(item_amount(it), it);
            }

            // Other iotm related daily setup
            if (item_amount($item[tiny stillsuit]) > 0 && have_familiar($familiar[tickle-me emilio]) && familiar_equipped_equipment($familiar[tickle-me emilio]) != $item[tiny stillsuit]){
                if (switchFamiliar($familiar[tickle-me emilio]))
                    equip($item[tiny stillsuit]);
            }
            step("initialization: Mayam rings");
            if (get_property("_mayamSymbolsUsed") == "" && have_item($item[Mayam Calendar])) {
                if (!switchFamiliar($familiar[chest mimic]))
                    use_familiar("itdrop");
                cli_execute("mayam rings vessel yam cheese explosion;"
                    + " mayam rings fur lightning eyepatch yam;"
                    + " mayam rings eye meat yam clock");
            }
            if (get_property("leprecondoInstalled") == "0,0,0,0" && item_amount($item[Leprecondo]) > 0){
                if (highShiny())
                    leprecondo("10,11,12,24,4,5,6");
                else
                    leprecondo("22,24,12,11,10,4,5,6");
            }
            visit_url("campground.php?preaction=leaves");
            if (item_amount($item[S.I.T. Course Completion Certificate]) > 0 && get_property("_sitCourseCompleted") == "false")
                use($item[S.I.T. Course Completion Certificate]);
            if (get_property("_aprilBandInstruments") == "0" && available_amount($item[Apriling band helmet]) > 0){
                cli_execute("aprilband item tuba");
                if (highShiny()){
                    cli_execute("aprilband item quad tom");
                } else if (have_familiar($familiar[chest mimic])){
                    switchFamiliar($familiar[chest mimic]);
                    cli_execute("aprilband item piccolo; aprilband play piccolo; aprilband play piccolo; aprilband play piccolo");
                }
            }
            if (have_item($item[McHugeLarge duffel bag]))
                visit_url("inventory.php?action=skiduffel");
            if (get_property("_aprilShowerGlobsCollected") == "false" && have_item($item[April Shower Thoughts shield]))
                visit_url("inventory.php?action=shower");
            if (get_property("availableMrStore2002Credits") == "3") {
                if (highShiny()){
                    create(3, $item[Spooky VHS Tape]);
                } else {
                    foreach it in $items[pro skateboard, Spooky VHS Tape, Spooky VHS Tape] {
                        create(1, it);
                    }
                }
            }

            step("initialization: workshed");
            // Workshed activation
            if (get_property("_workshedItemUsed") == "false" && get_workshed() == $item[none]) {
                if (highShiny() && have_item($item[portable mayo clinic])){
                    use($item[portable mayo clinic]);
                    retrieve_item($item[Mayo Minder&trade;]);
                }
                if (available_amount($item[Asdon Martin keyfob (on ring)]) > 0)
                    use($item[Asdon Martin keyfob (on ring)]);
                else if (highShiny()){
                } else if (item_amount($item[portable Mayo Clinic]) > 0)
                    use($item[portable Mayo Clinic]);
                else if (item_amount($item[model train set]) == 1)
                    use($item[model train set]);
                else if (have_item($item[TakerSpace letter of Marque])) {
                    use($item[TakerSpace letter of Marque]);
                    if ((get_property("_takerSpaceSuppliesDelivered") == "false"
                        || get_property("takerSpaceGold") == "1")
                        && get_workshed() == $item[TakerSpace letter of Marque])
                        create(1, $item[anchor bomb]);
                }
            }

            secureFishy();
            step("initialization: storage pulls");
            // Storage pulls for sea gear
            foreach it in $items[mer-kin sneakmask, sea lasso, shark jumper,
                scale-mail underwear, Congressional Medal of Insanity,Flash Liquidizer Ultra Dousing Accessory] {
                if (available_amount(it) == 0 && !pulledToday(it)) {
                    if (it == $item[Flash Liquidizer Ultra Dousing Accessory] && (available_amount($item[closed-circuit pay phone]) == 0 || highShiny()))
                        continue;
                    if (it == $item[sea lasso] && (lowShiny() == true || (have_familiar($familiar[Sword of S Words]) && count_summons() >= 3)))
                        continue;
                    if (storage_amount(it) == 0){
                        if (it == $item[Congressional Medal of Insanity])
                            abort("Get yer own CMOI, ya filthy animal!");
                        buy_using_storage(it);
                    }
                    take_storage(1, it);
                }
            }
            step("initialization: seed cracking");
            if (get_property("ascensionSeed") == "0"){
                if (count(possible_ascension_seeds( )) == 0)
                    abort("Possible ascension seeds is 0, something has gone wrong");
                if (have_item($item[intriguing puzzle box])){
                    pullSequence($item[intriguing puzzle box]);
                    use($item[intriguing puzzle box]);
                } else {
                    foreach it in $items[ten-leaf clover, large box] {
                        if (available_amount(it) == 0 && !pulledToday(it)) {
                            pullSequence(it);
                        }
                    }
                }
                if (available_amount($item[large box]) > 0)
                    create($item[blessed large box]);
                if (available_amount($item[blessed large box]) > 0)
                    use($item[blessed large box]);
                int possibleSeeds = count(possible_ascension_seeds( ));
                if (possibleSeeds == 1 && get_property("dreadScroll7") == "0"){
                    string [string] seedProps = ascension_seed_properties();
                    foreach str in seedProps{
                        set_property(str, seedProps[str]);
                        if (str == "merkinCatalogChoices")
                            break;
                    }
                } else if (possibleSeeds > 1 && have_item($item[intriguing puzzle box]))
                    abort("Intriguing puzzle box handling has failed. Let FS know and randomly click around in puzzle box");
            }
        }
        // Asdon martin refuel with soda bread only after prism break
        if (get_workshed() == $item[Asdon Martin keyfob (on ring)] && !highShiny()
            && my_path().id == 0 && get_property("_missileLauncherUsed") == "false"
            && get_property("_utsMissileFailed") != "true"
            && get_fuel() < 100 && retrieve_item(17, $item[loaf of soda bread]))
            cli_execute("asdonmartin fuel 17 loaf of soda bread");
    }

// ─── Questing ─────────────────────────────────────────────────────────────
    void mineAnemone(){
        if (available_amount($item[mer-kin digpick]) == 0)
            abort("Mining for teflon ore needs a Mer-kin digpick, and there is none on hand or left to pull.");
        equip($item[mer-kin digpick]);
        equipSwimTrunks();
        use_familiar("itdrop");
        visit_url("mining.php?mine=3&which=" + solvedMineNum());
        if (my_hp() == 0)
            cli_execute("restore HP");
        if (item_amount($item[teflon ore]) > 0){
            if (have_effect($effect[beaten up]) > 0 && have_skill($skill[Tongue of the Walrus]))
                use_skill($skill[Tongue of the Walrus]);
            else if (have_effect($effect[beaten up]) > 0)
                cli_execute("rest");
        }
        post_adv();
    }

    // forceNC dresses the gear whose gym casts force a Skate Park noncombat.
    void gymnasium(boolean forceNC){
        use_familiar("combat");
        string conditional;
            if (forceNC && get_property("skateParkStatus") == "war"){
                if (available_amount($item[mchugelarge left ski]) > 0 && to_int(get_property("_mcHugeLargeAvalancheUses")) < 3)
                    conditional += "mchugelarge left ski,";
                else if (available_amount($item[jurassic parka]) > 0  && to_int(get_property("_spikolodonSpikeUses")) < 5){
                    conditional += "jurassic parka,";
                    modes = "parka spikolodon";
                }
            }
        conditional += baseball_equip();
        if (highShiny() && to_int(get_property("swordOfSWordsMonster")) == 763){
            if (item_amount($item[ink bladder]) == 0){
                mood("itdrop");
                switchFamiliar($familiar[sword of s words]);
            } else {
                conditional += inkBladderGetup();
                use_familiar("combat");
            }
        }
        tempEquipment("combat,sea", if_equip(divingHelmet()) + if_equip(tailpiece()) + delay() + freeKill(forceNC ? my_location() : $location[Mer-kin Gymnasium]) + bathysphere($item[none]) + conditional);
        mood("combat");
        if (get_property("noncombatForcerActive") == "true")
            abort("Sneak active while trying to adventure in gymnasium, get rid of it");
        // The CCS casts the forcers only while this reads true.
        set_property("_utsGymForceNC", to_string(forceNC));
        try {
            adv($location[Mer-kin Gymnasium]);
        } finally {
            set_property("_utsGymForceNC", "false");
        }
    }

    void skatePark() {
        visit_url("sea_skatepark.php");
        if (get_property("skateParkStatus") != "war")
            return;
        NCforce();
        item it;
        if (highShiny())
            it = $item[skate board];
        else
            it = $item[skate blade];
        if (get_property("noncombatForcerActive") != "true" && (parkaForceAvailable() || leftSkiAvailable()))
            gymnasium(true);
        else if (!parkaForceAvailable() && !leftSkiAvailable() && available_amount($item[allied radio backpack]) > 0
            && !cli_execute("alliedradio misc sniper"))
            print("The allied radio request didn't go through.", "red");
        if ((pulls_remaining( ) > reservedPulls() || it == $item[skate board]) && available_amount(it) == 0)
            pullSequence(it);
        if (get_property("noncombatForcerActive") == "true"){
            equipSwimTrunks();
            cli_execute("unequip peridot");
            if (item_amount(it) > 0)
                equip(it);
        } else {
            use_familiar("-combat");
            if (available_amount(it) > 0){
                equip($slot[weapon],it);
            }
            tempEquipment("-combat, sea, -weapon",bathysphere($item[toy cupid bow]));
            mood("-combat");
        }
        adv($location[The Skate Park]);
    }

    void recallCaliginous(){
        if (available_amount($item[black glass]) == 0) 
            buy($coinmaster[Big Brother], 1, $item[black glass]);
        use_familiar("-combat");
        // A Peridot spent here frees its slot for the Sheriff props.
        tempEquipment("item drop,sea","shark jumper,scale-mail underwear,black glass,"
            + (gotPeriled($location[The Caliginous Abyss]) ? "" : if_equip($item[peridot of peril])) + "monodent of the sea,"
            + bathysphere($item[none]) + freeKill($location[The Caliginous Abyss]));
        if (have_effect($effect[jelly combed]) == 0 && pullSequence($item[comb jelly])) 
            use($item[comb jelly]);
        adv($location[The Caliginous Abyss]);
    }

    boolean libraryReady(){
        // The library's clues (1, 6, 8) need 90 vocabulary; once all three are known, it doesn't.
        int vocab = item_amount($item[mer-kin wordquiz]) * 10 + to_int(get_property("merkinVocabularyMastery"));
        if (vocab < 90 && (get_property("dreadScroll1") == "0" || get_property("dreadScroll6") == "0" || get_property("dreadScroll8") == "0"))
            return false;
        if ((available_amount($item[mer-kin scholar mask]) > 0 || available_amount($item[mer-kin facecowl]) > 0) 
            && (available_amount($item[mer-kin scholar tailpiece]) > 0 || available_amount($item[mer-kin waistrope]) > 0))            
            return true;
        return false;
    }

    void finishCaliginous(){
        use_familiar("itdrop");
        string conditional;
        if (!contains_text(get_property("banishedMonsters"), "school of many"))
            conditional += "monodent of the sea,";
        tempEquipment("mys,sea","shark jumper,scale-mail underwear,black glass," + if_equip($item[Congressional Medal of Insanity])
            +bathysphere($item[none]) + if_equip($item[blood cubic zirconia]) + conditional);
        adv($location[The Caliginous Abyss]);
    }

    void getSandDollar(){
        if (item_amount($item[mer-kin thingpouch]) > 0) {
            use(item_amount($item[mer-kin thingpouch]), $item[mer-kin thingpouch]);
        } else if (item_amount($item[sand penny]) >= 100){
            buy($coinmaster[Wet Crap For Sale], 1, $item[water-logged pill]);
        } else if (storage_amount($item[damp old wallet]) > 0 && pullSequence($item[damp old wallet])) {
            use($item[damp old wallet]);
        } else {
            getLucky();
            tempEquipment("item drop, sea","");
            adv($location[The Mer-Kin Outpost]);
        }
    }

    void oldGuy(){
        while (item_amount($item[sand dollar]) < 50) {
            getSandDollar();
        }
        blackGlass();
        if (available_amount($item[damp old boot]) == 0 && get_property("questS01OldGuy") == "started") 
            buy($coinmaster[Big Brother], 1, $item[damp old boot]);
        visit_url("place.php?whichplace=sea_oldman&action=oldman_oldman"
            + "&preaction=pickreward&whichreward=6313");
    }

    void caliginous(string str){
        step("phase: Mom rescue (habitats / cyberzone)");
        int initialMomProgress = 24;
        if (available_amount($item[backup camera]) == 0)
            initialMomProgress += 4;
        if (!have_item($item[2002 Mr. Store Catalog]))
            initialMomProgress += 12;
        if (str == "cheap" || lockFamiliar){
            if (available_amount($item[black glass]) == 0) 
                buy($coinmaster[Big Brother], 1, $item[black glass]);
            use_familiar("itdrop");
            if (my_familiar() == $familiar[red-nosed snapper])
                cli_execute("snapper horror");
            while (highShiny() && to_int(get_property("momSeaMonkeeProgress")) < 40){
                if (get_property("lassoTrainingCount").to_int() >= 20 && get_property("seahorseName") == "")
                    return;
                if (doSword())
                    switchFamiliar($familiar[sword of s words]);
                else 
                    use_familiar("itdrop");
                if (have_effect($effect[jelly combed]) == 0 && pullSequence($item[comb jelly])) {
                    use($item[comb jelly]);
                }
                if (available_amount($item[sea leather]) > 0 && available_amount($item[sea cowboy hat]) == 0)
                    create($item[sea cowboy hat]);
                string conditional;
                if (!contains_text(get_property("banishedMonsters"), "school of many"))
                    conditional += "monodent of the sea,";
                if (to_int(get_property("lassoTrainingCount")) < 20 && available_amount($item[sea cowboy hat]) > 0)
                    conditional += "sea cowboy hat,";
                if (have_effect($effect[driving waterproofly]) == 0){
                    pullSequence($item[elf guard scuba tank]);
                    conditional += "elf guard scuba tank,";
                }
                tempEquipment("item drop,sea,-equip peridot", "shark jumper,scale-mail underwear,black glass," + conditional + bathysphere($item[toy cupid bow]));
                mood("itdrop");
                adv($location[The Caliginous Abyss]);
            }
        }
        if (to_int(get_property("momSeaMonkeeProgress")) < 24 && str == "cyberrealm" && !lockFamiliar){
            if (!contains_text(get_property("banishedPhyla"), "construct") && canUseFamiliar($familiar[patriotic eagle])) {
                if (get_property("madnessBakeryAvailable") == "false") {
                    visit_url("shop.php?whichshop=armory&action=talk");
                    run_choice(1);
                }
                while (!contains_text(get_property("banishedPhyla"), "construct")
                    && $location[madness bakery].turns_spent < 3) {
                    switchFamiliar($familiar[patriotic eagle]);
                    tempEquipment("item drop", "monodent of the sea");
                    adv($location[madness bakery]);
                }
            }
            while (get_property("_monsterHabitatsMonster") != "eye in the darkness" && get_property("_monsterHabitatsMonster") != "slithering thing" 
                && to_int(get_property("_monsterHabitatsRecalled")) < 3 && have_skill($skill[just the facts])) {
                recallCaliginous();
            }
            while (to_int(get_property("_monsterHabitatsFightsLeft")) > 0
                && to_int(get_property("_cyberFreeFights")) < 10
                && to_int(get_property("momSeaMonkeeProgress")) < 40) {
                if (canUseFamiliar($familiar[glover]))
                    switchFamiliar($familiar[glover]);
                tempEquipment("moxie", "shark jumper,scale-mail underwear,monodent of the sea");
                if (my_buffedstat($stat[moxie]) < 500)
                    abort("Need 500 moxie here to be safe");
                adv($location[Cyberzone 1]);
            }
            while (to_int(get_property("momSeaMonkeeProgress")) < initialMomProgress)
                finishCaliginous();
        }
    }

    void merkinLib(){
        string conditional;
        if (lowShiny() == true)
            conditional += if_equip($item[Congressional Medal of Insanity]);
        if (item_amount($item[mer-kin healscroll]) == 0 || (item_amount($item[Mer-kin worktea]) == 0 && get_property("dreadScroll7") == "0") || (item_amount($item[Mer-kin knucklebone]) == 0 && get_property("dreadScroll7") == "0") || (item_amount($item[Mer-kin killscroll]) == 0 && get_property("dreadScroll5") == "0"))
            conditional += if_equip($item[blood cubic zirconia]);
        if (!highShiny()){
            if (get_property("dreadScroll7") == "0")
                use_familiar("itdrop");
            else
                use_familiar("exp");
            if (to_int(get_property("_backUpUses")) < 11 && available_amount($item[backup camera]) > 0)
                conditional += "backup camera,";
            boolean saberForResearcher = (item_amount($item[mer-kin killscroll]) == 0 || item_amount($item[mer-kin healscroll]) == 0)
                && saberForcesFree() > 0 && available_amount($item[Fourth of May Cosplay Saber]) > 0;
            if (!saberForResearcher
                && (item_amount($item[mer-kin healscroll]) == 0 || ((item_amount($item[mer-kin killscroll]) == 0 || item_amount($item[mer-kin worktea]) == 0 || item_amount($item[mer-kin knucklebone]) == 0) && get_property("dreadScroll7") == "0")))
                conditional += "monodent of the sea,";
            else if (!saberForResearcher)
                conditional += delay();
            conditional += saberEquip($location[mer-kin library]);
            conditional += cloakeEquip($location[mer-kin library]);
        } else if (highShiny()){
            cli_execute("acquire waterlogged scroll of healing, sea gel");
            if (item_amount($item[mer-kin healscroll]) == 0 && YogHealingsNeeded[available_amount($item[mer-kin prayerbeads])] - YogHealingsOwned() > pulls_remaining( ) - reservedPulls()){
                use_familiar("itdrop");
            } else if (item_amount($item[ink bladder]) < 1){
                switchFamiliar($familiar[sword of s words]);
            } else {
                conditional += inkBladderGetup();
            }
        }

        string max;
        if (item_amount($item[mer-kin healscroll]) < 1 || doSword())
            max = "item drop,sea";
        else
            max = "modbonus drops items, sea";
        tempEquipment(max, "mer-kin scholar mask,mer-kin scholar tailpiece," + conditional);
        mood("itdrop");
        useMapIfAvailable();
        adv($location[mer-kin library]);
        if (get_property("spookyVHSTapeMonster") == "" && to_int(get_property("momSeaMonkeeProgress")) < 40 && to_int(get_property("momSeaMonkeeProgress")) >= 28)
            caliginous("cheap");
    }

    void getMissingCorralItems(){
        // The tame spends the cowbells, and the sea cow can stay banished after it.
        if (get_property("seahorseName") == "" && !doneWithSeaCow() && is_banished($monster[sea cow]))
            abort("The run still needs sea cow drops, but the sea cow is banished.");
        string conditional;
        use_familiar("itdrop");
        // Backup Fidoxene site for reruns that skip the outpost phase; the
        // free-pill guard inside makes repeat calls a no-op.
        if (NCForceEstimate() >= 4)
            pillKeeper("free familiar");
        // Lecture copies of the sea cow once the Force budget is spent;
        // internally gated, a no-op the rest of the time.
        professorFamiliar();
        if (!contains_text(get_property("banishedMonsters"),"Mer-kin rustler")
            || (doneWithCowboy() && !contains_text(get_property("banishedMonsters"),"sea cowboy"))
            || (doneWithSeaCow() && !contains_text(get_property("banishedMonsters"),"sea cow:")))
            conditional += if_equip(banishGear($location[The Coral Corral]));
        if (lowShiny())
            conditional += if_equip($item[Congressional Medal of Insanity]);
        if (!highShiny()){
            conditional += saberEquip($location[The Coral Corral]);
            conditional += cloakeEquip($location[The Coral Corral]);
            conditional += champagneEquip($location[The Coral Corral]);
        }
        if (get_property("lassoTrainingCount").to_int() < 20 && available_amount($item[sea lasso]) > 0 && available_amount($item[sea cowboy hat]) > 0 && available_amount($item[sea chaps]) > 0)
            conditional += "sea cowboy hat,sea chaps,";
        if (available_amount($item[Elf Guard SCUBA tank]) == 0 && have_effect($effect[driving waterproofly]) == 0)
            pullSequence($item[Elf Guard SCUBA tank]);
        item fam;
        if (!contains_text(get_property("crystalBallPredictions"),"seahorse"))
            fam = $item[miniature crystal ball];
        else {
            fam = $item[toy cupid bow];
        }
        tempEquipment("item drop,sea,-equip peridot of peril", if_equip($item[legendary seal-clubbing club]) + bathysphere(fam) + conditional);
        if (!doneWithSeaCow())
            set_property("choiceAdventure1589","1&victim=775");
        else if (!doneWithCowboy())
            set_property("choiceAdventure1589","1&victim=776");
        // Whichever victim we are hunting, its whole table is non-conditional,
        // so once the Force budget is out the ray forces the same result. The
        // CCS kill path fires it via Spit jurassic acid.
        if (forcesAfterHealer() <= 0)
            yellowRayPrep();

        // Unconditional: the itdrop buffs must go up on every pass, victim
        // set or not.
        mood("itdrop");
        // sea cow is 1 of 3 here and this loop runs until lasso, cowbell x3 and
        // leather x2 are all in hand, so it is the third-best use of a charge.
        mapMonster($location[The Coral Corral]);
        adv($location[The Coral Corral]);
        timeSpinnerRefight($location[The Coral Corral]);
        if (contains_text(get_property("baseballTeam"),"775") && baseballPlayers() == 9 && item_amount($item[sea cowbell]) <3)
            baseballD();
    }

    void monkeypaw(item it){
        if (available_amount($item[cursed monkey's paw]) == 0 || to_int(get_property("_monkeyPawWishesUsed")) == 5){
            while (available_amount(it) == 0){
                getMissingCorralItems();
            }
        } else
            cli_execute("monkeypaw item " + it);
    }

    // Shadow Rift fight gear. The Liquidizer grants the Douse Foe the CCS casts on a shadow slab.
    void shadowRiftGear() {
        string trainer = to_int(get_property("lassoTrainingCount")) < 20
            && get_property("uts_saveSeadentWave") != "true" && !spadeLassoPlanned()
            ? if_equip($item[sea cowboy hat]) + if_equip($item[sea chaps]) : "";
        tempEquipment("item drop", if_equip($item[Flash Liquidizer Ultra Dousing Accessory]) + "monodent of the sea," + trainer
            + if_equip($item[bat wings]) + if_equip($item[Everfull Dart Holster]) + riftFamiliarGear() + baseball_equip());
    }

    void shadowRift() {
        if (available_amount($item[closed-circuit pay phone]) == 0 || (get_property("_shadowAffinityToday") == "true" && have_effect($effect[shadow affinity]) == 0))
            return;
        // These fights run on adv1(), which skips post_adv().
        setMPRecovery();
        if (have_effect($effect[shadow waters]) == 0) {
            if (get_property("questRufus") == "unstarted")
                use($item[closed-circuit pay phone]);
            if (get_property("questRufus") == "started") {
                NCforce();
                adv1($location[Shadow Rift (The Misspelled Cemetary)]);
            }
            if (get_property("_seadentWaveUsed") == "false"
                && get_property("uts_saveSeadentWave") != "true" && !spadeLassoPlanned()
                && to_int(get_property("lassoTrainingCount")) < 20)
                use_skill($skill[Sea *dent: Summon a Wave]);
            use($item[closed-circuit pay phone]);
            shadowRiftGear();
            adv1($location[Shadow Rift (The Misspelled Cemetary)]);
        } else {
            if (to_int(get_property("encountersUntilSRChoice")) > 9
                && get_property("questRufus") == "unstarted"
                && item_amount($item[Closed-circuit pay phone]) > 0) {
                tempEquipment("item drop","Flash Liquidizer Ultra Dousing Accessory,monodent of the sea,"
                + if_equip($item[bat wings]) + baseball_equip() + if_equip($item[Everfull Dart Holster]));
                use($item[closed-circuit pay phone]);
            }
            if (get_property("questRufus") == "unstarted")
                use($item[closed-circuit pay phone]);
            if (have_effect($effect[shadow affinity]) > 0) {
                if (item_amount($item[sea lasso]) == 0) {
                    equip($item[really, really nice swimming trunks]);
                    equip($item[little bitty bathysphere]);
                    monkeypaw($item[sea lasso]);
                }
                if (!switchFamiliar($familiar[jill-of-all-trades]))
                    use_familiar("itdrop");
                
                shadowRiftGear();
                mood("itdrop");
                adv1($location[Shadow Rift (The Misspelled Cemetary)]);
                if (get_property("_seadentWaveUsed") == "false"
                    && get_property("uts_saveSeadentWave") != "true" && !spadeLassoPlanned()
                    && to_int(get_property("lassoTrainingCount")) < 20
                    && have_effect($effect[shadow affinity]) > 0) {
                    adv1($location[Shadow Rift (The Misspelled Cemetary)]);
                    use_skill($skill[Sea *dent: Summon a Wave]);
                }
                if (get_property("encountersUntilSRChoice") == "0")
                    adv1($location[Shadow Rift (The Misspelled Cemetary)]);
            }
        }
    }

// Other Utilities Part 2
    void curveballBurn(){
        if (!contains_text(get_property("_perilLocations"), "196") && available_amount($item[mer-kin digpick]) == 0){
            mood("spookyres");
            use_familiar("itdrop");
            codpiece("blood cubic zirconia, peridot of peril");
            tempEquipment("spooky res,sea", if_equip($item[The Eternity Codpiece]) + "monodent of the sea," + bathysphere($item[none]));
            adv1($location[Anemone Mine]);
        } else if (!contains_text(get_property("_perilLocations"), "195")){
            mood("hotres");
            use_familiar("itdrop");
            codpiece("blood cubic zirconia, peridot of peril");
            tempEquipment("hot res,sea", if_equip($item[The Eternity Codpiece]) + "monodent of the sea," + bathysphere($item[none]));
            adv1($location[the marinara trench]);
        } else if (!contains_text(get_property("_perilLocations"), "197")){
            mood("sleazeres");
            use_familiar("itdrop");
            codpiece("blood cubic zirconia, peridot of peril");
            tempEquipment("sleaze res,sea", if_equip($item[The Eternity Codpiece]) + "monodent of the sea," + bathysphere($item[none]));
            adv1($location[the dive bar]); 
        } else if (!contains_text(get_property("_perilLocations"), "196")){
            mood("spookyres");
            use_familiar("itdrop");
            codpiece("blood cubic zirconia, peridot of peril");
            tempEquipment("spooky res,sea", if_equip($item[The Eternity Codpiece]) + "monodent of the sea," + bathysphere($item[none]));
            adv1($location[Anemone Mine]);
        } else {
            tempEquipment("item drop","monodent of the sea");
            adv1($location[The Outskirts of Cobb's Knob]);
        }
        codpiece("none");
    }

    boolean summon(monster mon){
        if (available_amount($item[Combat lover's locket]) > 0 && haveLocketMonster[mon] && !contains_text(get_property("_locketMonstersFought"),to_int(mon)) && count_substring(get_property("_locketMonstersFought"),",") < 2) {
            cli_execute("reminisce " + mon);
        } else {
            if (available_amount($item[Combat lover's locket]) > 0)
                equip($slot[acc3], $item[Combat lover's locket]);
            if (get_property("_photocopyUsed") == "false" && have_item($item[Clan VIP Lounge key]) && (faxbot(mon) || faxbot(mon) || faxbot(mon))){
                use($item[photocopied monster]);
                run_combat();
            } else if ($familiar[chest mimic].experience > 200) {
                if (!contains_text(get_property("mimicEggMonsters"),to_int(mon)))
                    cli_execute("c2t_megg extract " + mon);
                if (item_amount($item[mimic egg]) == 0)
                    abort("mimice egg failed to extract. Rerun and if this happens again ping FS");
                cli_execute("c2t_megg fight " + mon);
                run_combat();
                // A Force cast during the egg fight can strand the session
                // in choice 1387 if nothing auto-resolved it.
                if (handling_choice() && last_choice() == 1387)
                    run_choice(3);
                
            } else if (item_amount($item[pocket wish]) > 0) {
                    tempEquipment("item drop",if_equip($item[legendary seal-clubbing club]) + if_equip($item[McHugeLarge left pole]));
                    cli_execute("genie monster " + mon);
                    run_combat();
            } else {
                return false;
            }
        }
        return true;
    }

    boolean MomNCyber(){
        if (have_familiar($familiar[patriotic eagle]) && have_item($item[server room key]) && have_skill($skill[Overclock(10)]) && have_skill($skill[Just the Facts]))
            return true;
        return false;
    }

    // Floods the Skeleton Store for the day from inside it. The wave takes the last zone visited.
    boolean floodSkeletonStore() {
        if (skeletonStoreFlooded())
            return true;
        if (!atSkeletonStore() || get_property("_seadentWaveUsed") != "false")
            return false;
        if (!equip($item[Monodent of the Sea]) || !use_skill(1, $skill[Sea *dent: Summon a Wave]))
            print("Couldn't cast Summon a Wave at the Skeleton Store.", "red");
        return skeletonStoreFlooded();
    }

    boolean lassoShadow(){
        if (have_item($item[monodent of the sea]) && available_amount($item[Closed-circuit pay phone]) > 0)
            return true;
        return false;
    }

    // The day's one prayerbead pull is free where a farming trip costs a turn,
    // so take it before any loop starts spending adventures. Kept separate from
    // farmPrayerbeads(): combatScrollHint() calls that purely to burn a turn,
    // and a version that could no-op would spin it forever.
    void pullPrayerbead(){
        if (available_amount($item[mer-kin prayerbeads]) < 3)
            pullSequence($item[mer-kin prayerbeads]);
    }

    void farmPrayerbeads(){
        if (get_property("_monkeyPawWishesUsed").to_int() < 5 && have_item($item[cursed monkey's paw]))
            cli_execute("monkeypaw wish mer-kin prayerbeads");
        else {
            use_familiar("-combat");
            string conditional;
            if (lowShiny() == true)
                conditional += if_equip($item[Congressional Medal of Insanity]);
            conditional += healerSaber();
            if (highShiny() && to_int(get_property("swordOfSWordsMonster")) == 763){
                if (item_amount($item[ink bladder]) < 3){
                    switchFamiliar($familiar[sword of s words]);
                } else {
                    conditional += inkBladderGetup();
                }
            }
            tempEquipment("-combat,sea", bathysphere($item[toy cupid bow]) + conditional);
            
            mood("-combat");
            adv($location[the mer-kin outpost]);
        }
    }

    void getCheatsheet(){
        put_closet(item_amount($item[mer-kin hallpass]),
            $item[mer-kin hallpass]);
        use_familiar("itdrop");
        string conditional;
        string conditionalMax;
        if (to_int(get_property("_backUpUses")) < 11 && available_amount($item[backup camera]) > 0)
            conditional += "backup camera,";
        else if (have_skill($skill[Double-Fisted Skull Smashing]))
            conditional += "monodent of the sea,";
        if (item_amount($item[mer-kin bunwig]) == 0
            && !have_equipped($item[mer-kin bunwig]))
            conditionalMax += ", hat drop";
        conditional += saberEquip($location[mer-kin elementary school]);
        conditional += cloakeEquip($location[mer-kin elementary school]);
        tempEquipment("item drop,sea" + conditionalMax, if_equip(divingHelmet()) + if_equip(tailpiece()) + if_equip($item[blood cubic zirconia]) + if_equip($item[legendary seal-clubbing club])
            + if_equip($item[M&ouml;bius ring]) + bathysphere($item[toy cupid bow]) + conditional);
        set_property("choiceAdventure1589","1&victim=852");
        if (get_property("merkinElementaryTeacherUnlock") == "false")
            mood("-combat");
        mood("itdrop");
        useMapIfAvailable();
        // Leftover Map charges force a monitor here (zoneTarget picks it while
        // the sheet grind is live); the refight buys a guaranteed monitor for
        // one turn straight after fighting one.
        mapMonster($location[mer-kin elementary school]);
        adv($location[mer-kin elementary school]);
        timeSpinnerRefight($location[mer-kin elementary school]);
        put_closet(item_amount($item[mer-kin hallpass]),
            $item[mer-kin hallpass]);
    }

    void combatScrollHint(){
        if (get_property("dreadScroll5") == "0"){
            while (item_amount($item[mer-kin killscroll]) == 0){
                if (item_amount($item[mer-kin thingpouch]) > 0)
                    use(item_amount($item[mer-kin thingpouch]), $item[mer-kin thingpouch]);
                else if (lowShiny() || pulls_remaining() <= reservedPulls()
                    || !pullSequence($item[mer-kin killscroll]))
                    farmPrayerbeads();
            }
        }
        if (get_property("dreadScroll2") == "0"){
            while (item_amount($item[mer-kin healscroll]) == 0){
                if (lowShiny() || pulls_remaining() <= reservedPulls()
                    || !pullSequence($item[mer-kin healscroll]))
                    farmPrayerbeads();
            }
        }
        if (get_property("dreadScroll5") == "0" || get_property("dreadScroll2") == "0"){
            gymnasium(false);
        }
    }

// Quest Handling Part 2
    void SWordLasso(){
        if (have_familiar($familiar[Sword of S Words]) && count_summons() >= 3 && to_float(get_property("swordOfSWordsMonster")) < 10
            && (!lockFamiliar || my_familiar() == $familiar[Sword of S Words]) && 
            available_amount($item[closed-circuit pay phone]) == 0){
            switchFamiliar($familiar[Sword of S Words]);
            tempEquipment("item drop", baseball_equip() + freeKill());
            mood("itdrop");
            cli_execute("recover hp");
            summon($monster[sea cowboy]);
        } 
    }

    void unlockGuild(){
        if (get_property("questG03Ego") == "unstarted" && item_amount($item[Closed-circuit pay phone]) > 0 && my_path().id == 55 && !highShiny()) {
            step("phase: guild unlock");
            if (get_property(questProp[ps]) != "finished") {
                // Moxie shortcut — tearaway pants skip the grind
                if (ps == $stat[moxie] && available_amount($item[tearaway pants]) > 0) {
                    equip($item[tearaway pants]);
                    visit_url("guild.php?place=challenge");
                } else {
                    if (get_property(questProp[ps]) == "unstarted")
                        visit_url("guild.php?place=challenge");
                    if (doSWord() == true)
                        switchFamiliar($familiar[Sword of S Words]);
                    else if (have_familiar($familiar[Artistic Goth Kid]))
                        switchFamiliar($familiar[Artistic Goth Kid]);
                    else if (have_familiar($familiar[red-nosed snapper]))
                        use_familiar("itdrop");
                    else
                        use_familiar("-combat");
                    if (my_familiar() == $familiar[red-nosed snapper])
                        cli_execute("snapper fish");
                    string conditional;
                    if (have_item($item[greatest american pants])){
                        if (item_amount($item[greatest american pants]) == 0)  
                            pullSequence($item[greatest american pants]);
                        if (item_amount($item[greatest american pants]) > 0)  
                            conditional += "greatest american pants,";
                    }
                    else if (available_amount($item[navel ring of navel gazing]) > 0)
                        conditional += "navel ring of navel gazing,";
                    else
                        conditional += if_equip($item[designer sweatpants]);
                    while (get_property(questProp[ps]) == "started") {
                        tempEquipment("item drop","monodent of the sea," + if_equip($item[M&ouml;bius ring]) + if_equip($item[everfull dart holster])
                            + if_equip($item[toy cupid bow]) + conditional + delay() + reflexGear());
                        mood("itdrop");
                        adv1(questLoc[ps]);
                    }
                    visit_url("guild.php?place=challenge");
                }
            }
            if (get_property("questG03Ego") == "unstarted") {
                visit_url("guild.php?place=ocg");
                visit_url("guild.php?place=ocg");
            }
        }
    }

    void flytrap(){
        step("phase: flytrap pellet (Sea Monkees start)");
        if (get_property("questS02Monkees") == "unstarted") {
            //SWord --> skeleton store for flytrap
            if (!highShiny() && have_familiar($familiar[sword of s words]) && available_amount($item[archaeologist's spade]) > 0){
                while (get_property("swordOfSWordsMonster") != "740"){
                    // -100fam: without the Sword out this loop would never end.
                    if (!switchFamiliar($familiar[sword of s words]))
                        break;
                    tempEquipment("modbonus drops items, sea", if_equip($item[peridot of peril]) + baseball_equip() + bathysphere($item[toy cupid bow]) + freeKill());
                    adv($location[An octopus's garden]);
                }
                while (my_location() != $location[the skeleton store] && item_amount($item[wriggling flytrap pellet]) == 0){
                    if (get_property("skeletonStoreAvailable") == false)
                        visit_url("shop.php?whichshop=meatsmith&action=talk");
                    adv($location[The skeleton store]);
                    while(to_int(get_property("_archSpadeDigs")) < 11 && item_amount($item[wriggling flytrap pellet]) == 0){
                        maximize("modbonus drops items, sea",false);
                        use($item[Archaeologist's Spade]);
                        if (my_location() != $location[the skeleton store])
                        break;
                    }
                }
                // Flooding while already here means spadeLasso()'s trip back trains too.
                if (spadeLassoPlanned() && atSkeletonStore() && !floodSkeletonStore())
                    print("The Skeleton Store didn't flood.", "red");
            }
            // Get citizen/RWB ray on neptune flytrap
            if (have_familiar($familiar[patriotic eagle]) && item_amount($item[wriggling flytrap pellet]) == 0){
                while (have_effect($effect[Citizen of a Zone]) == 0 && have_effect($effect[Everything Looks Red, White and Blue]) == 0) {
                    // -100fam: without the eagle out this loop would never end.
                    if (!switchFamiliar($familiar[patriotic eagle]))
                        break;
                    string conditional;
                    if (!gotPeriled($location[An octopus's garden]))
                        conditional += if_equip($item[peridot of peril]);
                    tempEquipment("modbonus drops items, sea", baseball_equip() + bathysphere($item[toy cupid bow]) + freeKill() + conditional);
                    adv($location[An octopus's garden]);
                }
            }
            while (item_amount($item[wriggling flytrap pellet]) == 0) {
                use_familiar("exp");
                string conditional;
                if (to_int(get_property("rwbMonsterCount")) <= 1 && !get_property("trackedMonsters").contains_text("Neptune flytrap"))
                    conditional += if_equip($item[McHugeLarge left pole]);
                else 
                    conditional += baseball_equip();

                if (to_int(get_property("rwbMonsterCount")) == 0 && !mapReady()){
                    print("Initiating banishes in Octopus Garden", "red");
                    if (highShiny())
                        conditional += "monodent of the sea,";
                }

                tempEquipment("modbonus drops items, sea", bathysphere($item[toy cupid bow]) + conditional + freeKill());
                if (to_int(get_property("rwbMonsterCount")) == 0)
                    mapMonster($location[An octopus's garden]);
                adv($location[An octopus's garden]);
                timeSpinnerRefight($location[An octopus's garden]);
            }
            if (item_amount($item[wriggling flytrap pellet]) > 0)
                use($item[wriggling flytrap pellet]);}
    }

    void fitzsimmons(){
        step("phase: Wreck of the Edgar Fitzsimmons (step 1)");
        while (get_property("questS02Monkees") == "step1") {
            if (NCForceEstimate() >= 4){
                if (get_property("noncombatForcerActive") != "true")
                    NCforce();
                tempEquipment("item drop,sea, -equip peridot of peril", bathysphere($item[none]) + if_equip($item[M&ouml;bius ring]));
            } else {
                use_familiar("-combat");
                tempEquipment("-combat,sea, -equip peridot of peril", "monodent of the sea," + if_equip($item[M&ouml;bius ring]) + bathysphere($item[toy cupid bow]));
                mood("-combat");
            }
            adv($location[The Wreck of the Edgar Fitzsimmons]);
        }
    }

    void grandpa(){
        step("phase: Grandpa unlock (step 4)");
        if (get_property("questS02Monkees") == "step4") {
            if (highShiny() && to_int(get_property("swordOfSWordsMonster")) != 763){
                switchFamiliar($familiar[Sword of S Words]);
                tempEquipment("item drop, sea","peridot of peril");
                adv1($location[the marinara trench]);
            }
            use_familiar("-combat");
            if (have_effect($effect[Colorfully Concealed]) == 0 && lowShiny() == false) {
                if (item_amount($item[mer-kin hidepaint]) > 0 || pullSequence($item[mer-kin hidepaint]))
                    use($item[mer-kin hidepaint]);
            }
            while (get_property("questS02Monkees") == "step4") {
                string conditional;
                if (doSWord() == true){
                    switchFamiliar($familiar[Sword of S Words]);
                    mood("itdrop");
                } else {
                    use_familiar("itdrop");
                }
                if (baseballPlayers() < 9 && available_amount($item[baseball diamond]) > 0) {
                    conditional += baseball_equip();
                } else if ((ps == $stat[mysticality] && !contains_text(get_property("trackedMonsters"), "giant squid"))
                        || (ps == $stat[moxie] && !contains_text(get_property("trackedMonsters"), "Mer-kin tippler"))) {
                    conditional += if_equip($item[McHugeLarge left pole]);
                }
                if (baseballPlayers() >= 9 && to_int(get_property("_baseballInnings")) <= 2)
                    baseballD();
                if (to_int(get_property("_bczSweatBulletsCasts")) < 9)
                    conditional += if_equip($item[blood cubic zirconia]);
                tempEquipment("item drop, sea, -100 combat","monodent of the sea," + delay()
                    + if_equip($item[M&ouml;bius ring]) + bathysphere($item[toy cupid bow]) + conditional);
                mood("-combat");
                adv(pearlLoc[ps]);
            }
        }
    }

    void golemRecall(){
        step("phase: golem recall (step 6)");
        if (get_property("questS02Monkees") == "step6" && get_property("_monsterHabitatsMonster") == "" && my_path().id == 55 && !highShiny() && have_skill($skill[just the facts])) {
            if (have_familiar($familiar[red-nosed snapper]))
                use_familiar("itdrop");
            else
                use_familiar("-combat");
            if (my_familiar() == $familiar[red-nosed snapper])
                cli_execute("snapper construct");
            tempEquipment("item drop",if_equip($item[legendary seal-clubbing club]) + if_equip($item[McHugeLarge left pole]) + bathysphere($item[toy cupid bow]));
            summon($monster[black crayon golem]);
        }
    }

    // Swaps the weapon for the Acorndion for one fight, unless that costs underwater breathing.
    // A failed banish dress stops the banish stage; a failed Refrain dress records why.
    void acornOutpostDress(string conditional, boolean banish) {
        string stage = banish ? "banish" : "Refrain";
        int mp = banish ? 8 : 11;
        boolean breathes = boolean_modifier("Adventure Underwater");
        if (my_mp() < mp && !restore_mp(mp))
            return;
        buffer worn = visit_url("inv_equip.php?pwd&which=2&action=equip&whichitem=" + to_int($item[legendary acorndion]) + "&ajax=1");
        if (!have_equipped($item[legendary acorndion]) && !cli_execute("refresh equip"))
            print("Equipment refresh failed after the Acorndion swap.", "red");
        if (!have_equipped($item[legendary acorndion])) {
            print("Could not equip the Acorndion for the Outpost " + stage + ".", "red");
            if (banish)
                set_property("_utsAcornBanished", get_property("_utsAcornBanished") + "stop,");
            else
                set_property("_utsAcornOutpost", "noequip");
            return;
        }
        if (breathes && !boolean_modifier("Adventure Underwater")) {
            print("The Acorndion cost underwater breathing; skipping the Outpost " + stage + ".", "red");
            if (banish)
                set_property("_utsAcornBanished", get_property("_utsAcornBanished") + "stop,");
            else
                set_property("_utsAcornOutpost", "noair");
            tempEquipment("item drop,sea", bathysphere($item[toy cupid bow]) + conditional + freeKill());
            return;
        }
        // Taking off the Monodent can lower max MP.
        if (my_maxmp() < mp || (my_mp() < mp && !restore_mp(mp))) {
            print("Not enough MP in the Acorndion for the Outpost " + stage + ".", "red");
            if (banish)
                set_property("_utsAcornBanished", get_property("_utsAcornBanished") + "stop,");
            else
                set_property("_utsAcornOutpost", "lowmp");
            tempEquipment("item drop,sea", bathysphere($item[toy cupid bow]) + conditional + freeKill());
            return;
        }
        set_property(banish ? "_utsAcornBanishDress" : "_utsAcornOutpost", "dressed");
        step("Outpost: Acorndion on for the " + stage);
    }

    // Smiths the lasso trainer pieces from Outpost sea leather while training is short.
    void outpostTrainerSmith() {
        if (my_path().id != 55 || highShiny() || to_int(get_property("lassoTrainingCount")) >= 20)
            return;
        if (available_amount($item[sea chaps]) == 0 && tailpiece() == $item[none]
            && item_amount($item[sea leather]) > 0 && !create(1, $item[sea chaps]))
            print("Could not smith the sea chaps.", "red");
        if (available_amount($item[sea cowboy hat]) == 0 && item_amount($item[sea leather]) > 0
            && !create(1, $item[sea cowboy hat]))
            print("Could not smith the sea cowboy hat.", "red");
    }

    void unholyDiver(string str){
        step("phase: rusty rivets");
        while (!diverPartsComplete() && to_slot(divingHelmet()) != $slot[hat]) {
            if (baseballPlayers() >= 9 && contains_text(get_property("baseballTeam"),"745"))
                baseballD();
            switch (str) {
                case "summon":
                    if (count_summons() > 0){
                        if (have_effect($effect[shadow waters]) == 0){
                            shadowRift();
                        }

                        int diverTries;
                        while (!diverPartsComplete() && diverTries < 4) {
                            diverTries += 1;
                            if (diverForceReady() || item_amount($item[rusty rivet]) < 4){
                                if (!switchFamiliar($familiar[chest mimic]))
                                    use_familiar("itdrop");
                            } else {
                                if (!switchFamiliar($familiar[jill-of-all-trades]))
                                    use_familiar("itdrop");
                            }
                            tempEquipment("item drop", diverSaber() + if_equip($item[blood cubic zirconia]) + if_equip($item[baseball diamond]) + if_equip($item[toy cupid bow]));
                            if (!diverForceReady()){
                                mood("superitdrop");
                                yellowRayPrep();
                            }
                            if (item_amount($item[mimic egg]) > 0
                                && contains_text(get_property("mimicEggMonsters"), "745")){
                                cli_execute("c2t_megg fight unholy diver");
                                run_combat();
                                if (handling_choice() && last_choice() == 1387)
                                    run_choice(3);
                            } else if (timeSpinnerFight($monster[unholy diver])) {
                            } else if (count_summons() >= 1) {
                                if (summon($monster[unholy diver]))
                                    run_combat();
                                else
                                    break;
                            } else {
                                break;
                            }
                            if (baseballPlayers() >= 9 && contains_text(get_property("baseballTeam"),"745"))
                                baseballD();
                        }
                        if (baseballPlayers() >= 9 && contains_text(get_property("baseballTeam"),"745"))
                            baseballD();
                        while (item_amount($item[rusty rivet]) > 5 && item_amount($item[rusty rivet]) < 8 && get_property("_monkeyPawWishesUsed").to_int() < 5 && have_item($item[cursed monkey's paw]))
                            cli_execute("monkeypaw wish rusty rivet");
                    }
                    if (diverPartsComplete() || to_slot(divingHelmet()) == $slot[hat])
                        break;
                case "direct":
                    //Resource saving, the basic adventure in the wreck until you get enough rivets
                    if (diverPartsComplete() || to_slot(divingHelmet()) == $slot[hat])
                        break;
                    // Every free diver source runs above this, so no adventures
                    // here means nothing is left to spend on the hunt.
                    if (my_adventures() < 1)
                        abort("Out of adventures with the diving helmet chain short: "
                            + available_amount($item[rusty broken diving helmet]) + " broken helmet, "
                            + item_amount($item[rusty porthole]) + " porthole, "
                            + item_amount($item[rusty rivet]) + "/8 rivets, "
                            + available_amount($item[bubblin' stone]) + " bubblin' stone.");
                    string conditional;
                    if (total_turns_played( ) >= to_int(get_property("_lastFitzsimmonsHatch")) + 20){
                        use_familiar("-combat");
                        tempEquipment("-combat,sea, -equip peridot of peril", bathysphere($item[toy cupid bow]));
                        mood("-combat");
                        if (NCForceEstimate() > 4)
                            NCforce();
                        adv($location[The Wreck of the Edgar Fitzsimmons]);
                    } else if (total_turns_played( ) < to_int(get_property("_lastFitzsimmonsHatch")) + 20){
                        use_familiar("itdrop");
                        if (!highShiny()){
                            if ((get_property("_monsterHabitatsMonster") == "eye in the darkness" || get_property("_monsterHabitatsMonster") == "slithering thing") && get_property("_monsterHabitatsFightsLeft") > 0)
                                conditional += "shark jumper,scale-mail underwear,";
                            if (!gotPeriled($location[The Wreck of the Edgar Fitzsimmons]))
                                conditional += if_equip($item[peridot of peril]);
                            if (banishGear($location[The Wreck of the Edgar Fitzsimmons]) == $item[spring shoes] && available_amount($item[spring shoes]) > 0){
                                conditional += "spring shoes,";
                            } else if (get_property("heartstoneBanishUnlocked") == "true")
                                conditional += if_equip($item[heartstone]);
                            conditional += saberEquip($location[The Wreck of the Edgar Fitzsimmons]);
                            conditional += cloakeEquip($location[The Wreck of the Edgar Fitzsimmons]);
                            conditional += champagneEquip($location[The Wreck of the Edgar Fitzsimmons]);
                            conditional += gloveEquip($location[The Wreck of the Edgar Fitzsimmons]);
                            tempEquipment("item drop,sea","monodent of the sea," + conditional + bathysphere($item[toy cupid bow]));
                            mood("itdrop");
                            mapMonster($location[The Wreck of the Edgar Fitzsimmons]);
                        } else if (highShiny()){
                            if (!gotPeriled($location[The Wreck of the Edgar Fitzsimmons]))
                                conditional += if_equip($item[peridot of peril]);
                            if (get_property("_epicMcTwistUsed") == "false"){
                                pullSequence($item[pro skateboard]);
                                conditional += if_equip($item[pro skateboard]);
                            }
                            if (have_effect($effect[everything looks yellow]) == 0 && item_amount($item[pulled yellow taffy]) == 0){
                                pullSequence($item[pulled yellow taffy]);
                            } else {
                                mood("itdrop");
                            }
                            tempEquipment("item drop,sea", conditional + bathysphere($item[toy cupid bow]));
                        }
                        adv($location[The Wreck of the Edgar Fitzsimmons]);
                    }
                    break;
            }
        }
        if (to_slot(divingHelmet()) != $slot[hat]
            && !retrieve_item($item[aerated diving helmet]))
            abort("Could not build an aerated diving helmet: "
                + available_amount($item[rusty broken diving helmet]) + " broken helmet, "
                + item_amount($item[rusty porthole]) + " porthole, "
                + item_amount($item[rusty rivet]) + "/8 rivets, "
                + available_amount($item[rusty diving helmet]) + " rusty diving helmet, "
                + available_amount($item[bubblin' stone]) + " bubblin' stone, "
                + my_adventures() + " adventures left.");
    }

    void outpost(){
        step("phase: Mer-kin Outpost (stashbox / lockkey)");
        if (NCForceEstimate() >= 5 && have_effect($effect[driving waterproofly]) > 0)
            pillKeeper("free familiar");
        while ((item_amount($item[Mer-kin stashbox]) == 0  && get_property("corralUnlocked") == "false") || 
            contains_text("step6,step7,step8",get_property("questS02Monkees"))){
            if ($location[The Mer-Kin Outpost].turns_spent < 5)
                set_property("stashboxChecked", "0");
            if (my_path().id == 55){
                //Waste baseball if you don't have steely eyed squint and not a lot of NCforces since you may need to save the pull for a pearl necklace
                if (!have_skill($skill[Steely-Eyed Squint]) && NCForceEstimate() < 4 && contains_text(get_property("baseballTeam"),"773") && baseballPlayers() == 9)
                    baseballD();
                
                //If you can't do caliginous abyss in cyberrealm, then BoFa them into outpost
                while (!MomNCyber() && lassoShadow() && to_int(get_property("_monsterHabitatsRecalled")) == 2 
                    && get_property("_monsterHabitatsFightsLeft") == "0" && to_int(get_property("momSeaMonkeeProgress")) < 40
                    && contains_text("step9,step10,step11,step12",get_property("questS02Monkees"))){
                    if (available_amount($item[black glass]) == 0)
                        oldGuy();
                    if (available_amount($item[Elf Guard SCUBA tank]) == 0)
                        pullSequence($item[Elf Guard SCUBA tank]);
                    recallCaliginous();
                }
            }
            if (highShiny()){
                if (!diverPartsComplete() && to_slot(divingHelmet()) != $slot[hat])
                    unholyDiver("direct");
                string conditional;
                if (item_amount($item[pristine fish scale]) < 6 && ($location[The Mer-Kin Outpost].turns_spent < 26 || get_property("merkinLockkeyMonster") != "")){
                    use_familiar("itdrop");
                    if (!get_property("legendaryAcornsPlanted").contains_text("The Mer-Kin Outpost:SEA_COWS")){
                        switchFamiliar($familiar[sword of s words]);
                        conditional += "legendary acorndion,";
                    } else
                        conditional += "monodent of the sea,";
                } else if (item_amount($item[pristine fish scale]) >= 6 && !get_property("banishedPhyla").contains_text("mer-kin")){
                    switchFamiliar($familiar[patriotic eagle]);
                    if (item_amount($item[ink bladder]) == 0)
                        conditional += "peridot of peril,";
                } else if (seaCowNeeded() && ($location[The Mer-Kin Outpost].turns_spent < 26 || get_property("merkinLockkeyMonster") != "" || get_property("banishedPhyla").contains_text("mer-kin"))){
                    use_familiar("itdrop");
                } else {
                    if (item_amount($item[ink bladder]) < 1 || ($location[The Mer-Kin Outpost].turns_spent >= 24 && get_property("merkinLockkeyMonster") == "")){
                        switchFamiliar($familiar[sword of s words]);
                    } else {
                        conditional += inkBladderGetup();
                    }
                }
                if (!get_property("banishedMonsters").contains_text("sea cow") && item_amount($item[sea cowbell]) >= 3)
                    conditional += "spring shoes,";
                mood("itdrop");
                mood("-combat");
                tempEquipment("item drop, sea",conditional + delay() + bathysphere($item[toy cupid bow]));
            } else {
                // Dressed for the Refrain only in the iteration that equipped the Acorndion.
                if (get_property("_utsAcornOutpost") == "dressed")
                    set_property("_utsAcornOutpost", "");
                if (get_property("_utsAcornBanishDress") != "")
                    set_property("_utsAcornBanishDress", "");
                outpostTrainerSmith();
                if (contains_text(get_property("stashboxChecked"), "1")
                    && contains_text(get_property("stashboxChecked"), "2")
                    && contains_text(get_property("stashboxChecked"), "3"))
                    abort("All stashbox locations checked but no stashbox — something went wrong");
                
                // Familiar choice
                if (get_property("_monsterHabitatsFightsLeft") == "1" && to_int(get_property("_monsterHabitatsRecalled")) == 2 && canUseFamiliar($familiar[patriotic eagle]))
                    switchFamiliar($familiar[patriotic eagle]);
                else if (doSWord() == true && $location[The Mer-Kin Outpost].turns_spent < 26 && 
                    (get_property("_monsterHabitatsFightsLeft") == "0" || available_amount($item[crayon shavings]) >= 9)){
                    switchFamiliar($familiar[Sword of S Words]);
                    mood("itdrop");
                } else if ((highShiny() || lowShiny() || available_amount($item[closed-circuit pay phone]) == 0) && item_amount($item[pristine fish scale]) < 6)
                    use_familiar("itdrop");
                else
                    use_familiar("-combat");

                // Conditional gear
                string conditional;
                if (get_property("_monsterHabitatsFightsLeft") == "1" && have_effect($effect[Everything Looks Purple]) == 0
                    && to_int(get_property("_monsterHabitatsRecalled")) == 2 && available_amount($item[roman candelabra]) > 0)
                    conditional += "roman candelabra,";
                else 
                    conditional += baseball_equip();
                if (my_path().id == 0 && to_int(get_property("lassoTrainingCount")) < 20)
                    conditional += "sea cowboy hat,sea chaps,";

                if (get_property("lastCopyableMonster") == "Black Crayon Golem" && to_int(get_property("_backUpUses")) < 7 && available_amount($item[backup camera]) > 0
                    && ($location[The Mer-Kin Outpost].turns_spent < 26 || get_property("merkinLockkeyMonster") != ""))
                    conditional += "backup camera,";
                else if (to_int(get_property("_bczSweatBulletsCasts")) < 9 && !highShiny())
                    conditional += if_equip($item[blood cubic zirconia]);
                else if (lowShiny())
                    conditional += if_equip($item[Congressional Medal of Insanity]);

                if ((get_property("_monsterHabitatsMonster") == "eye in the darkness" || get_property("_monsterHabitatsMonster") == "slithering thing") && get_property("_monsterHabitatsFightsLeft") > 0)
                    conditional += "shark jumper,scale-mail underwear,";
                if ((highShiny() || available_amount($item[closed-circuit pay phone]) == 0 || lowShiny()) && item_amount($item[pristine fish scale]) < 6)
                    mood("itdrop");
                if (my_familiar() != $familiar[Sword of S Words])
                    conditional += "monodent of the sea,";
                if (get_property("merkinLockkeyMonster") != "") {
                    mood("-combat");
                    tempEquipment("-combat,sea", bathysphere($item[none]) + conditional + delay());
                } else {
                    // The trainer's chaps share the pants slot with scale-mail underwear.
                    if (outpostLassoTraining() && !contains_text(conditional, "scale-mail underwear"))
                        conditional += "sea cowboy hat,sea chaps,";
                    tempEquipment("item drop,sea", bathysphere($item[toy cupid bow]) + conditional + freeKill());
                    if (!contains_text(conditional, "roman candelabra") && !contains_text(conditional, "backup camera")) {
                        if (acornOutpostWanted())
                            acornOutpostDress(conditional, false);
                        else if (acornBanishWanted())
                            acornOutpostDress(conditional, true);
                    }
                } 
            }
            adv($location[The Mer-Kin Outpost]);
            if (item_amount($item[Grandma's Note]) > 0
                && item_amount($item[Grandma's Fuchsia Yarn]) > 0
                && item_amount($item[Grandma's Chartreuse Yarn]) > 0){
                use_familiar("itdrop");
                equip($item[really, really nice swimming trunks]);
                cli_execute("grandpa note");
            }
        }
        refresh_status();
    }

    void corral(string str){
        if (get_property("corralUnlocked") != "true")
            abort("corral not unlocked");
        while (str == "drop" && get_property("_epicMcTwistUsed") == "false"){
            step("phase: McTwist corral");
            string conditional;
            if (have_effect($effect[shadow waters]) == 0 && lowShiny() == false)
                shadowRift();
            use_familiar("itdrop");
            if (my_familiar() == $familiar[red-nosed snapper])
                cli_execute("snapper mer-kin");
            cli_execute("unequip peridot of peril");
            codpiece("blood cubic zirconia, heartstone");
            if (get_property("_steelyEyedSquintUsed") == false)
                mood("superitdrop");
            if (available_amount($item[pro skateboard]) == 0)
                pullSequence($item[pro skateboard]);
            if (to_int(get_property("_backUpUses")) < 11 && available_amount($item[backup camera]) > 0 
            && (get_property("lastCopyableMonster") == "eye in the darkness" || get_property("lastCopyableMonster") == "slithering thing")){
                conditional += "backup camera,";
                tempEquipment("item drop, sea, -equip peridot of peril", "shark jumper,scale-mail underwear," + if_equip(divingHelmet())
                    + "pro skateboard," + if_equip($item[The Eternity Codpiece]) + "backup camera");
            } else {
                if (have_skill($skill[steely-eyed squint]) && have_item($item[cursed monkey's paw]))
                    pullSequence($item[software glitch]);
                tempEquipment("item drop, sea, -equip peridot of peril, equip monodent of the sea", if_equip(divingHelmet()) + "pro skateboard," + if_equip($item[The Eternity Codpiece]));
            }
            mood("itdrop");
            adv($location[The Coral Corral]);
        }
        if (str == "drop" && item_amount($item[sea lasso]) < 5 && to_int(get_property("lassoTrainingCount")) < 20){
            while (!have_item($item[cursed monkey's paw]) && item_amount($item[sea lasso]) < 6){
                getMissingCorralItems();
            }
            codpiece("none");
        }
        if (str == "collect" || str == "drop"){
            step("phase: collect sea leathers");
            if (available_amount($item[sea chaps]) == 0 && tailpiece() == $item[none]) {
                while (item_amount($item[sea leather]) < 1){
                    getMissingCorralItems();
                }
                create($item[sea chaps]);
            }
            if (available_amount($item[sea cowboy hat]) == 0) {
                while (item_amount($item[sea leather]) < 1){
                    getMissingCorralItems();
                }
                create($item[sea cowboy hat]);
            }
            while (get_property("lassoTrainingCount").to_int() < 20 && !doneWithCowboy() && highShiny()){
                getMissingCorralItems();
            }
        }
    }

    void shadowTeflon(){
        step("phase: shadow rift prep");
        if (my_path().id == 55 && !highShiny()){
            if (to_int(get_property("encountersUntilSRChoice")) > 9
                && get_property("questRufus") == "unstarted"
                && item_amount($item[Closed-circuit pay phone]) > 0) {
                if (!retrieve_item($item[oversized sparkler]))
                    print("No oversized sparkler; continuing without one.", "gray");
                if (item_amount($item[lump of loyal latite]) > 0)
                    use($item[lump of loyal latite]);
                tempEquipment("item drop", "Flash Liquidizer Ultra Dousing Accessory,monodent of the sea,"
                    + if_equip($item[bat wings]) + if_equip($item[Everfull Dart Holster]) + if_equip($item[toy cupid bow]));
                mood("itdrop");
                if (!highShiny() && available_amount($item[closed-circuit pay phone]) > 0)
                    use($item[closed-circuit pay phone]);
            }

            if (get_property("_curveballFightsLeft").to_int() > 0 && get_property("_curveballMonster") == "some fish" && item_amount($item[mer-kin digpick]) == 0){
                curveballBurn();
            }
            while (get_property("_curveballFightsLeft").to_int() > 0 && get_property("_curveballMonster") == "some fish" && !have_item($item[platinum yendorian express card])){
                curveballBurn();
            }
        }

        step("phase: teflon ore");
        if (item_amount($item[teflon ore]) == 0 && tailpiece() == $item[none]) {
            if (available_amount($item[mer-kin digpick]) == 0 && lowShiny() == false
                && pulls_remaining() > reservedPulls()){
                pullSequence($item[mer-kin digpick]);
            } else if (available_amount($item[mer-kin digpick]) == 0){
                mood("itdrop");
                tempEquipment("item drop,sea", if_equip($item[peridot of peril]) + bathysphere($item[none]));
                if (numeric_modifier($modifier[item drop]) > 250){
                    adv($location[anemone mine]);
                } else if (available_amount($item[bat wings]) > 0){
                    equip($item[bat wings]);
                    adv($location[anemone mine]);
                } 
                if (available_amount($item[mer-kin digpick]) == 0) {
                    pullSequence($item[mer-kin digpick]);
                }
            }
            while (to_int(get_property("_unaccompaniedMinerUsed")) < 5
                && have_skill($skill[Unaccompanied Miner])
                && item_amount($item[teflon ore]) == 0)
                mineAnemone();
            if (item_amount($item[teflon ore]) == 0 && !highShiny()
                && (item_amount($item[lodestone]) > 0 || pullSequence($item[lodestone])))
                use($item[lodestone]);
        }

        if (my_path().id == 55){
            // ── Platinum Yendorian Express Card ───────────────────────────────────────
            if (get_property("expressCardUsed") == "false" && have_item($item[platinum yendorian express card]) && !highShiny()) {
                if (storage_amount($item[Platinum Yendorian Express Card]) > 0
                    && item_amount($item[Platinum Yendorian Express Card]) == 0)
                    take_storage(1, $item[Platinum Yendorian Express Card]);
                use($item[Platinum Yendorian Express Card]);
            }

            // ── Lasso training via shadow rift ────────────────────────────────────────
            step("phase: lasso training");
            // With uts_saveSeadentWave the Rift stays dry and backupLasso() does the training.
            while (to_int(get_property("lassoTrainingCount")) < 20 && !highShiny() && !spadeLassoPlanned() && (have_effect($effect[shadow affinity]) > 0 || get_property("_shadowAffinityToday") == "false") && available_amount($item[closed-circuit pay phone]) > 0
                && get_property("uts_saveSeadentWave") != "true")
                shadowRift();

            // A run that wears the crystal ball in the Corral keeps 4 Shadow Affinity for dodges.
            int keepAffinity = corralWearsBall() ? 4 : 0;
            if (!highShiny() && available_amount($item[closed-circuit pay phone]) > 0){
                while (have_effect($effect[shadow affinity]) > keepAffinity || get_property("_shadowAffinityToday") == "false")
                    shadowRift();
            }

            // ── Teflon ore second attempt (post-lodestone) ────────────────────────────
            if (item_amount($item[teflon ore]) == 0 && tailpiece() == $item[none]) {
                while (have_effect($effect[Loded]) > 0
                    && item_amount($item[teflon ore]) == 0)
                    mineAnemone();
                if (item_amount($item[teflon ore]) == 0) {
                    print("Failed to acquire teflon ore — can pull mining dynamite"
                        + " for one more try", "red");
                    while (item_amount($item[teflon ore]) == 0)
                        mineAnemone();
                }
            }
        }
    }

    // Trains the lasso on the spade's free skeletons in a flooded Skeleton Store. What's left goes to backupLasso().
    void spadeLasso() {
        location store = $location[The Skeleton Store];
        item [int] trainer = {0: $item[sea cowboy hat], 1: $item[sea chaps], 2: $item[Monodent of the Sea]};
        if (!spadeLassoPlanned())
            return;
        foreach i, it in trainer {
            if (available_amount(it) == 0 || !can_equip(it)) {
                print("No spade lasso training without the " + it + ".", "red");
                return;
            }
        }
        step("phase: lasso training (spade)");
        if (get_property("skeletonStoreAvailable") != "true")
            visit_url("shop.php?whichshop=meatsmith&action=talk");
        int untrained;
        try {
            while (spadeLassoPlanned()) {
                if (item_amount($item[sea lasso]) == 0) {
                    equipSwimTrunks();
                    if (bathysphere($item[none]) != "" && !equip($item[little bitty bathysphere]))
                        print("Couldn't equip the little bitty bathysphere.", "red");
                    monkeypaw($item[sea lasso]);
                    if (item_amount($item[sea lasso]) == 0) {
                        print("No sea lasso for the spade's skeletons.", "red");
                        return;
                    }
                }
                // The Monodent feeds a turn of Fishy to each flooded fight, so a free one stays free.
                foreach i, it in trainer {
                    if (!have_equipped(it)) {
                        use_familiar("exp");
                        tempEquipment("mp regen", "monodent of the sea,sea cowboy hat,sea chaps,");
                        break;
                    }
                }
                int trained = to_int(get_property("lassoTrainingCount"));
                set_property("_utsSpadeLasso", "true");
                if (!atSkeletonStore()) {
                    // The first visit is a free noncombat. A later one is a turn, and trains only if flooded.
                    boolean visited = can_adventure(store) && adv1(store);
                    if (!atSkeletonStore()) {
                        print("Couldn't visit the Skeleton Store.", "red");
                        return;
                    }
                    if (!floodSkeletonStore()) {
                        print("The Skeleton Store didn't flood, so the spade can't train the lasso.", "red");
                        return;
                    }
                } else if (!floodSkeletonStore()) {
                    print("The Skeleton Store didn't flood, so the spade can't train the lasso.", "red");
                    return;
                } else {
                    int digs = to_int(get_property("_archSpadeDigs"));
                    if (!use($item[Archaeologist's Spade]) || to_int(get_property("_archSpadeDigs")) == digs) {
                        print("The spade didn't dig up a skeleton.", "red");
                        return;
                    }
                    if (to_int(get_property("lassoTrainingCount")) > trained)
                        untrained = 0;
                    else
                        untrained += 1;
                    if (untrained >= 2) {
                        set_property("_utsSpadeLassoFailed", "true");
                        print("Two digs in the flooded Skeleton Store didn't train the lasso.", "red");
                    }
                }
                set_property("_utsSpadeLasso", "false");
            }
        } finally {
            set_property("_utsSpadeLasso", "false");
        }
    }

    void backupLasso() {
        // ── Lasso training backup ─────────────────────────────────────────────────
        while (to_int(get_property("lassoTrainingCount")) < 20) {
            if (available_amount($item[closed-circuit pay phone]) > 0 && get_property("uts_saveSeadentWave") != "true"
                && get_property("uts_spadeLasso") != "true")
                print("Lasso training didn't finish via shadow rift", "red");
            // Re-drives a lapsed Waterproofly before the breathing check.
            if (have_effect($effect[Driving Waterproofly]) == 0
                && get_workshed() == $item[Asdon Martin keyfob (on ring)] && get_fuel() >= 37
                && !cli_execute("asdonmartin drive Waterproofly"))
                print("Could not drive Waterproofly before lasso training.", "red");
            if (!breathesWithTrainer() && !pulledToday($item[Elf Guard SCUBA tank])
                && !pullSequence($item[Elf Guard SCUBA tank]))
                print("No underwater breathing outside the hat and pants slots, and no Elf Guard SCUBA tank pull.", "red");
            if (item_amount($item[sea lasso]) == 0){
                equip($item[really, really nice swimming trunks]);
                equip($item[little bitty bathysphere]);
                monkeypaw($item[sea lasso]);
            }
            use_familiar("itdrop");
            if (available_amount($item[pristine fish scale]) < 6)
                mood("itdrop");
            tempEquipment(pearlRes[ps]+",sea","monodent of the sea,sea cowboy hat,sea chaps," + bathysphere($item[none]));
            adv(pearlLoc[ps]);
        }
    }

    void seahorsePrep(){
        int wantCowbell;
        if (available_amount($item[cursed monkey's paw]) == 0 || highShiny())
            wantCowbell = 2;
        else if (to_int(get_property("_monkeyPawWishesUsed")) > 3)
            wantCowbell = 2-(5 - to_int(get_property("_monkeyPawWishesUsed")));
        if (get_property("seahorseName") == "" && item_amount($item[sea cowbell]) < wantCowbell){
            while (item_amount($item[sea cowbell]) < wantCowbell){
                getMissingCorralItems();
            }
        }
        if (get_property("seahorseName") == "" && item_amount($item[sea lasso]) == 0){
            while (item_amount($item[sea lasso]) == 0){
                getMissingCorralItems();
            }
        }
    }

    void seahorseTaming(){
        step("phase: seahorse taming");
        while (get_property("seahorseName") == "") {
            // Rift fights in the crystal ball meet the Rift's own prediction, which clears the Corral's lock.
            int dodges = 0;
            while (corralLockToBreak() && riftDodgeAffinity() && dodges < 4) {
                shadowRift();
                dodges += 1;
            }
            if (my_path().id == 0){
                retrieve_item(3, $item[sea cowbell]);
                retrieve_item($item[sea lasso]);
            }
            if (item_amount($item[sea cowbell]) < 3 && !pulledToday($item[sea cowbell]))
                pullSequence($item[sea cowbell]);

            use_familiar("itdrop");
            string conditional;
            if (!contains_text(get_property("_perilLocations"), "199"))
                conditional += if_equip($item[peridot of peril]);
            if (item_amount($item[waffle]) == 0 && my_path().id == 55)
                pullSequence($item[waffle]);
            if (!have_item($item[august scepter])){
                conditional += "monodent of the sea,";
                conditional += if_equip($item[heartstone]);
            }
            if (get_property("_curveballFightsLeft").to_int() > 0 && get_property("_curveballMonster") == "some fish")
                conditional += "monodent of the sea,";
            // All three non-seahorse monsters banished — equip tearaway pants
            if (contains_text(get_property("banishedMonsters"), "Mer-kin rustler")
                && contains_text(get_property("banishedMonsters"), "sea cowboy")
                && contains_text(get_property("banishedMonsters"), "sea cow:")
                && available_amount($item[tearaway pants]) > 0) {
                conditional += "tearaway pants,";
            }
            if (highShiny() && to_int(get_property("swordOfSWordsMonster")) == 763){
                if (item_amount($item[ink bladder]) < 3){
                    switchFamiliar($familiar[sword of s words]);
                } else {
                    conditional += inkBladderGetup();
                    if (available_amount($item[Miniature crystal ball]) > 0){
                        if (contains_text(get_property("crystalBallPredictions"),"The Coral Corral") && !contains_text(get_property("crystalBallPredictions"),"wild seahorse"))
                            conditional += "toy cupid bow,";
                        else
                            conditional += "Miniature crystal ball,";
                    }
                    use_familiar("itdrop");
                }
            } else {
                if (available_amount($item[Miniature crystal ball]) > 0)
                    conditional += "Miniature crystal ball,";
            }
            tempEquipment("modbonus drops items, sea",conditional + delay());
            
            while (item_amount($item[sea lasso]) == 0)
                monkeypaw($item[sea lasso]);
            // Without a wish left, the Corral's sea cows supply the rest.
            while (item_amount($item[sea cowbell]) < 3) {
                if (available_amount($item[cursed monkey's paw]) > 0
                    && to_int(get_property("_monkeyPawWishesUsed")) < 5)
                    monkeypaw($item[sea cowbell]);
                else
                    getMissingCorralItems();
            }

            adv($location[The Coral Corral]);
        }
    }

    void postSeahorse(){
        // ── Drain remaining shadow affinity ──────────────────────────────────────
        while (have_effect($effect[shadow affinity]) > 0){
            while (get_property("_curveballFightsLeft").to_int() > 0 && get_property("_curveballMonster") == "some fish"){
                curveballBurn();
            }
            shadowRift();
        }
        if (get_property("encountersUntilSRChoice") == "0")
            adv($location[Shadow Rift (The Misspelled Cemetary)]);
        if (get_property("questRufus") == "step1") {
            use($item[closed-circuit pay phone]);
            adv($location[Shadow Rift (The Misspelled Cemetary)]);
        }

        // ── Buy crappy disguise if no tailpiece ───────────────────────────────────
        boolean buildsTailpiece = tailpiece() == $item[none];
        if (buildsTailpiece) {
            equipSwimTrunks();
            while (item_amount($item[sand dollar]) < 10)
                getSandDollar();
            // The diver phase runs only while the seahorse is untamed, so a
            // part still missing here has no other route back. Collect it
            // before the craft below instead of failing on it.
            if (available_amount($item[crappy Mer-kin mask]) == 0
                && available_amount($item[aerated diving helmet]) == 0
                && available_amount($item[rusty diving helmet]) == 0
                && !diverPartsComplete()) {
                step("Diving helmet chain short after the diver phase; "
                    + "recovering it in the Wreck");
                unholyDiver("direct");
            }
            cli_execute("unequip sea chaps; unequip aerated diving helmet");
            if (available_amount($item[crappy Mer-kin mask]) == 0){
                while (available_amount($item[pristine fish scale]) < 3){
                    if (to_int(get_property("_cloversPurchased")) < 3) {
                        getLucky();
                        equip ($slot[acc3],$item[black glass]);
                    } else
                        abort("get a total of "+available_amount($item[pristine fish scale])+" pristine fish scale, out of hermitage clovers");
                    adv($location[the caliginous abyss]);
                }
                if (!retrieve_item($item[crappy Mer-kin mask]))
                    abort("Could not build a crappy Mer-kin mask; the aerated "
                        + "diving helmet chain is short.");
            }
            if (available_amount($item[crappy Mer-kin tailpiece]) == 0){
                while (available_amount($item[pristine fish scale]) < 3){
                    if (to_int(get_property("_cloversPurchased")) < 3){
                        getLucky();
                        equip ($slot[acc3],$item[black glass]);
                    } else
                        abort("get a total of "+available_amount($item[pristine fish scale])+" pristine fish scale, out of hermitage clovers");
                    adv($location[the caliginous abyss]);
                }
                if (!retrieve_item($item[crappy Mer-kin tailpiece]))
                    abort("Could not build a crappy Mer-kin tailpiece: "
                        + available_amount($item[sea chaps]) + " sea chaps, "
                        + available_amount($item[teflon swim fins]) + " swim fins, "
                        + available_amount($item[pristine fish scale]) + "/3 fish scales.");
            }

            if (my_path().id == 0){
                boss = user_prompt("Which boss?", $strings[Yogurt,Shub,Dad,Abort]);
                if (boss == "Abort" || boss == "")
                    abort();
            }

        }

        // A rerun that already holds the tailpiece still needs this hint.
        if (get_property("dreadScroll3") == "0" && get_property("isMerkinHighPriest") == "false"
            && (my_path().id == 55 || buildsTailpiece)) {
            mood("spookyres");
            maximize("50 spooky res, hp",false);
            // Mafia skips the cast below 500 maximum HP.
            if (my_maxhp() < 500)
                abort("Deep Dark Visions needs 500 maximum HP; you have " + my_maxhp() + ".");
            // A cast deals three to four times max HP before resistance. The phrase
            // comes either way; below this even a full HP cast ends Beaten Up.
            int spookyRes = to_int(elemental_resistance($element[spooky]));
            if (spookyRes < 67)
                print("Deep Dark Visions: " + spookyRes + "% spooky resistance is too low to survive a cast.", "red");
            int casts;
            while (get_property("dreadScroll3") == "0") {
                if (casts >= 10)
                    abort("Deep Dark Visions gave no dreadscroll phrase in 10 casts. Cast it by hand until dreadScroll3 is set, then rerun.");
                if (!restore_hp(spookyRes < 67 ? 1000 : my_maxhp()))
                    abort("Could not restore HP before Deep Dark Visions; see the message above.");
                if (!use_skill(1, $skill[deep dark visions]))
                    abort("Could not cast Deep Dark Visions; see the message above.");
                casts += 1;
            }
        }
    }

    void merkinElem(){
        // Unlock teacher via NC if not yet done
        int schoolTurns;
        while (get_property("merkinElementaryTeacherUnlock") == "false") {
            put_closet(item_amount($item[mer-kin hallpass]), $item[mer-kin hallpass]);
            string conditional;
            if (to_int(get_property("_clubEmBattlefieldUsed")) < 5){
                conditional += if_equip($item[legendary seal-clubbing club]);
                set_property("choiceAdventure1589","1&victim=839");
                if (have_skill($skill[Double-Fisted Skull Smashing]))
                    conditional += "monodent of the sea,";
            } else if (available_amount($item[mer-kin hallpass]) < 2)
                conditional += "monodent of the sea,";
            if (!highShiny()){
                if (baseballPlayers() < 9 || !contains_text(get_property("baseballTeam"),"838"))
                    conditional += if_equip($item[baseball diamond]);
                if (to_int(get_property("_backUpUses")) < 11 && available_amount($item[backup camera]) > 0)
                    conditional += "backup camera,";
            }
            if (available_amount($item[mer-kin hallpass]) < 2 || (available_amount($item[mer-kin bunwig]) == 0 && isKBandSushiEnough() == false)){
                use_familiar("itdrop");
                mood("itdrop");
            } else if (available_amount($item[mer-kin hallpass]) >= 1 && highShiny() && to_int(get_property("swordOfSWordsMonster")) == 763){
                if (item_amount($item[ink bladder]) == 0)
                    switchFamiliar($familiar[sword of s words]);
                else 
                    conditional += inkBladderGetup();
            } else
                use_familiar("-combat");
            tempEquipment("-combat,sea", "crappy Mer-kin tailpiece,crappy Mer-kin mask," + if_equip($item[blood cubic zirconia])
                + bathysphere($item[toy cupid bow]) + conditional);
            mood("-combat");
            zoneStall("the teacher's lounge noncombat", $item[none],
                $location[mer-kin elementary school], schoolTurns, 20);
            adv($location[mer-kin elementary school]);
            schoolTurns += 1;
            put_closet(item_amount($item[mer-kin hallpass]),
                $item[mer-kin hallpass]);
            if (get_property("spookyVHSTapeMonster") == "" && to_int(get_property("momSeaMonkeeProgress")) < 40 && to_int(get_property("momSeaMonkeeProgress")) >= 28)
                caliginous("cheap");
            if ((available_amount($item[Mer-kin facecowl]) > 0 && available_amount($item[Mer-kin waistrope]) > 0))
                break;
        }
        if (my_path().id == 0 && get_property("dreadScroll7") == "0")
            cli_execute("acquire 10 mer-kin cheatsheet, 10 mer-kin wordquiz, mer-kin killscroll, mer-kin healscroll, mer-kin knucklebone");

        step("phase: elementary school (cheatsheets / vocabulary)");
        while (item_amount($item[mer-kin cheatsheet]) < 9 && get_property("merkinVocabularyMastery") == "0" && isKBandSushiEnough() == false)
            getCheatsheet();

        // Get mer-kin bunwig if missing
        while (available_amount($item[mer-kin bunwig]) == 0 && !libraryReady() && isKBandSushiEnough() == false) {
            if (contains_text(get_property("baseballTeam"),"773") && baseballPlayers() == 9){
                baseballD();
                continue;
            }
            use_familiar("itdrop");
            tempEquipment("item drop, hat drop,sea","crappy Mer-kin tailpiece,crappy Mer-kin mask,"
                + if_equip($item[blood cubic zirconia]) + bathysphere($item[toy cupid bow]));
            mood("itdrop");
            adv($location[mer-kin elementary school]);
            put_closet(item_amount($item[mer-kin hallpass]),
                $item[mer-kin hallpass]);
        }

        take_closet(closet_amount($item[mer-kin hallpass]),
            $item[mer-kin hallpass]);

        // Vocabulary mastery grind
        while (to_int(get_property("merkinVocabularyMastery")) < 90 && isKBandSushiEnough() == false) {
            if (item_amount($item[mer-kin wordquiz]) > 0) {
                if (item_amount($item[mer-kin cheatsheet]) == 0
                    && (pulls_remaining() == 0 || !pullSequence($item[mer-kin cheatsheet]))) {
                    while (item_amount($item[mer-kin cheatsheet]) == 0)
                        getCheatsheet();
                }
                use($item[mer-kin wordquiz]);
            } else {
                tempEquipment("item drop,sea", if_equip(divingHelmet()) + if_equip(tailpiece()) + if_equip($item[M&ouml;bius ring]) + bathysphere($item[toy cupid bow]));
                adv($location[mer-kin elementary school]);
            }

            // Library runs while Steely-Eyed Squint is active
            if (item_amount($item[mer-kin facecowl]) > 0
                && item_amount($item[mer-kin waistrope]) > 0
                && have_effect($effect[Steely-Eyed Squint]) > 0) {
                buyScholarGear();
                while ($location[mer-kin library].turns_spent < 4 && have_effect($effect[Steely-Eyed Squint]) > 0) {
                    string conditional;
                    if (to_int(get_property("_backUpUses")) < 11 && available_amount($item[backup camera]) > 0)
                        conditional += "backup camera,";
                    tempEquipment("item drop,sea", "mer-kin scholar mask,mer-kin scholar tailpiece,monodent of the sea,"
                        + if_equip($item[blood cubic zirconia]) + conditional);
                    useMapIfAvailable();
                    adv($location[mer-kin library]);
                }
                print ("turns played? " + turns_played(), "orange");
            }
        }
        if (available_amount($item[mer-kin dreadscroll]) == 0 && available_amount($item[Mer-kin scholar tailpiece]) == 0){
            take_closet(closet_amount($item[mer-kin hallpass]), $item[mer-kin hallpass]);
            pullPrayerbead();
            while (YogHealingsNeeded[available_amount($item[mer-kin prayerbeads])] - YogHealingsOwned() > pulls_remaining( ))
                farmPrayerbeads();
            cli_execute("uneffect the sonata of sneakiness");
            while (available_amount($item[Mer-kin facecowl]) == 0 || available_amount($item[Mer-kin waistrope]) == 0){
                if (available_amount($item[mer-kin hallpass]) == 0
                    && pulls_remaining( ) > reservedPulls())
                    pullSequence($item[mer-kin hallpass]);
                use_familiar("itdrop");
                mood("itdrop");
                tempEquipment("item drop,sea", if_equip(divingHelmet()) + if_equip(tailpiece()) + "monodent of the sea,"
                    + if_equip($item[Blood Cubic Zirconia]) + bathysphere($item[toy cupid bow]));
                // The lounge wants a hallpass, so that is the real gate.
                zoneStall("the scholar outfit pieces", $item[Mer-kin hallpass],
                    $location[mer-kin elementary school], schoolTurns, 20);
                adv($location[mer-kin elementary school]);
                if (get_property("spookyVHSTapeMonster") == "" && to_int(get_property("momSeaMonkeeProgress")) < 40 && to_int(get_property("momSeaMonkeeProgress")) >= 28)
                    caliginous("cheap");
                schoolTurns += 1;
            }
        }
    }

    void YogUrt(){
        // ── YogUrt preparation ────────────────────────────────────────────────────
        step("phase: Yog-Urt preparation");
        if ((get_property("yogUrtDefeated") == "false" && my_path().id == 55) || (my_path().id == 0 && boss == "Yogurt")) {
            if (get_property("isMerkinHighPriest") == "false") {
                if (!libraryReady())
                    merkinElem();
                buyScholarGear();

                if (available_amount($item[mer-kin dreadscroll]) > 0){
                    dreadSeedCheck();
                }

                step("phase: library (dreadscroll)");
                // Dread scroll acquisition
                while (available_amount($item[mer-kin dreadscroll]) == 0 || get_property("dreadScroll1") == "0" || get_property("dreadScroll6") == "0" || get_property("dreadScroll8") == "0") {
                    merkinLib();
                    if (available_amount($item[mer-kin dreadscroll]) > 0){
                        // Knucklebone for scroll 4
                        if (get_property("dreadScroll4") == "0") {
                            if (item_amount($item[mer-kin knucklebone]) > 0 || pullSequence($item[mer-kin knucklebone]))
                                use($item[Mer-kin knucklebone]);
                            dreadSeedCheck();
                        }
                        if (get_property("dreadScroll7") == "0" && to_int(get_property("merkinVocabularyMastery")) < 90) {
                            if (available_amount($item[mer-kin worktea]) > 0 || pullSequence($item[mer-kin worktea])) {
                                retrieve_item($item[white rice]);
                                eatSushi();
                            }
                        }
                        dreadSeedCheck();
                    }
                }

                if (available_amount($item[mer-kin prayerbeads]) < 3 && (lowShiny() || pulls_remaining() == 0)){
                    while (available_amount($item[mer-kin prayerbeads]) < 3){
                        farmPrayerbeads();
                    }
                }

                // Verify all non-scroll-7 clues are found
                for x from 1 to 8 {
                    if (x == 7) continue;
                    if (get_property("dreadScroll" + x) == "0") {
                        if (x == 2) {
                            print("Missed the healscroll hint", "red");
                            combatScrollHint();
                        } else if (x == 5) {
                            print("Missed the killscroll hint", "red");
                            combatScrollHint();
                            continue;
                        } else {
                            abort("Missed dreadscroll " + x + " hint");
                        }
                    }
                }

                while (YogHealingsNeeded[available_amount($item[mer-kin prayerbeads])] - YogHealingsOwned() > pulls_remaining( ))
                    farmPrayerbeads();

                cli_execute("uneffect the sonata of sneakiness");
                if (contains_text(get_property("leprecondoInstalled"), "11") && item_amount($item[Leprecondo]) > 0){
                    if (highShiny())
                        leprecondo("10,24,12,8,22,13,15,4,5,6");
                    else 
                        leprecondo("22,24,12,8,13,15,10,4,5,6");
                }

                step("phase: becoming High Priest");
                while (get_property("isMerkinHighPriest") == "false") {
                    if (turns_played() <= 17 && get_property("uts_godRunGuard") == "true" && get_property("dreadScroll7") == "0"){
                        if (item_amount($item[mer-kin worktea]) > 0){
                            retrieve_item($item[white rice]);
                            eatSushi();
                        }else{
                            abort("On track for a god run, eat a sushi for the dreadscroll clue");
                        }
                    }
                    if (my_path().id == 0){
                        if (get_property("hasSushiMat") == "false"){
                            use($item[sushi-rolling mat]);
                        }
                        retrieve_item($item[mer-kin worktea]);
                        retrieve_item($item[white rice]);
                        eatSushi();
                    }
                    if (have_effect($effect[Deep-Tainted Mind]) == 0) {
                        use($item[mer-kin dreadscroll]);
                        post_adv();
                    } else {
                        while (have_effect($effect[Deep-Tainted Mind]) > 0) {
                            if (get_property("skateParkStatus") == "war") {
                                skatePark();
                            } else if (item_amount($item[Mer-kin thighguard]) == 0
                                || item_amount($item[Mer-kin headguard]) == 0) {
                                gymnasium(false);
                                if (get_property("_skateBuff1") == "false" && !highShiny()){
                                    equipSwimTrunks();
                                    visit_url("sea_skatepark.php?action=state2buff1");
                                }
                            } else if (get_property("questS02Monkees") == "step12") {
                                finishCaliginous();
                            } else {
                                abort("Hit a 1-in-40 situation — spend 1 non-free"
                                    + " turn somewhere and rerun script");
                            }
                        }
                    }
                }
            }

            if (get_property("spookyVHSTapeMonster") == "" && to_int(get_property("momSeaMonkeeProgress")) < 40 && to_int(get_property("momSeaMonkeeProgress")) >= 28)
                caliginous("cheap");

            // Skate park war cleanup
            while (get_property("skateParkStatus") == "war")
                skatePark();
            if (get_property("_skateBuff1") == "false" && !highShiny()){
                equipSwimTrunks();
                visit_url("sea_skatepark.php?action=state2buff1");
            }

            // Healscroll pull
            if (item_amount($item[mer-kin healscroll]) == 0)
                pullSequence($item[mer-kin healscroll]);

            // YogUrt fight
            int hpCheckPasses;
            while (get_property("yogUrtDefeated") == "false") {
                cli_execute("acquire waterlogged scroll of healing, sea gel, Doc Galaktik's Pungent Unguent, Doc Galaktik's Homeopathic Elixir; cast cannel");
                // Null Afternoon stands in for the delevelers while it lasts.
                if (have_effect($effect[null afternoon]) == 0) {
                    if (delevelers() < 2 && !pulledToday($item[null-day exploit]) && pulls_remaining() > 0 && !lowShiny()
                            && pullSequence($item[null-day exploit])) {
                            use($item[null-day exploit]);
                    } else if (delevelers() < 2){
                        string why = pulledToday($item[null-day exploit])
                            ? "the null-day exploit was already pulled today"
                            : lowShiny() ? "low shiny runs don't pull a null-day exploit here"
                            : "no pulls are left for a null-day exploit";
                        int farmStart = turns_played();
                        int noticeAt = 10;
                        while (delevelers() < 2) {
                            getMissingCorralItems();
                            int farmed = turns_played() - farmStart;
                            if (farmed > noticeAt) {
                                print("Deleveler farming: " + farmed + " turns in The Coral Corral for delevelers. "
                                    + "Yog-Urt needs 2 delevelers and " + delevelers() + " are on hand; "
                                    + why + ".", "red");
                                noticeAt = farmed + 10 - farmed % 10;
                            }
                        }
                    }
                }
                if (available_amount($item[mer-kin prayerbeads]) < 3)
                    pullSequence($item[mer-kin prayerbeads]);

                // Equip as many prayerbeads as available, pull healing items for gaps
                if (YogHealingsNeeded[available_amount($item[mer-kin prayerbeads])] - YogHealingsOwned() > pulls_remaining( )){
                    while (YogHealingsNeeded[available_amount($item[mer-kin prayerbeads])] - YogHealingsOwned() > pulls_remaining( ))
                        farmPrayerbeads();
                }  
                string conditional;
                conditional += if_equip($item[bat wings]);

                if (my_buffedstat($stat[mysticality]) < 350)
                    use($item[scroll of sea smarts]);

                use_familiar("exp");
                tempEquipment("moxie, hot damage, cold damage, spooky damage, sleaze damage, stench damage, -hp, -equip tiny yam cannon,sea",
                    "Mer-kin scholar mask, Mer-kin scholar tailpiece," + bathysphere($item[toy cupid bow]) + conditional);
                equip($slot[acc1], $item[mer-kin prayerbeads]);

                if (available_amount($item[mer-kin prayerbeads]) >= 3) {
                    equip($slot[acc2], $item[mer-kin prayerbeads]);
                    equip($slot[acc3], $item[mer-kin prayerbeads]);
                } else {
                    if (available_amount($item[mer-kin prayerbeads]) >= 2)
                        equip($slot[acc2], $item[mer-kin prayerbeads]);
                    // Pull a backup heal only when the heals on hand can't cover this bead count.
                    // They are last in yogHealing()'s order, so otherwise the fight never reaches them.
                    int healsNeeded = YogHealingsNeeded[available_amount($item[mer-kin prayerbeads])];
                    if (YogHealingsOwned() < healsNeeded && item_amount($item[New Age healing crystal]) == 0 && !pulledToday($item[New Age healing crystal]))
                        pullSequence($item[New Age healing crystal]);
                    if (YogHealingsOwned() < healsNeeded && item_amount($item[soggy used band-aid]) == 0 && !pulledToday($item[soggy used band-aid]))
                        pullSequence($item[soggy used band-aid]);
                }
                if (!YogHPCheck()){
                    // Farming the Outpost can move this: the Mer-kin healer
                    // drops a healscroll, which raises the weakest healing the
                    // fight will throw. That is what the retries wait for, and
                    // it is only a chance, so cap the wait rather than spending
                    // the rest of the day on it. The cap sits below Gummiheart's
                    // duration, so waiting that out is not one of the outcomes
                    // here -- the antidote is, and the abort names it when it is
                    // what is left standing.
                    if (hpCheckPasses >= 25)
                        abort("Predicted HP is still too high for the healing on hand after "
                            + hpCheckPasses + " prayerbead attempts"
                            + (have_effect($effect[Gummiheart]) > 0
                                ? " (Gummiheart is still up and no antidote could be pulled)"
                                : "")
                            + " -- check what is granting maximum HP.");
                    hpCheckPasses += 1;
                    farmPrayerbeads();
                    continue;
                }
                // Prayerbead farming can outlast Null Afternoon; restock delevelers first.
                if (have_effect($effect[null afternoon]) == 0 && delevelers() < 2)
                    continue;
                adv($location[Mer-kin Temple (Right Door)]);
            }
        }
    }

    void postYogUrt(){
        if (get_property("yogUrtDefeated") == "false" && my_path().id == 55)
            abort("Passing over yogUrt too early — rerun script");
        if (my_path().id == 55){
            // ── Post-YogUrt skate park / gladiator gear ───────────────────────────────
            while (get_property("skateParkStatus") == "war")
                skatePark();
            if (get_property("_skateBuff1") == "false" && !highShiny()){
                equipSwimTrunks();
                visit_url("sea_skatepark.php?action=state2buff1");
            }

            // Late pulls. The comfort/cleanup items wait until Shub is dead:
            // they once ate the last pull slots right before a Shub retry needed
            // the null-day exploit.
            if (pulls_remaining() > 0) {
                if (item_amount($item[crayon shavings]) < 8 && pullAffordable($item[null-day exploit]))
                    pullSequence($item[null-day exploit]);
                foreach it in $items[peppermint parasol, ink bladder, Mer-kin pinkslip, stuffed yam stinkbomb, Louder Than Bomb, anchor bomb] {
                    if (it == $item[peppermint parasol] && (available_amount($item[navel ring of navel gazing]) > 0 || have_item($item[Greatest American Pants])))
                        continue;
                    if (!pulledToday(it) && pullAffordable(it))
                        pullSequence(it);
                    if (pulls_remaining() == 0) break;
                }
            }
        }
        if (my_path().id == 55 && get_property("spookyVHSTapeMonster") == ""){
            while (get_property("questS02Monkees") == "step12")
                finishCaliginous();
        }
    }

    // Champions come at rounds won 12 to 14 and must die to one Saucegeyser. Stops before the turn when the
    // estimate is short of the weakest one's HP, or no higher than one that already failed to kill a champion today.
    void championCheck() {
        int won = to_int(get_property("lastColosseumRoundWon"));
        if (won < 12 || won > 14 || !have_skill($skill[saucegeyser])
            || get_property("isMerkinGladiatorChampion") == "true")
            return;
        string why;
        int weakest = monster_hp($monster[Georgepaul, the Balldodger]);
        if (get_property("_utsChampionRanEst") != "" && geyserLowRoll() < to_int(get_property("_utsChampionRanEst")))
            why = "UTS: one Saucegeyser estimated at " + get_property("_utsChampionRanEst")
                + " failed to kill a Colosseum champion today, and the estimate here is " + geyserLowRoll()
                + ". Raise Mysticality or spell damage past that, or fight it by hand, then rerun.";
        else if (geyserLowRoll() < weakest)
            why = "UTS: the Colosseum champions (" + weakest + " HP and up) must die to one Saucegeyser, estimated at "
                + geyserLowRoll() + " here. Raise Mysticality or spell damage, or fight them by hand, then rerun.";
        if (why == "") {
            set_property("_utsChampionRanEst", "");
            return;
        }
        print(why, "red");
        abort(why);
    }

    void Shub(){
        if (my_path().id == 55 || (my_path().id == 0 && boss == "Shub")){
            // ── Gladiator gear grind ──────────────────────────────────────────────────
            step("phase: gymnasium (gladiator gear)");
            // || not &&: the colosseum outfit needs BOTH pieces, so keep looping
            // while either is missing.
            while (available_amount($item[Mer-kin gladiator mask]) == 0
                || available_amount($item[Mer-kin gladiator tailpiece]) == 0) {
                gymnasium(false);
                if (item_amount($item[Mer-kin thighguard]) > 0
                    && item_amount($item[Mer-kin headguard]) > 0) {
                    equip($slot[hat], $item[none]);
                    equip($slot[pants], $item[none]);
                    equipSwimTrunks();
                    if (item_amount($item[Mer-kin scholar mask]) > 0){
                        visit_url("shop.php?whichshop=grandma&action=buyitem&quantity=1&whichrow=131");
                    }
                    if (item_amount($item[Mer-kin scholar tailpiece]) > 0){
                        visit_url("shop.php?whichshop=grandma&action=buyitem&quantity=1&whichrow=1619");
                    }
                    foreach it in $items[Mer-kin gladiator mask,Mer-kin gladiator tailpiece]{
                        if (available_amount(it) == 0)
                            buy($coinmaster[Grandma Sea Monkey],1,it);
                    }
                }
            }

            refresh_status();
            // ── Colosseum ─────────────────────────────────────────────────────────────
            step("phase: colosseum");
            // Gladiators are insta-kill immune (bricks and X-Rays glance, the
            // Asdon missile reads UNTARGETABLE), so the club is the only free
            // round in the building -- against immune monsters Club 'Em still
            // deals 30% max HP and frees the fight. Past its five casts, only
            // the bat wings proc can refund a round.
            while (to_int(get_property("lastColosseumRoundWon")) < 15) {
                string freeFight;
                if (to_int(get_property("_clubEmTimeUsed")) < 5 && !highShiny() && !lowShiny() && available_amount($item[legendary seal-clubbing club]) > 0)
                    freeFight = "legendary seal-clubbing club,";
                if (to_int(get_property("_batWingsFreeFights")) < 5 && if_equip($item[bat wings]) != "")
                    freeFight += if_equip($item[bat wings]);
                else if (available_amount($item[Unwrapped knock-off retro superhero cape]) > 0){
                    freeFight += "unwrapped knock-off retro superhero cape,";
                    modes = "retrocape heck kill";
                }

                if (to_int(get_property("lastColosseumRoundWon")) >= 3 && have_effect($effect[Up To 11]) == 0 && have_skill($skill[BCZ: Dial it up to 11]))
                    cli_execute($effect[Up To 11].default);
                if (to_int(get_property("lastColosseumRoundWon")) >= 6) {
                    if (item_amount($item[crayon shavings]) < 8
                        && item_amount($item[null-day exploit]) > 0
                        && have_effect($effect[null afternoon]) == 0)
                        use($item[null-day exploit]);
                }
                if (to_int(get_property("lastColosseumRoundWon")) == 14 && have_skill($skill[Envy Enthusiast]) && have_effect($effect[Envious Spirits]) == 0)
                    use_skill($skill[Envy Enthusiast]);
                if (have_familiar($familiar[patriotic eagle]) && to_int(get_property("screechCombats")) > 0 && have_item($item[Congressional Medal of Insanity])) {
                    switchFamiliar($familiar[patriotic eagle]);
                }
                else if (have_familiar($familiar[foul ball])) {
                    switchFamiliar($familiar[foul ball]);
                }
                mood("colosseum");
                float coeff = (60 + my_buffedstat($stat[mysticality])/2.5)/(numeric_modifier("spell damage percent") + 1);
                tempEquipment(coeff + " spell damage percent, mys,sea", "Mer-kin gladiator tailpiece,Mer-kin gladiator mask,"
                    + if_equip($item[Congressional Medal of Insanity]) + freeFight + bathysphere($item[none]));
                championCheck();
                adv($location[Mer-kin Colosseum]);
                if (get_property("lastEncounter") == "Been There, Won That"){
                    set_property("lastColosseumRoundWon","15");
                    set_property("isMerkinGladiatorChampion","true");
                }
            }

            if (to_int(get_property("lastColosseumRoundWon")) < 15)
                abort("Skipped over colosseum — rerun script");

            if (my_path().id == 55){
                while (get_property("questS02Monkees") == "step12")
                    finishCaliginous();
            }

            // ── Shub-Jigguwatt ────────────────────────────────────────────────────────
            step("phase: Shub-Jigguwatt");
            if (get_property("shubJigguwattDefeated") == "false") {
                if (my_path().id == 0)
                    retrieve_item(8,$item[crayon shavings]);
                else if (item_amount($item[crayon shavings]) < 8 && have_effect($effect[null afternoon]) == 0){
                    if (item_amount($item[null-day exploit]) > 0)
                        use($item[null-day exploit]);
                    else if (highShiny()) {
                        mood("shub");
                    } else
                        abort("Hit Shub without adequate delevers, this means something went wrong, sorry!");
                }
                foreach ef in $effects[scarysauce]{
                    if (have_effect(ef) > 0 && !cli_execute("uneffect " + ef))
                        print("Couldn't remove " + ef + " before Shub-Jigguwatt.", "red");
                }
                use_familiar("exp");
                tempEquipment("damage absorption, mus,sea", "mer-kin gladiator mask,mer-kin gladiator tailpiece," + bathysphere($item[toy cupid bow]));
                set_property("hpAutoRecoveryTarget", "1");
                set_property("mpAutoRecovery", "-0.05");
                set_property("mpAutoRecoveryTarget", "-0.05");
                while (my_hp() < my_maxhp())
                    use_skill($skill[Cannelloni Cocoon]);
                cli_execute("recover hp; cast * polka of plenty");
                adv($location[Mer-kin Temple (Left Door)]);
            }
        }
    }
    
    void finalBoss(){
        if (my_path().id == 55){
            // ── Naughty Sorceress intro ───────────────────────────────────────────────
            step("phase: Naughty Sorceress");
            if (get_property("questL13Final") == "unstarted") {
                if (to_int(get_property("_batWingsFreeFights")) < 5) {
                    tempEquipment("spell damage percent, mys,sea", "Mer-kin gladiator mask,Mer-kin gladiator tailpiece," + if_equip($item[bat wings])
                        + if_equip($item[Congressional Medal of Insanity]) + bathysphere($item[toy cupid bow]));
                } else {
                    tempEquipment("spell damage percent, mys,sea", "Mer-kin gladiator mask,Mer-kin gladiator tailpiece,"
                        + if_equip($item[Congressional Medal of Insanity]) + bathysphere($item[toy cupid bow]));
                    if (available_amount($item[Unwrapped knock-off retro superhero cape]) > 0){
                        cli_execute("retrocape heck kill; equip unwrapped knock-off retro superhero cape");
                    }
                }
                // The first visit is a no-turn intro and the second the fight, unless the intro was already seen.
                adv($location[Mer-kin Temple (center Door)]);
                if (get_property("questL13Final") != "finished")
                    adv($location[Mer-kin Temple (center Door)]);
            }
        } else if (my_path().id == 0 && boss == "Dad"){
            switchFamiliar($familiar[Tiny Plastic Santa Claus Skeleton]);
            cli_execute("acquire 3 warbear whosit; acquire 3 volcanic ash; recover mp; tempura air");
            tempEquipment("spell damage percent,sea", "goggles of loathing,stick-knife of loathing,scepter of loathing,jeans of loathing,treads of loathing,belt of loathing,little bitty bathy");
            set_property("mpAutoRecoveryTarget", "1");
            adv($location[Mer-kin Temple (center Door)]);
        }
    }

// ─── PEARL FARMING / EAGLE BANISH RE-AIM ─────────────────────────────────────
    // uts_postLoopRunOutEagleBanish (experimental): the Patriotic Eagle walks
    // pearl zones until the screech recharges, then spends it at once on the
    // first monster at the Smut Orc Logging Camp, which moves the leftover
    // construct banish onto the orc phylum. The zone progress it makes stays
    // for the pearl farm. uts_postLoopFarmPearls hands the farm to pearlo.
    //
    // The screech recharges after 11 eagle combats, free kills and free runs
    // included. Free kills add pearl progress and free runs don't, so
    // _utsPearlFarm has the CCS kill where it can while the walker below runs.

        string [location] pearlZoneRes = {
            $location[Anemone Mine]:          "spooky res",
            $location[The Dive Bar]:          "sleaze res",
            $location[Madness Reef]:          "stench res",
            $location[The Marinara Trench]:   "hot res",
            $location[The Briniest Deepests]: "cold res"
        };
        string [location] pearlClaimed = {
            $location[Anemone Mine]:          "_unblemishedPearlAnemoneMine",
            $location[The Dive Bar]:          "_unblemishedPearlDiveBar",
            $location[Madness Reef]:          "_unblemishedPearlMadnessReef",
            $location[The Marinara Trench]:   "_unblemishedPearlMarinaraTrench",
            $location[The Briniest Deepests]: "_unblemishedPearlTheBriniestDeepests"
        };

    // Pearl progress pays its full 10% a combat only at 18+ of the zone's
    // element; below that the game pays partial credit. The screech recharges
    // either way, so a shortfall is reported once per zone. Runs every turn to
    // re-up buffs that expire mid-zone.
    location pearlResWarned = $location[none];
    void pearlResCheck(location zone) {
        string elem = substring(pearlZoneRes[zone], 0, index_of(pearlZoneRes[zone], " "));
        mood(elem + "res");
        mood("combat");
        if (numeric_modifier(elem + " resistance") < 18 && pearlResWarned != zone) {
            pearlResWarned = zone;
            print("Only " + to_int(numeric_modifier(elem + " resistance")) + " " + elem + " resistance in "
                + zone + "; pearl progress needs 18 for full speed. Walking on for the screech.", "red");
        }
    }

    void pearlZonePrep(location zone) {
        string elem = substring(pearlZoneRes[zone], 0, index_of(pearlZoneRes[zone], " "));
        // Buffs up before the maximize: their res levels count toward the 18
        // and free gear slots for +combat.
        mood(elem + "res");
        mood("combat");
        // Res to the line, then combat with the change: the 200 weight means
        // no combat piece can outbid a needed res level, "18 max" stops the
        // maximizer crediting res past the line, and every slot left over
        // chases +combat -- each noncombat dodged is a turn the pearl doesn't
        // cost. No "18 min": a hard maximizer failure would abort the walk,
        // which works below the line.
        tempEquipment("200 " + pearlZoneRes[zone] + " 18 max, combat,sea",bathysphere($item[none]));
    }

    // Both post-run preps start by emptying Hagnk's -- the run is over, so
    // everything left in storage may as well be on hand for gearing and
    // pearl-buying. Emptying is once per ascension; a repeat call is a no-op.
    void pullEverything() {
        if (to_int(get_property("lastEmptiedStorage")) == my_ascensions())
            return;
        if (!cli_execute("pull all")) {
            print("pull all didn't empty storage.", "red");
            abort("pull all didn't empty storage.");
        }
    }

    // uts_postLoopCloverFishy: top Fishy up with a Lucky! visit to The
    // Brinier Deepers -- The Haggling grants 20 turns, and works even at
    // 0 Fishy for 2 adventures instead of 1 -- so the walk keeps going
    // where it would otherwise stop. Aug 2nd casts are free Lucky!; after
    // those, an 11-leaf clover from inventory or, when mafia may buy from
    // the hermit, his daily three.
    boolean cloverFishy(location zone) {
        if (get_property("uts_postLoopCloverFishy") != "true")
            return false;
        if (my_adventures() < 3)
            return false;
        if (!can_adventure($location[The Brinier Deepers]))
            return false;
        // getLucky()'s clover branch exits the script when no clover can be
        // had, so only enter it on a guaranteed path: Lucky! already up, a
        // free Aug. 2nd cast, a clover in inventory, or hermit stock that
        // mafia is permitted to buy (autoSatisfyWithCoinmasters).
        boolean aug2Free = have_skill($skill[Aug. 2nd: Find an Eleven-Leaf Clover Day])
            && get_property("_aug2Cast") == "false"
            && to_int(get_property("_augSkillsCast")) < 5;
        if (have_effect($effect[Lucky!]) == 0 && !aug2Free
            && item_amount($item[11-leaf clover]) == 0
            && !(get_property("autoSatisfyWithCoinmasters") == "true"
                && to_int(get_property("_cloversPurchased")) < 3))
            return false;
        getLucky();
        if (have_effect($effect[Lucky!]) == 0)
            return false;
        step("postloop pearls: Lucky! trip to The Brinier Deepers for 20 turns of Fishy");
        // The zone is underwater: gear the player's breathing and the
        // familiar's bathysphere before diving -- the walk may not have
        // prepped a zone yet when this fires.
        tempEquipment("combat,sea", bathysphere($item[none]));
        adv1($location[The Brinier Deepers]);
        // A wanderer can spend the turn without spending the Lucky!; one
        // more visit collects The Haggling. At 0 Fishy it costs 2 turns.
        if (have_effect($effect[Fishy]) == 0 && get_property("_lastCombatLost") != "true"
            && have_effect($effect[Lucky!]) > 0 && my_adventures() > 1)
            adv1($location[The Brinier Deepers]);
        boolean fishy = have_effect($effect[Fishy]) > 0;
        // The dive's maximize stripped the pearl gear; a still-live zone gets
        // its 18-res outfit back before the walk's next turn there.
        if (zone != $location[none] && get_property(pearlClaimed[zone]) != "true")
            pearlZonePrep(zone);
        return fishy;
    }

    // The rundown farms pearls to recharge; with no zone left it stops rather
    // than aborting, so the rest of the postloop still runs.
    void reportRundownStalled(string why, int spent) {
        print("uts_postLoopRunOutEagleBanish: " + why + " after " + spent
            + " fights; the Patriotic Screech is still aimed at the construct phylum.", "red");
        print("Crates are constructs, so garbo will abort on its crate setup. Re-aim by hand: "
            + "take out the Patriotic Eagle and screech in The Smut Orc Logging Camp.", "red");
    }

    // The inebriety limit without the liver capacity that equipment or the
    // familiar is lending, since whatever runs next re-dresses.
    int ownLiver() {
        int liver = inebriety_limit();
        foreach s in $slots[]
            liver = liver - to_int(numeric_modifier(equipped_item(s), "Liver Capacity"));
        if (my_familiar() != $familiar[none])
            liver = liver - to_int(numeric_modifier(my_familiar(), "Liver Capacity",
                familiar_weight(my_familiar()), $item[none]));
        return min(liver, inebriety_limit());
    }

    // Drinks one astral pilsner within ownLiver(), cracking a six-pack and
    // casting Ode first. True only when adventures rose.
    boolean drinkPilsner() {
        if (my_inebriety() >= ownLiver())
            return false;
        if (item_amount($item[astral pilsner]) == 0
            && item_amount($item[astral six-pack]) > 0
            && !use($item[astral six-pack]))
            return false;
        if (item_amount($item[astral pilsner]) == 0)
            return false;
        if (have_effect($effect[Ode to Booze]) == 0 && have_skill($skill[The Ode to Booze])) {
            if (have_effect($effect[Donho's Bubbly Ballad]) > 0
                && !cli_execute("shrug Donho's Bubbly Ballad"))
                print("Donho's Bubbly Ballad wouldn't shrug.", "blue");
            if (!use_skill(1, $skill[the ode to booze]))
                print("No Ode to Booze; drinking without it.", "blue");
        }
        int before = my_adventures();
        if (!drink($item[astral pilsner]))
            return false;
        return my_adventures() > before;
    }

    // Judged by the effect, since a rest with no time left still reports success.
    boolean cureBeatenUp() {
        if (have_effect($effect[beaten up]) > 0 && have_skill($skill[Tongue of the Walrus])) {
            boolean cast = use_skill(1, $skill[Tongue of the Walrus]);
        }
        if (have_effect($effect[beaten up]) > 0) {
            boolean rested = cli_execute("campground rest");
        }
        return have_effect($effect[beaten up]) == 0;
    }

    // The rundown's walk order, easiest zone first and Madness Reef last.
    location [int] rundownZones = {
        0: $location[The Briniest Deepests],
        1: $location[The Marinara Trench],
        2: $location[The Dive Bar],
        3: $location[Anemone Mine],
        4: $location[Madness Reef]
    };

    // Tops HP up to one Cannelloni Cocoon's 1000, or 570 without it, and MP up to a kill's worth before a
    // walk fight; aborts when either stays short.
    void rundownHeal() {
        int hpGoal = min(my_maxhp(), have_skill($skill[Cannelloni Cocoon]) ? 1000 : 570);
        if (my_hp() < hpGoal && !restore_hp(hpGoal) && my_hp() < hpGoal * 3 / 4)
            abort("Couldn't heal up before the next fight. Heal up and re-run UnderTheSea postloop.");
        if (my_mp() < fightMP() && !restore_mp(fightMP()) && my_mp() < fightMP() / 3)
            abort("Couldn't restore MP before the next fight. Restore MP and re-run UnderTheSea postloop.");
    }

    // Aborts the script after a lost fight.
    void rundownFightLost() {
        if (get_property("_lastCombatLost") != "true")
            return;
        set_property("_lastCombatLost", "false");
        abort("Oops, we lost a fight. Heal up and re-run UnderTheSea postloop.");
    }

    void screechRundown() {
        if (get_property("uts_postLoopRunOutEagleBanish") != "true"
            || !contains_text(get_property("banishedPhyla"), "construct"))
            return;
        step("postloop: re-aiming the Patriotic Screech off the construct phylum");
        if (lockFamiliar && my_familiar() != $familiar[Patriotic Eagle]) {
            print("familiar locked: skipping the screech re-aim, it needs the Patriotic Eagle out.", "blue");
            return;
        }
        if (!have_familiar($familiar[Patriotic Eagle]))
            abort("uts_postLoopRunOutEagleBanish: no Patriotic Eagle in the terrarium, so the screech can't be re-aimed.");
        if (!can_adventure($location[The Smut Orc Logging Camp]))
            abort("uts_postLoopRunOutEagleBanish: The Smut Orc Logging Camp isn't open, and the re-aim needs a place to screech.");
        pullEverything();
        // The eagle's combats are what recharge the screech, so it stays out
        // until the re-aim.
        if (!switchFamiliar($familiar[Patriotic Eagle]))
            abort("uts_postLoopRunOutEagleBanish: couldn't take out the Patriotic Eagle.");
        set_property("_utsPearlFarm", "true");
        set_property("_lastCombatLost", "false");
        int spent;
        // The CCS sets _utsScreechReady from each eagle fight's skill dropdown.
        // screechCombats misses eagle chatter, so it only times the fallback try.
        set_property("_utsScreechReady", "");
        int nextScreechTry = 0;
        int fallbackScreechTry = max(0, min(to_int(get_property("screechCombats")), 11));
        int screechNoAttempts;
        location current = $location[none];
        try {
        while (true) {
            // One fight at the Smut Orc Logging Camp moves the banish onto
            // the orc phylum and the rundown is done. Zone progress holds
            // while stepping out. At 0 adventures this waits for the
            // pilsner ladder below.
            if (my_adventures() > 0 && spent >= nextScreechTry
                && (get_property("_utsScreechReady") == "true" || spent >= fallbackScreechTry)) {
                // The CCS casts the screech, or records "unready" when the
                // dropdown lacks it, so "not recastable yet" is told apart
                // from "cast, and the banish stayed put".
                rundownHeal();
                set_property("_utsScreechFired", "");
                set_property("_utsScreechReaim", "true");
                boolean campFought = adv1($location[The Smut Orc Logging Camp]);
                set_property("_utsScreechReaim", "false");
                spent += 1;
                // A screech that landed before the loss already did the job.
                if (contains_text(get_property("banishedPhyla"), "construct"))
                    rundownFightLost();
                // banishedPhyla is the ground truth. The recorded cast only
                // explains a banish that did not move, so it is read second.
                if (!contains_text(get_property("banishedPhyla"), "construct")) {
                    if (get_property("_utsScreechFired") == "true")
                        print("Patriotic Screech re-aimed at smut orcs after " + spent + " turns; constructs are free.", "blue");
                    else
                        // The banish runs 100 turns, so it can also just expire.
                        print("The construct banish is gone after " + spent + " turns; constructs are free.", "blue");
                    break;
                } else if (get_property("_utsScreechFired") == "true") {
                    reportRundownStalled("the screech was cast but constructs are still banished", spent);
                    break;
                } else if (get_property("_utsScreechFired") == "false") {
                    // Offered but rejected: back off both paths.
                    screechNoAttempts = 0;
                    nextScreechTry = spent + 11;
                    fallbackScreechTry = spent + 11;
                } else if (get_property("_utsScreechFired") == "unready") {
                    // Not offered: wait for a farm fight to see it again.
                    screechNoAttempts = 0;
                    fallbackScreechTry = spent + 11;
                } else {
                    // No cast attempted. Retry once, then back off both paths.
                    screechNoAttempts += 1;
                    if (screechNoAttempts >= 2) {
                        screechNoAttempts = 0;
                        nextScreechTry = spent + 11;
                        fallbackScreechTry = spent + 11;
                    }
                }
            }
            if (spent >= 40) {
                reportRundownStalled("the screech still isn't ready", spent);
                break;
            }
            if (my_adventures() == 0 && !drinkPilsner())
                abort("uts_postLoopRunOutEagleBanish: out of adventures and couldn't drink an astral pilsner within your own liver.");
            if (current == $location[none] || get_property(pearlClaimed[current]) == "true") {
                current = $location[none];
                foreach i, loc in rundownZones {
                    if (get_property(pearlClaimed[loc]) != "true" && can_adventure(loc)) {
                        current = loc;
                        break;
                    }
                }
                if (current == $location[none]) {
                    reportRundownStalled("no open pearl zone with today's pearl unclaimed", spent);
                    break;
                }
                pearlZonePrep(current);
            }
            rundownHeal();
            if (have_effect($effect[Fishy]) == 0 && !cloverFishy(current)) {
                rundownFightLost();
                reportRundownStalled("out of Fishy, so no pearl zone is reachable", spent);
                break;
            }
            rundownFightLost();
            // The Lucky! trip can spend the last adventures; back to the pilsner step.
            if (my_adventures() == 0)
                continue;
            pearlResCheck(current);
            rundownHeal();
            boolean zoneFought = adv1(current);
            spent += 1;
            rundownFightLost();
        }
        } finally {
            set_property("_utsPearlFarm", "false");
            set_property("_utsScreechReaim", "false");
        }
    }

    // uts_usePilsners: drink the astral pilsner supply out once the run is
    // over, cracking six-packs as it goes. Leaves out any liver capacity that
    // equipment or the familiar is lending, since whatever runs next re-dresses
    // and would find the character falling-down drunk.
    void usePilsners() {
        if (get_property("uts_usePilsners") != "true")
            return;
        step("postloop: drinking out the astral pilsners");
        if (storage_amount($item[astral pilsner]) > 0
            || storage_amount($item[astral six-pack]) > 0)
            pullEverything();
        int liver = ownLiver();
        int drunk;
        boolean odeWarned;
        while (my_inebriety() < liver) {
            if (item_amount($item[astral pilsner]) == 0
                && item_amount($item[astral six-pack]) > 0
                && !use($item[astral six-pack]))
                break;
            int before = item_amount($item[astral pilsner]);
            if (before == 0)
                break;
            if (have_effect($effect[Ode to Booze]) == 0
                && have_skill($skill[The Ode to Booze])) {
                if (!cli_execute("shrug Donho's Bubbly Ballad"))
                    print("uts_usePilsners: Donho's Bubbly Ballad wouldn't shrug.", "blue");
                if (!use_skill(1, $skill[the ode to booze]) && !odeWarned) {
                    print("uts_usePilsners: no Ode to Booze; drinking without it.", "blue");
                    odeWarned = true;
                }
            }
            if (!drink($item[astral pilsner]))
                break;
            // A mime army shotglass makes the day's first 1-drunkenness drink
            // free, so progress is the pilsner count falling, not inebriety.
            if (item_amount($item[astral pilsner]) >= before)
                break;
            drunk = drunk + 1;
        }
        print("uts_usePilsners: drank " + drunk + ", "
            + (item_amount($item[astral pilsner])
                + 6 * item_amount($item[astral six-pack])) + " pilsners left.", "blue");
    }

    // uts_postLoopPrepCodpiece: leave the run with the codpiece already loaded for the
    // next ascension: five unblemished pearls, mall-bought if inventory is short.
    // The first pass runs before the farm and only reports a shortfall; the
    // final pass after pearlo aborts on one.
    void prepCodpiece(boolean finalPass) {
        if (get_property("uts_postLoopPrepCodpiece") != "true")
            return;
        if (!have_item($item[The Eternity Codpiece])) {
            if (finalPass)
                abort("uts_postLoopPrepCodpiece: you don't own The Eternity Codpiece.");
            return;
        }
        string verify = visit_url("inventory.php?action=docodpiece");
        int slotted;
        for num from 1 to 5 {
            if (contains_text(verify, $item[unblemished pearl] + " mounted in slot #" + num))
                slotted += 1;
        }
        if (slotted == 5)
            return;
        step("postloop: loading the codpiece with unblemished pearls");
        pullEverything();
        // Mall buys need autoSatisfyWithMall and an autoBuyPriceLimit at or above the pearl's price.
        if (item_amount($item[unblemished pearl]) + slotted < 5
            && !retrieve_item(5 - slotted, $item[unblemished pearl]))
            print("uts_postLoopPrepCodpiece: couldn't buy the missing unblemished pearls.", "blue");
        int held = item_amount($item[unblemished pearl]) + slotted;
        if (held < 5) {
            if (finalPass)
                abort("uts_postLoopPrepCodpiece: couldn't get to five unblemished pearls (have "
                    + held + ").");
            print("uts_postLoopPrepCodpiece: " + held + " unblemished pearls held; topped up after the pearl farm.", "blue");
            return;
        }
        codpiece("none");
        codpiece("unblemished pearl, unblemished pearl, unblemished pearl, unblemished pearl, unblemished pearl");
        print("Codpiece loaded: five unblemished pearls slotted for the next run.", "blue");
    }

    // True when extra already sets key, as "key", "!key", "key=..." or "key =...".
    boolean hasPearloArg(string extra, string key) {
        return create_matcher("(^|\\s)!?" + key + "(\\s|=|$)", to_lower_case(extra)).find();
    }

    // uts_postLoopFarmPearls: pearlo prices each zone against valueOfAdventure
    // and farms the profitable ones. Its pearlo_* prefs apply, and
    // uts_pearloArgs is appended to the command line.
    void pearlFarm() {
        if (get_property("uts_postLoopFarmPearls") != "true") {
            if (get_property("uts_postLoopCloverFishy") == "true"
                && get_property("uts_postLoopRunOutEagleBanish") != "true")
                print("uts_postLoopCloverFishy only applies with uts_postLoopFarmPearls or uts_postLoopRunOutEagleBanish; ignoring it.", "blue");
            return;
        }
        if (!git_exists("xn-pearlo-release")) {
            print("uts_postLoopFarmPearls: pearlo isn't installed, so pearl farming is skipped. "
                + "Install it with: git checkout xn/pearlo release", "red");
            return;
        }
        step("postloop: farming unblemished pearls with pearlo");
        pullEverything();
        // pearlo never drinks, so the pilsners go in now; leftover adventures
        // carry over to uts_postloopCommand.
        int drunk;
        while (drinkPilsner())
            drunk = drunk + 1;
        if (drunk > 0)
            print("uts_postLoopFarmPearls: drank " + drunk + " astral pilsners for pearlo.", "blue");
        if (my_adventures() == 0) {
            print("uts_postLoopFarmPearls: out of adventures and no astral pilsner to drink within your own liver; skipping the farm.", "red");
            return;
        }
        // Trimmed and single-spaced: an empty key makes pearlo throw "Unknown argument".
        string extra = replace_all(create_matcher("^ | $",
            replace_all(create_matcher("\\s+", get_property("uts_pearloArgs")), " ")), "");
        string args = "";
        // pearlo rejects a repeated key, so a key set in uts_pearloArgs is not added here.
        int voa = to_int(get_property("valueOfAdventure"));
        if (voa <= 0 && get_property("pearlo_voa") == "" && !hasPearloArg(extra, "voa")) {
            // garbo's own default; zero or less would price every zone as profitable.
            args += " voa=4000";
            print("uts_postLoopFarmPearls: valueOfAdventure is " + voa + ", assuming 4000.", "blue");
        }
        if (get_property("uts_postLoopCloverFishy") == "true" && !hasPearloArg(extra, "luckyfishy"))
            args += " luckyfishy";
        if (extra != "")
            args += " " + extra;
        // pearlo aborts when Beaten Up, which would end this script too.
        if (!cureBeatenUp()) {
            print("uts_postLoopFarmPearls: still Beaten Up, so pearl farming is skipped.", "red");
            return;
        }
        // An abort inside pearlo ends this script too. A thrown error returns false.
        if (!cli_execute("pearlo" + args))
            print("uts_postLoopFarmPearls: \"pearlo" + args + "\" failed. Look above for a typo in uts_pearloArgs "
                + "(\"Unknown argument\" or \"Duplicate key\"), a pearlo error, or duplicate pearlo scripts "
                + "(keep only the xn-pearlo-release copy).", "red");
        int claimed;
        string unclaimed = "";
        foreach loc in pearlClaimed {
            if (get_property(pearlClaimed[loc]) == "true")
                claimed += 1;
            else
                unclaimed += (unclaimed == "" ? "" : ", ") + loc;
        }
        print("uts_postLoopFarmPearls: " + claimed + " of 5 unblemished pearls claimed today; unclaimed: "
            + (unclaimed == "" ? "none" : unclaimed) + ".", "blue");
    }

// ─── SEA MONKEES ──────────────────────────────────────────────────────────────
// Post-quest cleanup and spending, once the Seaceress is dead.
void endOfRun() {
    // Until the prism breaks, a box in inventory is one this run pulled.
    item box = $item[intriguing puzzle box];
    if (item_amount(box) > 0 && !put_closet(item_amount(box), box))
        print("Couldn't closet the " + box + ".", "red");
    while (item_amount($item[sand penny]) > 30)
        buy($coinmaster[Wet Crap For Sale], 1, $item[water-logged pill]);
    while (item_amount($item[sand penny]) > 10)
        buy($coinmaster[Wet Crap For Sale], 1,
            $item[waterlogged scroll of healing]);
    council();
    council();
    // First of the postloop steps, since the later ones can abort
    // and leave the supply undrunk. After council(): the storage
    // pull it may need is refused before the prism breaks.
    // The codpiece's first pass loads it from pearls on hand in case
    // pearlo aborts; the final pass after it counts the farmed pearls.
    usePilsners();
    prepCodpiece(false);
    screechRundown();
    pearlFarm();
    prepCodpiece(true);
    if (get_property("uts_postloopCommand") != "")
        cli_execute(get_property("uts_postloopCommand"));
}

void seaMonkees() {
    if (my_path().id == 55 && get_property("questL13Final") == "finished") {
        step("final boss already dead, skipping to the end of the run");
        endOfRun();
        return;
    }
    //Use Sword of S Words to get sea lasso early if you can't use shadow rift to lasso train
    SWordLasso();
    //Unlock guild to gain access to shadow brick if you have payphone
    unlockGuild();
    //Priming with post_adv in case there was an abort in a combat
    post_adv();

    flytrap();

    while (get_property("questS02Monkees") == "started"){
        equipSwimTrunks();
        visit_url("monkeycastle.php?who=1");
    }

    fitzsimmons();

    if (get_property("questS02Monkees") == "step2") {
        equipSwimTrunks();
        visit_url("monkeycastle.php?who=2");
        visit_url("monkeycastle.php?who=1");
    }
    grandpa();
    if (get_property("questS02Monkees") == "step5")
        cli_execute("grandpa grandma");

    golemRecall();

    outpost();

    // ── Stashbox use and trail unlock ─────────────────────────────────────────
    if (item_amount($item[Mer-kin stashbox]) == 1) {
        use($item[Mer-kin stashbox]);
        use($item[Mer-kin trailmap]);
        equipSwimTrunks();
        cli_execute("grandpa currents");
    }

    //If you need to spend pulls on NCForces, save some pulls by getting prayerbeads now while you have -combat on
    pullPrayerbead();
    while (NCForceEstimate() < 4 && available_amount($item[mer-kin prayerbeads]) < 2)
        farmPrayerbeads();

    if (get_property("questS01OldGuy") == "started") 
        oldGuy();

    // If high shiny --> lasso train/get lasso --> caliginous abyss to finish training --> sea horse --> elementary school to use any remaining -combat buff --> finish caliginous
    // Mid shiny if has cyberrealm and shadow rift and bcz --> max item summon unholy diver --> cyberrealm caliginous --> backup/software glitch mctwist sea cow --> shadow rift lasso --> delay until seahorse
    // Mid shiny no cyberrealm, yes shadow rift and bcz --> greg unholy diver --> 1 turn in caliginous if has backup cam --> max item backp/software glitch taffy mctwist corral --> shadow rift lasso --> unholy diver --> delay until seahorse --> caliginous
    // Mid shiny yes cyberrealm, no shadow rift, yes bcz --> open unholy diver --> cyberrealm caliginous --> max item backp/software glitch mctwist corral --> unholy diver --> delay until seahorse
    // Mid shiny yes yes no --> mctwist taffy unholy diver --> cyberrealm caliginous --> max item corral until necessary items are collected --> lasso shadow rift --> finish corral
    // no no yes --> greg unholy diver --> 1 turn in caliginous if has backup cam --> max item backp/software glitch mctwist corral --> caliginous --> finish lasso --> finish corra
    // no no no --> sea cowboy  --> unholy diver mctwist taffy lasso --> caliginous abyss --> finish corral
    if (get_property("seahorseName") == ""){
        if (my_path().id == 0){
            if (!retrieve_item($item[aerated diving helmet]))
                abort("Could not build an aerated diving helmet.");
        } else if (highShiny()){
            corral("collect");
            caliginous("cheap");
        } else if (have_skill($skill[steely-eyed squint]) && MomNCyber() && lassoShadow() && available_amount($item[blood cubic zirconia]) > 0){
            unholyDiver("summon");
            caliginous("cyberrealm");
            corral("drop");
        } else {
            corral("collect");
            unholyDiver("direct");
            if (MomNCyber())
                caliginous("cyberrealm");
            else
                caliginous("cheap");
        }
    }
    shadowTeflon();
    spadeLasso();
    backupLasso();
    seahorsePrep();
    seahorseTaming();
    postSeahorse();
    YogUrt();
    postYogUrt();
    Shub();
    finalBoss();

    if (my_path().id == 55 && get_property("questL13Final") == "finished")
        endOfRun();
}

// ─── MAIN ─────────────────────────────────────────────────────────────────────

// Vararg rather than a plain string: mafia prompts for any missing typed
// parameter, but collects a vararg silently, so a bare "UnderTheSea" runs
// without a dialog.
void main(string... args) {
    // Flags (words starting with "-") can come before or after the command,
    // e.g. "UnderTheSea -keepfam" or "UnderTheSea postloop -100fam".
    string command = "";
    foreach i, arg in args {
        foreach j, word in split_string(to_lower_case(arg), "[\\s,]+") {
            if (word == "")
                continue;
            if (word == "-keepfam" || word == "-100fam") {
                if (my_familiar() == $familiar[none]) {
                    abort("Please pick a familiar first if you want to use this flag.");
                }
                if ((my_familiar().physical_damage || my_familiar().elemental_damage || my_familiar().variable)) {
                    abort(my_familiar() + " can damage monsters, which kills you against Yog-Urt. Pick a familiar that doesn't deal damage and run again.");
                }           
                lockFamiliar = true;
            }
            else if (word.starts_with("-"))
                abort("Unknown flag \"" + word + "\" -- the only flag is -keepfam.");
            else if (command == "")
                command = word;
            else
                abort("Too many commands: \"" + command + "\" and \"" + word + "\".");
        }
    }
    if (command == "sim") {
        // Report-only mode: the same ownership checklists the run prints at
        // startup and nothing else -- no pulls, no turns, no combat.
        iotmChecklist();
        skillChecklist();
        pullChecklist();
        return;
    }
    if (command != "" && command != "postloop")
        abort("Unknown command \"" + command + "\" -- plain \"UnderTheSea\" runs the loop, \"UnderTheSea sim\" prints the IOTM and pull checklists, \"UnderTheSea postloop\" runs only the postloop steps. Add -keepfam to never switch familiars.");
    if (command == "postloop") {
        // Postloop-only mode: the finishing steps the run would have reached
        // on its own, without initialization() or any of the run itself. A
        // bare "UnderTheSea" on a finished account starts an aftercore Sea
        // run, which is not what you want when exercising these prefs.
        // Each step still self-gates on its own uts_postLoop* pref, so with
        // none of them set this does nothing but set up and tear down.
        try {
            set_property("choiceAdventureScript", "UnderTheSea_Choice.ash");
            set_property("betweenBattleScript", "");
            set_property("afterAdventureScript", "");
            // Same defensive clear initialization() does: a run killed
            // mid-walk can leave this set, which reduces the CCS to cleanUp().
            set_property("_utsPearlFarm", "false");
            // A leaked re-aim flag would screech at the next fight instead.
            set_property("_utsScreechReaim", "false");
            set_property("_utsSpadeLasso", "false");
            // The screech rundown fights through the CCS, and screechRundown()
            // hands it _utsPearlFarm to reduce it to plain kills.
            write_ccs(to_buffer("consult UnderTheSeaCCS.ash \n abort"), "temp");
            set_ccs("temp");
            set_property("battleAction", "custom combat script");
            print("Starting UnderTheSea (postloop only)");
            if (lockFamiliar)
                print("Keeping " + my_familiar() + " out; no familiar switches.", "blue");
            usePilsners();
            prepCodpiece(false);
            screechRundown();
            pearlFarm();
            prepCodpiece(true);
            if (get_property("uts_postloopCommand") != "")
                cli_execute(get_property("uts_postloopCommand"));
        } finally {
            set_property("choiceAdventureScript", choiceStorage);
            set_property("betweenBattleScript", betweenBattleStorage);
            set_property("afterAdventureScript", afterAdventureStorage);
            set_ccs(CCSStorage);
            print("Ending UnderTheSea");
        }
        return;
    }
    try {
        set_property("choiceAdventureScript", "UnderTheSea_Choice.ash");
        set_property("betweenBattleScript", "");
        set_property("afterAdventureScript", "");
        set_property("mpAutoRecoveryItems", get_property("mpAutoRecoveryItems")+";magical mystery juice;doc galaktik's invigorating tonic");
        // c2t_megg clears choiceAdventureScript for the span of its egg
        // fights, so the Force's follow-up choice must also be answerable
        // from the property alone.
        set_property("choiceAdventure1387", "3");
        print("Starting UnderTheSea");
        initialization();
        seaMonkees();
    } finally {
        set_property("choiceAdventureScript", choiceStorage);
        set_property("betweenBattleScript", betweenBattleStorage);
        set_property("afterAdventureScript", afterAdventureStorage);
        set_property("choiceAdventure1387", choice1387Storage);
        set_property("mpAutoRecoveryItems", mpAutoRecoveryItemsStorage);
        visit_url("showclan.php?whichclan="+clanID+"&action=joinclan&confirm=on");
        set_ccs(CCSStorage);
        print("Ending UnderTheSea");
    }
}
