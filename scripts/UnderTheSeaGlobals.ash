since r29402;
import <seedfinder/seedfinder.ash>;
// ─── GLOBALS ──────────────────────────────────────────────────────────────────   
    int pearlsDoneToday;
    string boss,modes;
    string choiceStorage = get_property("choiceAdventureScript");
    string betweenBattleStorage = get_property("betweenBattleScript");
    string afterAdventureStorage = get_property("afterAdventureScript");
    string CCSStorage = get_property("customCombatScript");
    string mpAutoRecoveryItemsStorage = get_property("mpAutoRecoveryItems");
    int clanID = get_clan_id();
    if (CCSStorage == "temp") CCSStorage = "default";
    string choice1387Storage = get_property("choiceAdventure1387");

    // "UnderTheSea -keepfam" (or -100fam) sets this: the familiar out at the start stays out 
    // for the whole run. Every familiar switch goes through switchFamiliar(),
    // which then refuses any change and reports false, so callers that check
    // the result fall back as if the familiar were missing.
    boolean lockFamiliar = false;
    boolean switchFamiliar(familiar fam) {
        if (lockFamiliar)
            return fam == my_familiar();
        return use_familiar(fam);
    }
    boolean canUseFamiliar(familiar fam) {
        if (lockFamiliar)
            return fam == my_familiar();
        return have_familiar(fam);
    }
    string [stat] pearlRes = {
        $stat[mysticality]: "hot res",
        $stat[moxie]:       "sleaze res",
        $stat[muscle]:      "spooky res"
    };
    location [stat] pearlLoc = {
        $stat[mysticality]: $location[The Marinara Trench],
        $stat[moxie]:       $location[The Dive Bar],
        $stat[muscle]:      $location[Anemone Mine]
    };
    string [stat] questProp = {
        $stat[mysticality]: "questG07Myst",
        $stat[moxie]:       "questG08Moxie",
        $stat[muscle]:      "questG09Muscle"
    };
    location [stat] questLoc = {
        $stat[mysticality]: $location[The Haunted Pantry],
        $stat[moxie]:       $location[The Sleazy Back Alley],
        $stat[muscle]:      $location[The Outskirts of Cobb's Knob]
    };
    stat ps = my_primestat();
    int [item] pasta_prices;
    foreach it in $items[Frutti di Scatoletta,Pesto alla Marziano,Arrattabbattabiata,Orzo di Riso,Pasta Grimavera,Linguini Ubriacapa,Gnocci Domani,Formica e Pepe,Tubetto Gelatto]{
        pasta_prices[it] = mall_price(it);
    }
// ─── UTILITY HELPERS ────────────────────────────────────────────────────────
    int count_substring(string text, string sub) {
        int count = 0;
        int pos = 0;
        while (true) {
            pos = index_of(text, sub, pos);
            if (pos == -1) break;
            count += 1;
            pos += length(sub);
        }
        return count;
    }

    boolean contains_text_in_array(string [int] map1, string str) {
        foreach num in map1 {
            if (contains_text(map1[num], str))
                return true;
        }
        return false;
    }

    
    void use_if_have_skill(string page_text, skill sk) {
        if (contains_text(page_text, to_string(sk)))
            use_skill(sk);
    }

    boolean have_item(item it) {
        if (available_amount(it) > 0 || storage_amount(it) > 0)
            return true;
        foreach fam in $familiars[] {
            if (have_familiar(fam) && familiar_equipped_equipment(fam) == it)
                return true;
        }
        return false;
    }

    // True for monsters mafia's data tags FREE, plus the time cop, which it does not tag.
    boolean free_monster(monster mob) {
        if (mob == $monster[time cop])
            return true;
        foreach i, attr in split_string(mob.attributes, " ")
            if (attr == "FREE")
                return true;
        return false;
    }

    item effect_to_item(effect ef){
        if (contains_text(ef.default,"drink 1 ") || contains_text(ef.default,"chew 1 ")){
            return delete(to_buffer(ef.default),0,7).to_item();
        } else if (contains_text(ef.default,"eat 1 ") || contains_text(ef.default,"use 1 ")){
            return delete(to_buffer(ef.default),0,6).to_item();
        } else
            return $item[none];
    }

    int valueOfSpleen(){
        int value;
        if (!have_skill($skill[sweet synthesis]))
            value = 30*250*3 - (mall_price($item[Crimbo candied pecan])*2);
        else 
            value = get_property("valueOfAdventure").to_int() * 2.5 - mall_price($item[transdermal smoke patch]);
        return value;
    }

// Account states
    boolean highShiny() {
        return to_int(get_property("garbo_valueOfFreeFight")) > to_int(get_property("valueOfAdventure"));
    }

    boolean lowShiny() {
        return !have_item($item[2002 Mr. Store Catalog])
            && !have_item($item[cursed monkey's paw])
            && !have_item($item[august scepter]);
    }

    int count_summons(){
        int n;
        if (get_property("_photocopyUsed") == "false" && have_item($item[Clan VIP Lounge key]))
            n += 1;
        if (available_amount($item[combat lover's locket]) > 0){
            string [int] lockets = split_string(get_property("_locketMonstersFought"), ",");
            n += 3-count(lockets);
        }
        if (have_familiar($familiar[chest mimic]))
            n += floor($familiar[chest mimic].experience/200);
        return n;
    }

    // perilLocations is _perilLocations: ids of the zones the Peridot was used in today.
    boolean periledIn(string perilLocations, location loc){
        string [int] perilLoc = split_string(perilLocations,",");
        foreach num in perilLoc{
            if (perilLoc[num].to_int().to_location() == loc)
                return true;
        }
        return false;
    }

    boolean gotPeriled (location loc){
        return periledIn(get_property("_perilLocations"), loc);
    }

    // find_seeds() scans all seeds without nine bang potions or the Daily Dungeon rooms,
    // and aborts past 1000 matches, which the rooms alone pass without two dreadscroll clues.
    boolean seedfinderSafe(){
        boolean bangKnown = true;
        for i from 819 to 827
            if (get_property("lastBangPotion" + i) == "")
                bangKnown = false;
        if (bangKnown)
            return true;
        string rooms = get_property("dailyDungeonRooms");
        if (length(rooms) != 14)
            return false;
        for i from 0 to 13
            if (!contains_text("MDT_? ", char_at(rooms, i)))
                return false;
        string key = substring(rooms, 0, 4) + substring(rooms, 7, 9) + substring(rooms, 12, 14);
        for i from 0 to 7
            if (!contains_text("MDT", char_at(key, i)))
                return false;
        int clues;
        for x from 1 to 8
            if (to_int(get_property("dreadScroll" + x)) > 0)
                clues += 1;
        return clues >= 2;
    }

    // Empty while seedfinderSafe() is false.
    SeedData[int] knownSeeds(){
        SeedData[int] none;
        if (!seedfinderSafe())
            return none;
        return find_seeds();
    }

    int seedPoss(){
        SeedData[int] possibleSeeds=knownSeeds();
        return count(possibleSeeds);
    }

    boolean isKBandSushiEnough(){
        if (estimated_ascension_seed_possibilities( ) == 1)
            return true;
        SeedData[int] possibleSeeds=knownSeeds();
        if (count(possibleSeeds) == 0)
            return false;
        boolean [string] seen;
        foreach idx, seed in possibleSeeds {
            string key = seed.dreadscroll[3] + ":" + seed.dreadscroll[6];
            if (seen contains key)
                return false;
            seen[key] = true;
        }
        return true;
    }

    string [int, int] puzzleOutcomes;

    // Rebuilds the global outcomes map from "step,choice:outcome|..." in the pref.
    void puzzleBoxOutcomes() {
        clear(puzzleOutcomes);
        string pref = get_property("intriguingPuzzleBoxOutcomes");
        if (pref == "")
            return;
        foreach i, entry in split_string(pref, "\\|") {
            string [int] kv = split_string(entry, ":");
            if (count(kv) < 2)
                continue;
            string [int] key = split_string(kv[0], ",");
            if (count(key) < 2)
                continue;
            puzzleOutcomes[key[0].to_int(), key[1].to_int()] = kv[1];
        }
    }

// Game Mechanics
    boolean pulledToday(item it) {
        string [int] pulledToday = split_string(get_property("_roninStoragePulls"), ",");
        if (contains_text_in_array(pulledToday, it.to_int().to_string()))
            return true;
        return false;
    }

    int reservedPulls(){
        int n;
        if (available_amount($item[mer-kin prayerbeads]) < 3 && !pulledToday($item[mer-kin prayerbeads]))
            n += 1;
        if (item_amount($item[sea cowbell]) < 3 && !pulledToday($item[sea cowbell]))
            n += 1;
        if (!lowShiny() && have_effect($effect[Jelly Combed]) == 0 && available_amount($item[comb jelly]) == 0 && !pulledToday($item[comb jelly]))
            n += 1;
        if (get_property("shubJigguwattDefeated") == "false" && item_amount($item[crayon shavings]) < 4
            && item_amount($item[null-day exploit]) == 0 && !pulledToday($item[null-day exploit]))
            n += 1;
        return n;
    }

    // Lets a pull nobody depends on be skipped without the over-limit prompt.
    boolean pullAffordable(item it) {
        return storage_amount(it) > 0 || mall_price(it) <= to_int(get_property("autoBuyPriceLimit"));
    }

    boolean pullSequence(item it) {
        // Out of ronin there are no pull limits, and retrieve_item can use the mall directly.
        if (can_interact())
            return retrieve_item(it);
        if (pulls_remaining() == 0)
            return false;
        if (!pulledToday(it)) {
            if (storage_amount(it) == 0){
                // Stops after a minute with no answer.
                if (mall_price(it) > to_int(get_property("autoBuyPriceLimit"))
                    && !user_confirm("Price of " + it + " exceeds autoBuyPriceLimit. Buy it anyway?", 60000, false))
                    abort("Price of " + it + " exceeds autoBuyPriceLimit. Pull it by hand or raise the limit.");
                if (!buy_using_storage(it)) {
                    print("Could not buy " + it + " to pull it.", "red");
                    return false;
                }
            }
            return take_storage(1, it);
        }
        return false;
    }

// ─── FISHY ───────────────────────────────────────────────────────────────────
    // One pull of Fishy and its turns, best first after the sardines and wine.
    record fishySource {
        item it;
        int turns;
    };

    fishySource [int] fishySources = {
        new fishySource($item[Aldebaran sardines], 60),
        new fishySource($item[Centauri fish wine], 60),
        new fishySource($item[fish sauce], 30),
        new fishySource($item[cuppa Gill tea], 30),
        new fishySource($item[fish juice box], 20),
        new fishySource($item[shoo-fish pie], 20),
        new fishySource($item[sea jelly], 10),
    };

    // The least Fishy a run starts with, less the turns already played. Mid shiny runs have the pipe and Lutz too.
    int fishyNeed() {
        return max(0, (highShiny() ? 60 : lowShiny() ? 120 : 30) - turns_played());
    }

    // Fishy to pull up front, less the turns already played.
    int fishyGoal() {
        return max(fishyNeed(), (lowShiny() && !highShiny() ? 180 : 0) - turns_played());
    }

    // Storage meat one pull takes.
    int fishyCost(item it) {
        return storage_amount(it) > 0 ? 0 : mall_price(it);
    }

    // Not pulled today, and in Hagnk's or for sale within autoBuyPriceLimit and the meat in storage.
    boolean fishyPullOpen(item it) {
        return !pulledToday(it) && (storage_amount(it) > 0
            || (mall_price(it) > 0 && pullAffordable(it) && mall_price(it) <= my_storage_meat()));
    }

    // The legendary pasta to eat before the sardines: one held, else one in Hagnk's, else the cheapest to buy.
    item fishyPasta() {
        item pick = $item[none];
        int best;
        foreach it in pasta_prices
            if (item_amount(it) > 0)
                return it;
        foreach it, price in pasta_prices {
            if (!fishyPullOpen(it))
                continue;
            int cost = storage_amount(it) > 0 ? 0 : price;
            if (pick == $item[none] || cost < best) {
                pick = it;
                best = cost;
            }
        }
        return pick;
    }

    // Turns of Fishy running and held, plus what today's pulls can still add when reach is true.
    // The sardines count double behind a legendary pasta.
    int fishyTurns(boolean reach) {
        int pulls = reach ? pulls_remaining() : 0;
        int meat = my_storage_meat();
        int turns = have_effect($effect[Fishy]);
        foreach num, fs in fishySources {
            if (item_amount(fs.it) == 0) {
                if (pulls < 1 || !fishyPullOpen(fs.it) || fishyCost(fs.it) > meat)
                    continue;
                pulls -= 1;
                meat -= fishyCost(fs.it);
            }
            turns += fs.turns;
            if (fs.it != $item[Aldebaran sardines])
                continue;
            item pasta = fishyPasta();
            if (pasta == $item[none] || (item_amount(pasta) == 0 && (pulls < 1 || fishyCost(pasta) > meat)))
                continue;
            if (item_amount(pasta) == 0) {
                pulls -= 1;
                meat -= fishyCost(pasta);
            }
            turns += fs.turns;
        }
        return turns;
    }

    // What each Fishy source is and why it can't be had, for the stop messages.
    string fishyReport() {
        string out;
        foreach num, fs in fishySources {
            string state;
            if (item_amount(fs.it) > 0)
                state = "held";
            else if (pulledToday(fs.it))
                state = "pulled today";
            else if (storage_amount(fs.it) > 0)
                state = "in Hagnk's";
            else if (mall_price(fs.it) <= 0)
                state = "not for sale";
            else
                state = mall_price(fs.it) + " meat" + (pullAffordable(fs.it) ? "" : ", over the limit");
            out += (out == "" ? "" : "; ") + fs.it + " (" + fs.turns + " turns): " + state;
        }
        return out + ". autoBuyPriceLimit is " + get_property("autoBuyPriceLimit") + ", storage holds " + my_storage_meat()
            + " meat, " + pulls_remaining() + " pulls left.";
    }

    // Before the first storage pull: stops a run that can't get enough Fishy today. High and low shiny runs,
    // which live on pulled Fishy, also pull it now.
    void secureFishy() {
        if (my_path().id != 55 || get_property("questS02Monkees") != "unstarted")
            return;
        int need = fishyNeed();
        string fix = " Raise autoBuyPriceLimit, put more meat in Hagnk's, or pull Fishy by hand, then rerun. ";
        if (fishyTurns(true) < need)
            abort("Today's pulls reach " + fishyTurns(true) + " turns of Fishy and the run needs " + need
                + ", so no other pulls were made." + fix + fishyReport());
        if (!highShiny() && !lowShiny())
            return;
        foreach num, fs in fishySources {
            if (fishyTurns(false) >= fishyGoal())
                break;
            if (item_amount(fs.it) == 0 && (!fishyPullOpen(fs.it) || !pullSequence(fs.it)))
                continue;
            item pasta = fs.it == $item[Aldebaran sardines] ? fishyPasta() : $item[none];
            if (pasta != $item[none] && item_amount(pasta) == 0 && !pullSequence(pasta))
                print("No legendary pasta to double the " + fs.it + ".", "red");
        }
        if (fishyTurns(false) < need)
            abort("Only " + fishyTurns(false) + " turns of Fishy were secured and the run needs " + need
                + ", so the other pulls were not made." + fix + fishyReport());
        print(fishyTurns(false) + " turns of Fishy secured, " + fishyGoal() + " wanted.",
            fishyTurns(false) < fishyGoal() ? "red" : "blue");
    }

    // Organ room for a Fishy source, and the level it needs.
    boolean fishyRoom(item it) {
        return my_level() >= it.levelreq && fullness_limit() - my_fullness() >= it.fullness
            && inebriety_limit() - my_inebriety() >= it.inebriety && spleen_limit() - my_spleen_use() >= it.spleen;
    }

    // Eats, drinks, chews or uses one held Fishy source. True when Fishy went up.
    boolean useFishy(item it) {
        if (item_amount(it) == 0 || !fishyRoom(it))
            return false;
        int before = have_effect($effect[Fishy]);
        boolean used;
        if (it.fullness > 0)
            used = eatsilent(1, it);
        else if (it.inebriety > 0) {
            if (have_skill($skill[The Ode to Booze]) && have_effect($effect[Ode to Booze]) == 0
                && !use_skill(1, $skill[The Ode to Booze]))
                print("No Ode to Booze for the " + it + ".", "blue");
            used = drinksilent(1, it);
        } else if (it.spleen > 0)
            used = chew(1, it);
        else
            used = use(1, it);
        if (!used)
            print("Couldn't use the " + it + " for Fishy.", "red");
        return have_effect($effect[Fishy]) > before;
    }

    // Sardines, pulled if need be, behind a legendary pasta that doubles them. No pasta is spent without them.
    boolean eatSardines() {
        item sardines = $item[Aldebaran sardines];
        if (!fishyRoom(sardines) || (item_amount(sardines) == 0
            && (!fishyPullOpen(sardines) || !pullSequence(sardines))))
            return false;
        item pasta = fullness_limit() - my_fullness() > sardines.fullness ? fishyPasta() : $item[none];
        if (pasta != $item[none] && (item_amount(pasta) > 0 || pullSequence(pasta)) && !eatsilent(1, pasta))
            print("Couldn't eat the " + pasta + " before the " + sardines + ".", "red");
        return useFishy(sardines);
    }

    // The first held Fishy source with organ room.
    boolean heldFishy() {
        foreach num, fs in fishySources
            if (useFishy(fs.it))
                return true;
        return false;
    }

    // Any Fishy source left to pull, whatever the pull reserve.
    boolean lastFishy() {
        if (heldFishy())
            return true;
        foreach num, fs in fishySources
            if (fishyRoom(fs.it) && fishyPullOpen(fs.it) && pullSequence(fs.it) && useFishy(fs.it))
                return true;
        return false;
    }

    void getLucky() {
        if (have_effect($effect[Lucky!]) > 0)
            return;
        if (have_skill($skill[Aug. 2nd: Find an Eleven-Leaf Clover Day])
            && get_property("_aug2Cast") == "false"
            && to_int(get_property("_augSkillsCast")) < 5) {
            use_skill($skill[Aug. 2nd: Find an Eleven-Leaf Clover Day]);
            if (have_effect($effect[Lucky!]) > 0)
                return;
        }
        if (available_amount($item[heartstone]) > 0 && get_property("heartstoneLuckUnlocked") == true && get_property("_heartstoneLuckUsed") == false) {
            use_skill($skill[Heartstone: %luck]);
            if (have_effect($effect[Lucky!]) > 0)
                return;
        }
        if (!use(1, $item[11-leaf clover]))
            abort("Could not get an 11-leaf clover. The hermit may be out today, and buying from him needs autoSatisfyWithCoinmasters = true.");
    }

// Low roll of Saucegeyser in the worn gear, crits and lanterns aside.
    int geyserLowRoll() {
        float flat = numeric_modifier("Spell Damage")
            + max(numeric_modifier("Hot Spell Damage"), numeric_modifier("Cold Spell Damage"));
        float base = 60 + floor(0.4 * my_buffedstat($stat[mysticality])) + flat;
        return floor(base * (1 + numeric_modifier("Spell Damage Percent") / 100));
    }

// Progress tracker
    void step(string msg) {
        print("UTS: " + msg, "blue");
    }

// ─── EQUIPMENT AND OUTFIT HELPERS ───────────────────────────────────────────
        void codpiece(string input) {
        if (!have_item($item[The Eternity Codpiece]))
            return;
        if (input == "none") {
            string verify = visit_url("inventory.php?action=docodpiece");
            if (!contains_text(verify, " mounted in slot #"))
                return;
            for slots from 1 to 5 {
                if (contains_text(verify," Empty slot #" + slots )){
                    continue;
                } else {
                    visit_url("choice.php?whichchoice=1588&option=2&which=" + slots);
                }
            }
        } else {
            string [int] slots = split_string(input, ",");
            foreach num in slots {
                if (have_equipped(slots[num].to_item()))
                    cli_execute("unequip " + slots[num].to_item());
                if (item_amount(to_item(slots[num])) == 0 ){
                    slots[num] = "";
                    continue;
                }
                print("Inserting "+ to_item(slots[num]) + " into Codpiece");
                visit_url("inventory.php?action=docodpiece");
                visit_url("choice.php?whichchoice=1588&option=1&which=" + (num + 1)
                    + "&iid=" + to_int(to_item(slots[num])));
                visit_url("main.php");
            }
            string verify = visit_url("inventory.php?action=docodpiece");
            foreach num in slots {
                if (slots[num] == "")
                    continue;
                if (!contains_text(verify, to_item(slots[num]) + " mounted in slot #" + (num + 1)))
                    abort("Codpiece slot incorrect");
            }
        }
        cli_execute("refresh inv");
    }

    // Return equip text or empty if unavailable.
    string if_equip(item it) {
        if ($items[baseball diamond, peridot of peril, heartstone, blood cubic zirconia] contains it)
            codpiece("none");
        if (it == $item[none] || available_amount(it) == 0)
            return "";
        else
            return it.to_string() + ",";
    }

    string bathysphere(item it) {
        if (!my_familiar().underwater && have_effect($effect[driving waterproofly]) == 0)
            return "little bitty bathysphere,";
        if (it != $item[none])
            return if_equip(it);
        return "";
    }

    boolean badMaxString(string str){
        foreach c in $strings[\,,0,1,2,3,4,5,6,7,8,9] {
            if (contains_text(str, c))
                return true;
        }
        return false;
    }

    string seaOutfit() {
        foreach str in $strings[Crappy Mer-kin Disguise,
            Mer-kin Gladiatorial Gear, Mer-kin Scholar's Vestments] {
            if (have_outfit(str))
                return str;
        }
        return "";
    }

    item divingHelmet() {
        foreach it in $items[Mer-kin gladiator mask,
            Mer-kin scholar mask, crappy Mer-kin mask, aerated diving helmet, Elf Guard SCUBA tank] {
            if (item_amount(it) > 0 || have_equipped(it))
                return it;
        }
        return $item[none];
    }

    item tailpiece() {
        item it;
        foreach ite in $items[Mer-kin gladiator tailpiece,
            Mer-kin scholar tailpiece, crappy Mer-kin tailpiece, teflon swim fins] {
            if (item_amount(ite) > 0 || have_equipped(ite)){
                it = ite;
                break;
            }
        }
        return it;
    }

    void equipSwimTrunks(){
        if (have_effect($effect[driving waterproofly]) > 0)
            return;
        if (my_path().id == 55){
            equip($item[really, really nice swimming trunks]);
        } else if (my_path().id == 0){
            equip($item[Elf Guard SCUBA tank]);
        }
    }

    void buyScholarGear() {
        if (available_amount($item[Mer-kin scholar mask]) == 0
            && !have_equipped($item[Mer-kin scholar mask])) {
            equip($slot[hat], $item[none]);
            equipSwimTrunks();
            buy($coinmaster[Grandma Sea Monkey],1,$item[Mer-kin scholar mask]);
        }
        if (available_amount($item[Mer-kin scholar tailpiece]) == 0
            && !have_equipped($item[Mer-kin scholar tailpiece])) {
            equip($slot[pants], $item[none]);
            equipSwimTrunks();
            buy($coinmaster[Grandma Sea Monkey],1,$item[Mer-kin scholar tailpiece]);
        }
    }

    int baseballPlayers(){
        string [int] lineup = split_string(get_property("baseballTeam"), ",");
        int players;
        foreach num in lineup { players = num + 1; }
        return players;
    }
    string baseball_equip(){
        if (baseballPlayers() < 9 && !highShiny())
            return if_equip($item[baseball diamond]);
        return "";
    }

    void yellowRayPrep(){
        if (have_effect($effect[everything looks yellow]) == 0){
            if (available_amount($item[jurassic parka]) > 0)
                cli_execute("parka dilophosaur; equip jurassic parka");
        else if (have_item($item[April Shower Thoughts shield]) && available_amount($item[spitball]) == 0 && item_amount($item[glob of wet paper]) > 0)
                create($item[spitball]);
        }
    }

    // Substat cost of a BCZ skill's next cast after `casts` casts today.
    int bczCostAt(int casts) {
        int cast = casts;
        if (cast == 12) return 420000;
        if (cast > 12) cast -= 1;
        int castMathFloor = floor(cast / 3);
        int castMathModulo = cast % 3;
        int substatBase;
        switch (castMathModulo) {
            case 0: substatBase = 11; break;
            case 1: substatBase = 23; break;
            case 2: substatBase = 37; break;
        }
        // Pattern: 11, 23, 37, 110, 230, 370, ... 13th cast handled separately but unreachable
        return substatBase * 10 ** ((cast < 12 || (cast > 12 && castMathModulo == 0))
            ? castMathFloor : castMathFloor + 1);
    }

    int BCZcost(string BCZskill) {
        return bczCostAt(to_int(get_property("_bcz" + BCZskill)));
    }

    // A lounge item needs the key in inventory and that item in the current clan.
    // Asking for a missing one is a mafia abort that no capture clears, so check first.
    boolean loungeHas(string image) {
        if (item_amount($item[Clan VIP Lounge key]) == 0)
            return false;
        return contains_text(visit_url("clan_viplounge.php"), image);
    }

    // Assert your Authority needs all three props worn at once. Same test
    // tempEquipment() applies, so a true here means it can dress them.
    boolean sheriffOutfit() {
        foreach it in $items[Sheriff moustache, Sheriff badge, Sheriff pistol]
            if (available_amount(it) == 0)
                return false;
        return true;
    }

    // Quest items worth a turn to claim off a dolphin. A theft is a drop that
    // missed, so the whistle is a second chance, not damage control.
    boolean [item] whistleWorthy = $items[Mer-kin prayerbeads, Mer-kin healscroll,
        Mer-kin lockkey, Mer-kin hallpass, Mer-kin cheatsheet, Mer-kin bunwig,
        rusty rivet, rusty porthole, rusty broken diving helmet, sea leather,
        sea cowbell, sea lasso];

    // Charges cap at seaPoints, and one in Hagnk's is unusable in Ronin, so
    // possession is not readiness.
    boolean durableWhistleReady() {
        return item_amount($item[durable dolphin whistle]) > 0
            && to_int(get_property("_durableDolphinWhistleUsed"))
                < to_int(get_property("seaPoints"));
    }

    // Last theft reported and the words used, so a retry only speaks on a change.
    item dolphinSaid;
    string dolphinSaidWhy;

    // Sand dollars Big Brother is still owed: 13 for the black glass, 50 for
    // the damp old boot. Only the surplus buys whistles.
    int sandDollarsOwed() {
        int n;
        if (available_amount($item[black glass]) == 0)
            n += 13;
        // Against "true" so an unread preference reserves rather than releases.
        if (get_property("dampOldBootPurchased") != "true")
            n += 50;
        // Bootstraps smith into the teflon swim fins, a tailpiece option.
        if (tailpiece() == $item[none]
            && available_amount($item[waterlogged bootstraps]) == 0)
            n += 10;
        return n;
    }

    // Names what an unbounded zone loop is waiting for, every ten turns past the
    // mark. Call before adv(): the modifiers read are whatever is worn.
    void zoneStall(string waitingFor, item gate, location zone, int spent, int mark) {
        if (spent < mark || (spent - mark) % 10 != 0)
            return;
        string why;
        if (gate == $item[none])
            why = (turns_until_forced_noncombat(zone) < 0
                    ? "no forced noncombat here"
                    : "forced noncombat in " + turns_until_forced_noncombat(zone)
                        + " turns")
                + ", combat rate " + round(combat_rate_modifier()) + "%";
        else
            why = gate + " x" + item_amount(gate) + ", item "
                + round(numeric_modifier("Item Drop")) + "% against this zone's "
                + round(numeric_modifier("Loc:" + to_string(zone),
                    "Item Drop Penalty")) + "%";
        print(spent + " turns in " + zone + " still waiting on " + waitingFor
            + ": " + why + ".", "red");
    }

    // Daily cap on the Boots' free runaways: buffed weight / 5, rounded down.
    int bootsRunaways() {
        return (familiar_weight($familiar[Pair of Stomping Boots]) + weight_adjustment()) / 5;
    }

    // Sheriff props only where the CCS free-kills with drop=false, and while Assert has casts left.
    boolean sheriffPropsFor(location loc, int assertCasts, boolean outfit) {
        return assertCasts < 3 && outfit
            && (loc == $location[mer-kin gymnasium] || loc == $location[the caliginous abyss]);
    }

    // Free-kill gear for a fight in loc.
    string freeKill(location loc) {
        if (have_effect($effect[everything looks red]) == 0 && available_amount($item[everfull dart holster]) > 0)
            return if_equip($item[everfull dart holster]);
        if (highShiny() && my_familiar() != $familiar[Sword of S Words] && have_effect($effect[everything looks yellow]) == 0
            && available_amount($item[jurassic parka]) > 0){
            modes = "parka dilophosaur";
            return if_equip($item[jurassic parka]);
        }
        if (highShiny())
            return "";
        if (sheriffPropsFor(loc, to_int(get_property("_assertYourAuthorityCast")), sheriffOutfit()))
            return "Sheriff moustache,Sheriff badge,Sheriff pistol,";
        if (to_int(get_property("_chestXRayUsed")) < 3 && available_amount($item[Lil' Doctor&trade; bag]) > 0)
            return "Lil' Doctor™ bag,";
        if ((my_basestat($stat[submoxie]) - 22500) > BCZcost("SweatBulletsCasts"))
            return if_equip($item[blood cubic zirconia]);
        return "";
    }

    string freeKill() {
        return freeKill(my_location());
    }

    string freeRun() {
        if (have_effect($effect[Everything Looks Green]) == 0 && available_amount($item[spring shoes]) > 0)
            return if_equip($item[spring shoes]);
        if (available_amount($item[greatest american pants]) > 0 && (get_property("_navelRunaways").to_int() < 3 || (get_property("_navelRunaways").to_int() < 10 && highShiny())) && have_effect($effect[driving waterproofly]) > 0)
            return if_equip($item[greatest american pants]);
        if (available_amount($item[V for vivala mask]) > 0 && get_property("_vmaskBanisherUsed") == false)
            return if_equip($item[V for vivala mask]);
        if (available_amount($item[latte lovers member's mug]) > 0 && get_property("_latteBanishUsed") == false)
            return if_equip($item[latte lovers member's mug]);
        // Without Waterproofly the bathysphere's weight loss would leave the Boots unable to run.
        if (have_familiar($familiar[Pair of Stomping Boots]) && have_effect($effect[Driving Waterproofly]) > 0
            && bootsRunaways() > get_property("_banderRunaways").to_int()){
            switchFamiliar($familiar[Pair of Stomping Boots]);
            return "";
        }
        return freeKill();
    }

    string inkBladderGetup(){
        switchFamiliar($familiar[peace turkey]);
        return "spring shoes,June cleaver,"+ if_equip($item[kol con 13 snowglobe]);
    }

    // The bag's Reflex Hammer for the guild test, once Spring Away can't end the fight.
    string reflexGear() {
        if (to_int(get_property("_reflexHammerUsed")) >= 3
            || (have_effect($effect[Everything Looks Green]) == 0 && available_amount($item[spring shoes]) > 0))
            return "";
        return if_equip($item[Lil' Doctor&trade; bag]);
    }

    string delay(){
        if (have_item($item[Kramco Sausage-o-Matic&trade;]) && !highShiny())
            return if_equip($item[Kramco Sausage-o-Matic&trade;]) + freeRun();
        else if (highShiny() && have_item($item[cursed magnifying glass]) && get_property("cursedMagnifyingGlassCount").to_int() < 13)
            return if_equip($item[cursed magnifying glass]) + freeRun();
        return freeRun();
    }

    int [int] mobiusEncounters = {
        0:0,
        1:4,
        2:7,
        3:13,
        4:19,
        5:25,
        6:31,
        7:41,
        8:41,
        9:41,
        10:41,
        11:41,
        12:51,
        13:51,
        14:51,
        15:51,
        16:51,
        17:76,
        18:76,
        19:76,
        20:76
    };

    boolean MobiusNCReady(){
        if (total_turns_played( ) > get_property("_lastMobiusStripTurn").to_int() + mobiusEncounters[get_property("_mobiusStripEncounters").to_int()])
            return true;
        return false;
    }

    boolean slotsHold(item [slot] selection, item it) {
        foreach sl in selection
            if (selection[sl] == it)
                return true;
        return false;
    }

    // Slots for a comma-separated item list. An accessory takes acc1, else the first free of acc2
    // and acc3, else it is dropped. The maximizer forces one copy per item, so a repeat takes no slot.
    item [slot] equipSlots(string itemInput, boolean doubleFist, boolean reserveMobius) {
        string [int] itemMap = split_string(itemInput, ",");
        item [slot] equipmentSelection;
        foreach str in itemMap{
            if (itemMap[str] == "")
                continue;
            if (to_item(itemMap[str]) == $item[none]){
                print("String to item mismatch, item is " + itemMap[str] + ", notify fart scauce","red");
                continue;
            }
            // Gear the route only wants when owned. In storage it is left off, not a missing item.
            if ($items[navel ring of navel gazing, backup camera, Lil' Doctor&trade; bag, mchugelarge left ski] contains to_item(itemMap[str])
                && available_amount(to_item(itemMap[str])) == 0) {
                print("Not wearing " + itemMap[str] + ": it isn't on hand.", "blue");
                continue;
            }
            boolean held = slotsHold(equipmentSelection, to_item(itemMap[str]));
            if (!held && equipmentSelection[itemMap[str].to_item().to_slot()] == $item[none]){
                equipmentSelection[itemMap[str].to_item().to_slot()] = itemMap[str].to_item();
                if (to_slot(to_item(itemMap[str])) == $slot[weapon] && weapon_hands(to_item(itemMap[str])) > 1){
                    if (equipmentSelection[$slot[off-hand]] != $item[none])
                        print("Dropping " + equipmentSelection[$slot[off-hand]] + ": " + itemMap[str] + " needs both hands.", "red");
                    equipmentSelection[$slot[off-hand]] = to_item(itemMap[str]);
                }
                continue;
            }
            if (!held && to_slot(to_item(itemMap[str])) == $slot[weapon] && doubleFist){
                if (equipmentSelection[$slot[off-hand]] == $item[none]){
                    equipmentSelection[$slot[off-hand]] = itemMap[str].to_item(); 
                    continue;
                }
            }
            if (!held && to_slot(to_item(itemMap[str])) == $slot[acc1]){
                foreach sl in $slots[acc2,acc3]{
                    if (equipmentSelection[sl] == $item[none]){
                        equipmentSelection[sl] = itemMap[str].to_item(); 
                        break;
                    }
                }
            }
            if (reserveMobius && !slotsHold(equipmentSelection, $item[M&ouml;bius ring])){
                if (equipmentSelection[$slot[acc3]] == $item[none])
                    equipmentSelection[$slot[acc3]] = $item[M&ouml;bius ring];
            }
        }
        return equipmentSelection;
    }

    void tempEquipment(string maximizerInput, string itemInput){
        if (have_equipped($item[Elf Guard SCUBA tank]))
            cli_execute("unequip Elf Guard SCUBA tank");
        item [slot] equipmentSelection = equipSlots(itemInput,
            have_skill($skill[Double-Fisted Skull Smashing]),
            highShiny() && MobiusNCReady() && available_amount($item[M&ouml;bius ring]) > 0);
        foreach slo in equipmentSelection{
            if (slo == $slot[off-hand] && equipmentSelection[slo] == equipmentSelection[$slot[weapon]])
                continue;
            if (available_amount(equipmentSelection[slo]) == 0)
                abort("Missing " + equipmentSelection[slo]);
            if (badMaxString(to_string(equipmentSelection[slo])))
                maximizerInput += ", equip [" + to_int(equipmentSelection[slo]) + "]";
            else
                maximizerInput += ", equip " + equipmentSelection[slo];
        }
        if (!maximize(maximizerInput, false))
            abort("Maximizer failed");
        if (modes != "")
            cli_execute(modes);
    }

// Quest Related Functions
    string adjacentCaverns(int x_coor, int y_coor) {
        buffer buf;
        int [int] nums = {
            0: (8 * y_coor) + (x_coor - 1),
            1: (8 * y_coor) + (x_coor + 1),
            2: (8 * (y_coor - 1)) + x_coor,
            3: (8 * (y_coor + 1)) + x_coor
        };
        foreach i in nums {
            matcher m = create_matcher(
                "#" + nums[i] + "<img src=\"[^\"]*/([^\"]+)\\.gif\"",
                get_property("mineLayout3")
            );
            if (m.find())
                append(buf, to_string(m.group(1)));
        }
        return to_string(buf);
    }

    string oreSquare(int x_coor, int y_coor){
        buffer buf;
        int nums = (8 * y_coor) + (x_coor);
        matcher m = create_matcher(
            "#" + nums + "<img src=\"[^\"]*/([^\"]+)\\.gif\"",
            get_property("mineLayout3")
        );
        if (m.find())
            append(buf, to_string(m.group(1)));
        return to_string(buf);
    }

    int mineNum(){
        int num, x_coor, y_coor;
        string itzmine = visit_url("mining.php?mine=3");
        matcher mining_spot = create_matcher(
            "Promising Chunk of Wall \\((\\d+),(\\d+)\\)", itzmine);

        // Try preferred spots first
        foreach str in $strings[(3\,6),(3\,5),(3\,4),(3\,3),(3\,2),(2\,2),(4\,2),(5\,2)] {
            if (!contains_text(itzmine, "Open Cavern " + str)){
                matcher open_spot = create_matcher("(\\d),(\\d)", str);
                if (open_spot.find()) {
                    x_coor = to_int(open_spot.group(1));
                    y_coor = to_int(open_spot.group(2));
                    num = (8 * y_coor) + x_coor;
                    break;
                }
            }
        }

        // Fall back to promising chunks not near bad ore
        if (num == 0) {
            while (mining_spot.find()){
                x_coor = to_int(mining_spot.group(1));
                y_coor = to_int(mining_spot.group(2));
                string adj = adjacentCaverns(x_coor, y_coor);
                if (y_coor >= 4 || contains_text(adj, "velcroore") || contains_text(adj, "vinylore"))
                    continue;
                num = (8 * y_coor) + x_coor;
                break;
            }
        }

        // Fall back 2 that I see sometimes
        if (num == 0) {
            mining_spot.reset();
            while (mining_spot.find()){
                x_coor = to_int(mining_spot.group(1));
                y_coor = to_int(mining_spot.group(2));
                if (x_coor == 1 && y_coor == 2 && oreSquare(2,2) == oreSquare(3,2)){
                    num = (8 * y_coor) + x_coor;
                    break;
                } else if (x_coor == 6 && y_coor == 2 && oreSquare(5,2) == oreSquare(4,2)){
                    num = (8 * y_coor) + x_coor;
                    break;
                }
            }
        }

        // Last resort: any promising chunk not too deep
        if (num == 0) {
            mining_spot.reset();
            while (mining_spot.find()){
                x_coor = to_int(mining_spot.group(1));
                y_coor = to_int(mining_spot.group(2));
                if (y_coor >= 4) continue;
                num = (8 * y_coor) + x_coor;
                break;
            }
        }
        if (num == 0)
            abort("Generic mining did not find teflon ore, mine manually. TIP: the ores show up in adjacent veins of 5.");
        return num;
    }

// ─── MINE SOLVER ──────────────────────────────────────────────────────────────
// ASH port of minesolver.ts. A wall is 6x6 with 12 ore in rows 1-4: one 4-cell connected
// vein each of teflon, velcro and vinyl, plus 7 or 8 duds (cave-ins, meat, aquamarine)
// among the other 24 squares. Every vein placement that fits what we have seen is weighed,
// and we dig the exposed square with the best teflon odds, counting what it leads to.
// Cell index is (row-1)*6 + (col-1), row 1 the top; KoL's square number is row*8 + col.
// Rows 1-4 fit in a 24-bit mask.

record mineMasks {
    int twinkle;    // rows 1-4 twinkles still undug
    int blocked;    // rows 1-4 squares no ore can be on
    int teflon;
    int velcro;
    int vinyl;
    int unknown;    // rows 1-4 squares we cannot see into
    int knownDud;   // whole wall: undug twinkles plus dug duds
    int knownPlain; // whole wall: squares known to hold nothing
};

record veinFit {
    int mask;
    float weight;
    int covered;    // how many visible twinkles this vein accounts for
};

int [int] veinMasks;
int veinRow4Mask;

    // base^n for small non-negative n.
    float minePow(float base, int n){
        float r = 1.0;
        for i from 1 upto n
            r = r * base;
        return r;
    }

    // Set bits in a mask.
    int maskBits(int mask){
        int n;
        int m = mask;
        while (m != 0){
            m = m & (m - 1);
            n += 1;
        }
        return n;
    }

    // C(n, k), 0 outside the triangle.
    float mineChoose(int n, int k){
        if (k < 0 || n < 0 || k > n)
            return 0.0;
        float r = 1.0;
        for i from 1 upto k
            r = r * (n - k + i) / i;
        return to_float(round(r));
    }

    // The orthogonal neighbours of a cell on a cols x rows grid.
    int [int] mineNeighbors(int idx, int cols, int rows){
        int [int] out;
        int col = idx % cols;
        int row = idx / cols;
        if (col > 0) out[count(out)] = idx - 1;
        if (col < cols - 1) out[count(out)] = idx + 1;
        if (row > 0) out[count(out)] = idx - cols;
        if (row < rows - 1) out[count(out)] = idx + cols;
        return out;
    }

    // True when the cells of mask form one connected vein within rows 1-4.
    boolean veinConnected(int mask, int first){
        int seen = 1 << first;
        int [int] stack = {0: first};
        int top = 1;
        while (top > 0){
            top -= 1;
            int i = stack[top];
            foreach k, n in mineNeighbors(i, 6, 4){
                int bit = 1 << n;
                if ((mask & bit) != 0 && (seen & bit) == 0){
                    seen = seen | bit;
                    stack[top] = n;
                    top += 1;
                }
            }
        }
        return seen == mask;
    }

    // Fills veinMasks with every connected 4-cell vein in rows 1-4, once per session.
    void buildVeinMasks(){
        if (count(veinMasks) > 0)
            return;
        for i from 18 upto 23
            veinRow4Mask = veinRow4Mask | (1 << i);
        for a from 0 upto 20
            for b from a + 1 upto 21
                for c from b + 1 upto 22
                    for d from c + 1 upto 23{
                        int mask = (1 << a) | (1 << b) | (1 << c) | (1 << d);
                        if (veinConnected(mask, a))
                            veinMasks[count(veinMasks)] = mask;
                    }
    }

    // What each of the 36 squares looks like to us: unknown, twinkle, rock, dud, or an ore.
    // state is mafia's mineState3, layout its mineLayout3 (what each dug square held).
    string [int] mineObserve(string state, string layout, boolean detection){
        string [int] dug;
        matcher m = create_matcher("#(\\d+)<img src=\"[^\"]*/([a-z0-9]+)\\.gif\"", layout);
        while (m.find()){
            int which = to_int(m.group(1));
            int col = which % 8;
            int row = which / 8;
            if (row < 1 || row > 6 || col < 1 || col > 6)
                continue;
            string img = m.group(2);
            string content = "dud";
            if (contains_text(img, "teflon")) content = "teflon";
            else if (contains_text(img, "velcro")) content = "velcro";
            else if (contains_text(img, "vinyl")) content = "vinyl";
            dug[(row - 1) * 6 + (col - 1)] = content;
        }
        string [int] obs;
        for i from 0 upto 35{
            string ch = char_at(state, i);
            if (ch == "o"){
                obs[i] = (dug contains i) ? dug[i] : "rock";
            } else if (ch == "*"){
                obs[i] = "twinkle";
            } else {
                // A plain square is only known plain if a twinkle there would have shown.
                boolean exposed = detection || i / 6 == 5;
                foreach k, n in mineNeighbors(i, 6, 6)
                    if (char_at(state, n) == "o")
                        exposed = true;
                obs[i] = exposed ? "rock" : "unknown";
            }
        }
        return obs;
    }

    // Folds the observation into bitmasks and counts.
    mineMasks mineMasksOf(string [int] obs){
        mineMasks mk;
        foreach i, status in obs{
            int bit = i < 24 ? (1 << i) : 0;
            switch (status){
                case "twinkle":
                    mk.twinkle = mk.twinkle | bit;
                    mk.knownDud += 1;
                    break;
                case "dud":
                    mk.blocked = mk.blocked | bit;
                    mk.knownDud += 1;
                    break;
                case "rock":
                    mk.blocked = mk.blocked | bit;
                    mk.knownPlain += 1;
                    break;
                case "unknown":
                    mk.unknown = mk.unknown | bit;
                    break;
                case "teflon":
                    mk.teflon = mk.teflon | bit;
                    break;
                case "velcro":
                    mk.velcro = mk.velcro | bit;
                    break;
                case "vinyl":
                    mk.vinyl = mk.vinyl | bit;
                    break;
            }
        }
        return mk;
    }

    // Placements of one ore that fit the wall, with the row-4 prior (ore is rare there).
    veinFit [int] veinFits(string ore, mineMasks mk){
        int must;
        if (ore == "teflon") must = mk.teflon;
        else if (ore == "velcro") must = mk.velcro;
        else must = mk.vinyl;
        int forbidden = mk.blocked | ((mk.teflon | mk.velcro | mk.vinyl) ^ must);
        // Without detection an ore square may still be unknown; otherwise it must twinkle.
        int allowed = mk.twinkle | mk.unknown | must;
        veinFit [int] out;
        foreach k, mask in veinMasks{
            if ((mask & must) != must) continue;
            if ((mask & forbidden) != 0) continue;
            if ((mask & ~allowed) != 0) continue;
            veinFit f;
            f.mask = mask;
            f.weight = minePow(0.2, maskBits(mask & veinRow4Mask));
            f.covered = maskBits(mask & mk.twinkle);
            out[count(out)] = f;
        }
        return out;
    }

    // Ways the duds can sit when the three veins cover `covered` visible twinkles:
    // 8 duds (with the aquamarine) or 7, weighted evenly.
    float dudWays(mineMasks mk, int covered){
        int knownDuds = mk.knownDud - covered;
        int free = 36 - 12 - knownDuds - mk.knownPlain;
        return 0.5 * mineChoose(free, 8 - knownDuds) + 0.5 * mineChoose(free, 7 - knownDuds);
    }

    // P(teflon) for each of the 24 ore squares. Empty when no placement fits the wall.
    float [int] teflonPosterior(string [int] obs){
        buildVeinMasks();
        mineMasks mk = mineMasksOf(obs);
        veinFit [int] tFits = veinFits("teflon", mk);
        veinFit [int] vFits = veinFits("velcro", mk);
        veinFit [int] wFits = veinFits("vinyl", mk);
        float [int] ways;
        for c from 0 upto 12
            ways[c] = dudWays(mk, c);
        // The vinyl sum depends only on the teflon|velcro union, so it is kept per union.
        float [int, int] vinylSums;
        boolean [int] vinylDone;
        float [int] perCell;
        float mass = 0.0;
        foreach ti, t in tFits{
            float rest = 0.0;
            foreach vi, v in vFits{
                if ((v.mask & t.mask) != 0) continue;
                int both = t.mask | v.mask;
                if (!(vinylDone contains both)){
                    vinylDone[both] = true;
                    foreach wi, w in wFits
                        if ((w.mask & both) == 0)
                            vinylSums[both, w.covered] += w.weight;
                }
                float inner = 0.0;
                for cw from 0 upto 4{
                    float s = vinylSums[both, cw];
                    if (s == 0.0) continue;
                    inner += s * ways[t.covered + v.covered + cw];
                }
                rest += v.weight * inner;
            }
            if (rest == 0.0) continue;
            float weight = t.weight * rest;
            mass += weight;
            for i from 0 upto 23
                if ((t.mask & (1 << i)) != 0)
                    perCell[i] += weight;
        }
        float [int] teflon;
        if (mass <= 0.0)
            return teflon;
        for i from 0 upto 23
            teflon[i] = perCell[i] / mass;
        return teflon;
    }

    // The exposed undug square to dig, as KoL's square number, or 0 when no placement fits.
    // Greedy on P(teflon), with every other square's odds added at 0.5^(extra digs to reach it).
    int solvedMineSquare(string state, string layout, boolean detection){
        if (length(state) != 36)
            return 0;
        float [int] p = teflonPosterior(mineObserve(state, layout, detection));
        if (count(p) == 0)
            return 0;
        int best = -1;
        float bestScore;
        float bestP;
        for d from 0 upto 35{
            if (char_at(state, d) == "o") continue;
            boolean exposed = d / 6 == 5;
            foreach k, n in mineNeighbors(d, 6, 6)
                if (char_at(state, n) == "o")
                    exposed = true;
            if (!exposed) continue;
            // Digs needed to open each undug square by way of d.
            int [int] digs;
            digs[d] = 1;
            int [int] queue = {0: d};
            int head = 0;
            int tail = 1;
            while (head < tail){
                int i = queue[head];
                head += 1;
                foreach k, n in mineNeighbors(i, 6, 6){
                    if (char_at(state, n) == "o" || (digs contains n)) continue;
                    digs[n] = digs[i] + 1;
                    queue[tail] = n;
                    tail += 1;
                }
            }
            float score = 0.0;
            foreach s, steps in digs
                if (s < 24)
                    score += p[s] * minePow(0.5, steps - 1);
            float pd = d < 24 ? p[d] : 0.0;
            if (best < 0 || score > bestScore || (score == bestScore && pd > bestP)){
                best = d;
                bestScore = score;
                bestP = pd;
            }
        }
        if (best < 0)
            return 0;
        return 8 * (best / 6 + 1) + (best % 6 + 1);
    }

    // Next Anemone Mine square: the two fixed openers up column 3, then the solver,
    // then mineNum()'s fixed order if no vein layout fits the wall.
    int solvedMineNum(){
        visit_url("mining.php?mine=3");
        string state = get_property("mineState3");
        if (length(state) != 36)
            return mineNum();
        if (char_at(state, 32) != "o")
            return 51;  // (3,6)
        if (char_at(state, 26) != "o")
            return 43;  // (3,5)
        int which = solvedMineSquare(state, get_property("mineLayout3"), have_effect($effect[Object Detection]) > 0);
        if (which > 0)
            return which;
        print("No vein layout fits this wall; falling back to the fixed dig order.", "red");
        return mineNum();
    }

    int delevelers(){
        int n;
        foreach it in $items[Mer-kin mouthsoap,crayon shavings,table tennis ball,sea lasso,sea cowbell]
            if (item_amount(it) > 0)
                n += 1;
        return n;
    }

    void eatSushi(){
        string [item] sushi_map = {
            $item[beefy fish meat]:	        "beefy nigiri",
            $item[glistening fish meat]:	"glistening nigiri",
            $item[slick fish meat]:	        "slick nigiri"
        };
        foreach it in sushi_map{
            if (item_amount(it) > 0) {
                cli_execute("make " + sushi_map[it]);
                return;
            }
        }
    }

    boolean doneWithCowboy(){
        boolean bool = true;
        if (to_int(get_property("lassoTrainingCount")) + (3*item_amount($item[sea lasso])) < 23)
            bool = false;
        return bool;
    }

    boolean doneWithSeaCow(){
        boolean bool = true;
        if (item_amount($item[sea leather]) + available_amount($item[sea chaps]) + available_amount($item[sea cowboy hat]) < 2)
            bool = false;
        if (item_amount($item[sea cowbell]) < 3)
            bool = false;
        return bool;
    }

    void dreadSeedCheck(){
        if (!seedfinderSafe())
            return;
        if (seedPoss() == 1){
            for x from 1 to 8{
                if (get_property("dreadScroll" + x) == 0){
                    SeedData[int] possibleSeeds=knownSeeds();
                    foreach idx, seed in possibleSeeds 
                        set_property("dreadScroll" + x,possibleSeeds[idx].dreadscroll[x-1]);
                }
            }
        } else {
            print(seedPoss() + " possible seeds right now");
        }
    }

    boolean cheatsheetsNeeded() {
        return item_amount($item[mer-kin cheatsheet]) < 9
            && get_property("merkinVocabularyMastery") == "0";
    }

    int [item] HealingHP = {
        $item[sea gel]:500,
        $item[mer-kin healscroll]:300,
        $item[waterlogged scroll of healing]:250,
        $item[soggy used band-aid]:1000,
        $item[New Age healing crystal]:500
    };

    float trueHPPercent(){
        float n;
        n = round((my_maxhp() - numeric_modifier("maximum hp"))/(my_buffedstat($stat[muscle]) + 3)*100);
        n = n/100;
        return n;
    }

    int [int] YogHealingsNeeded = {
        0:21,
        1:5,
        2:3,
        3:1
    };

    int YogHealingsOwned(){
        int n;
        foreach it in $items[sea gel,mer-kin healscroll,waterlogged scroll of healing,soggy used band-aid,New Age healing crystal]{
            if (available_amount(it) > 0)
                n += 1;
        }
        return n;
    }

    boolean YogHpCheck(){
        int maxHeal = 1001;
        int n;
        // Same order yogHealing() throws them in. Iterating the HealingHP map
        // instead walks item id order, so when fewer healings are needed than
        // are owned, this counted items the fight never reaches.
        foreach it in $items[sea gel,mer-kin healscroll,waterlogged scroll of healing,soggy used band-aid,New Age healing crystal] {
            if (n >= (available_amount($item[mer-kin prayerbeads]) <= 3 ? YogHealingsNeeded[available_amount($item[mer-kin prayerbeads])] : 1))
                break;
            if (available_amount(it) > 0){
                if (HealingHP[it] < maxHeal)
                    maxHeal = HealingHP[it];
                n += 1;
            }
        }
        int predictedMus = round(30 * (1+(numeric_modifier("Muscle Percent")/100)))+numeric_modifier("Muscle");
        print ("Predicted Mus "+ predictedMus);
        int predictedHP = round((predictedMus+3)*trueHPPercent()) + numeric_modifier("maximum hp");
        print ("predicted HP " + predictedHP);
        if (predictedHP*0.9*2 > (predictedHP+maxHeal)){
            if (have_effect($effect[gummiheart]) > 0) {
                if (item_amount($item[soft green echo eyedrop antidote]) == 0
                    && pulls_remaining() > reservedPulls())
                    pullSequence($item[soft green echo eyedrop antidote]);
                if (item_amount($item[soft green echo eyedrop antidote]) > 0)
                    cli_execute("uneffect gummiheart");
            } else
                return false;
            if (have_effect($effect[gummiheart]) > 0)
                return false;
        }
        return true;
    }

//Non-equipment iotm related functions
    boolean parkaForceAvailable(){
        if (available_amount($item[jurassic parka]) > 0 && to_int(get_property("_spikolodonSpikeUses")) < 5)
            return true;
        return false;
    }

    boolean leftSkiAvailable(){
        if (available_amount($item[mchugelarge left ski]) > 0 && to_int(get_property("_mcHugeLargeAvalancheUses")) < 3)
            return true;
        return false;
    }

    boolean doSWord(){
        // -100fam: only worth planning around if the Sword is the locked familiar.
        if (lockFamiliar && my_familiar() != $familiar[Sword of S Words])
            return false;
        if (have_familiar($familiar[Sword of S Words]) && to_int(get_property("swordOfSWordsMonster")) == 776){
            if (highShiny() && item_amount($item[sea lasso]) < 7)
                return true;
            if (available_amount($item[closed-circuit pay phone]) == 0 && item_amount($item[sea lasso]) < 4)
                return true;
        }
        if (to_int(get_property("swordOfSWordsMonster")) == 763)
            return true;
        return false;
    }
    
    void useAutumnaton(){
        use($item[autumn-aton]);
        string [string] upgradeLocation = {
            "mid indoor":"rightleg1",
            "low underground":"leftleg1",
            "mid outdoor":"rightarm1",
            "low indoor":"leftarm1",
            "high underground":"collectionprow1"
        };
        string autumnOptions = visit_url("inv_use.php?" + my_hash() + "&which=3&whichitem=10954");
        int [int] locations;
        matcher m = create_matcher(
            "<option\\s+value=\"([0-9]+)\">\\s*([^<]+?)\\s*</option>",
            autumnOptions
        );

        int n;
        while (m.find()) {
            int id = to_int(m.group(1));
            string name = m.group(2);
            locations[n] = id;
            n += 1;
        }

        foreach key in locations {
            if (locations[key] == to_int($location[anemone mine]) && available_amount($item[mer-kin digpick]) == 0){
                cli_execute("autumnaton send anemone mine");
                return;
            }
        }
        foreach key in locations {
            if (locations[key] == to_int($location[Shadow Rift (The Misspelled Cemetary)])){
                cli_execute("autumnaton send Shadow Rift");
                return;
            }
        }
        foreach key in locations {
            string type = (to_location(locations[key]).difficulty_level + " " + to_location(locations[key]).environment);
            if (!contains_text(get_property("autumnatonUpgrades"),upgradeLocation[type]) && upgradeLocation[type] != ""){
                cli_execute("autumnaton send " + to_location(locations[key]));
                return;
            }
        }
        cli_execute("autumnaton send noob cave");
        return;
    }

    // Peridot monster for each zone.
    int [location] wantedMonster = {
        $location[An Octopus's Garden]:                 740,   // Neptune flytrap
        $location[The Wreck of the Edgar Fitzsimmons]:  745,   // unholy diver
        $location[The Sleazy Back Alley]:               159,
        $location[The Haunted Pantry]:                  145,
        $location[The Overgrown Lot]:                   1752,
        $location[The Coral Corral]:                    775,   // sea cow
        $location[The Marinara Trench]:                 763,
        $location[Anemone Mine]:                        765,
        $location[The Dive Bar]:                        768,
        $location[Cyberzone 1]:                         2458,
        $location[Mer-kin Library]:                     840,   // Mer-kin researcher
        $location[the mer-kin outpost]:                 773,
        $location[the caliginous abyss]:                1373,
        $location[mer-kin elementary school]:           838,   // Mer-kin teacher
        $location[The Outskirts of Cobb's Knob]:        152,
        $location[Madness Bakery]:                      1750
    };

// Something about cheatsheetsand peridot
int zoneTarget(location loc) {
    if (loc == $location[mer-kin elementary school] && cheatsheetsNeeded())
        return 852;   // Mer-kin monitor
    if (wantedMonster contains loc)
        return wantedMonster[loc];
    return 0;
}

boolean [monster] haveLocketMonster = get_locket_monsters();

// ─── FOURTH OF MAY COSPLAY SABER ──────────────────────────────────────────────
// Use the Force forfeits the win and burns no turn, so saberZone() only
// allows it where the loop is purely on an item count -- never where
// progress gates on wins or turns spent (the outpost lockkey).

boolean saberReady() {
    return available_amount($item[Fourth of May Cosplay Saber]) > 0
        && get_property("_saberForceUses").to_int() < 5;
}

// False in zones that gate progress on turns spent rather than on drops.
boolean saberZone(location loc) {
    return !($locations[The Mer-Kin Outpost] contains loc);
}

// Equip the saber only where a turn-free exit actually buys us something.
// Takes the target location explicitly because callers set equipment up
// before adv(), so my_location() is still the previous zone here.
string saberEquip(location loc) {
    if (saberReady() && saberZone(loc))
        return if_equip($item[Fourth of May Cosplay Saber]);
        return "";
}

// ─── DETERMINISTIC DIVER PLAN ─────────────────────────────────────────────────
// One Forced diver is a guaranteed 4 rivets + porthole + helmet (its whole
// payload is non-conditional), independent of item bonus.

// The rusty diving helmet takes 1 broken helmet + 1 porthole + 8 rivets, so
// a rivet count alone only settles the hunt under the Force plan, where one
// Forced diver delivers all three at once. Off that plan the three drops roll
// independently, and a dolphin can take any of them.
boolean diverPartsComplete() {
    // The craft consumes all three, so an assembled helmet is the done state.
    if (available_amount($item[rusty diving helmet]) > 0)
        return true;
    return item_amount($item[rusty rivet]) >= 8
        && item_amount($item[rusty porthole]) > 0
        && available_amount($item[rusty broken diving helmet]) > 0;
}

// The rivet hunt is live while nothing that fills the diving-helmet slot is
// owned.
boolean diverHuntActive() {
    if (diverPartsComplete())
        return false;
    return to_slot(divingHelmet()) != $slot[hat];
}

// Mirrors doneWithSeaCow() in UnderTheSea.ash, which parse order keeps out of
// reach of this file.
boolean seaCowNeeded() {
    if (item_amount($item[sea leather]) + available_amount($item[sea chaps])
        + available_amount($item[sea cowboy hat]) < 2)
        return true;
    if (item_amount($item[sea cowbell]) < 3)
        return true;
    return false;
}

// Underwater breathing that leaves the hat and pants slots to the lasso trainer.
boolean breathesWithTrainer() {
    foreach ef in $effects[Driving Waterproofly, Hyperoxygenated Blood, Mer-kinny Flavor,
        Oxygenated Blood, Pneumatic, Pumped Stomach, Really Deep Breath]
        if (have_effect(ef) > 0)
            return true;
    foreach it in $items[Elf Guard SCUBA tank, old SCUBA tank, makeshift SCUBA gear]
        if (available_amount(it) > 0 && can_equip(it))
            return true;
    return false;
}

// Path 55 trains the lasso in Outpost item-drop fights once both trainer pieces exist.
boolean outpostLassoTraining() {
    return my_path().id == 55 && !highShiny()
        && to_int(get_property("lassoTrainingCount")) < 20
        && get_property("merkinLockkeyMonster") == ""
        && item_amount($item[sea lasso]) > 0
        && available_amount($item[sea cowboy hat]) > 0 && can_equip($item[sea cowboy hat])
        && available_amount($item[sea chaps]) > 0 && can_equip($item[sea chaps])
        && breathesWithTrainer();
}

// ─── SPADE LASSO TRAINING ─────────────────────────────────────────────────────
// Spade skeletons are free fights inside the last zone, so a flooded Skeleton Store trains the lasso.
boolean skeletonStoreFlooded() {
    return get_property("_seadentWaveZone") == to_string($location[The Skeleton Store]);
}

// lastAdventure moves only on a real visit, where my_location() moves on an attempt.
boolean atSkeletonStore() {
    return get_property("lastAdventure") == to_string($location[The Skeleton Store]);
}

// Digs left today that training can still use, at 3 points a throw with the hat and chaps on.
int spadeLassoDigs() {
    int throws = ceil((20 - to_int(get_property("lassoTrainingCount"))) / 3.0);
    return max(0, min(throws, 11 - to_int(get_property("_archSpadeDigs"))));
}

// The spade replaces the pay phone's Rift training. uts_spadeLasso=true uses it with a phone too.
// A dry store needs two useful digs to be worth the trip and the wave.
boolean spadeLassoPlanned() {
    return my_path().id == 55 && !highShiny() && get_property("seahorseName") == ""
        && (available_amount($item[closed-circuit pay phone]) == 0 || get_property("uts_spadeLasso") == "true")
        && available_amount($item[Archaeologist's Spade]) > 0
        && available_amount($item[Monodent of the Sea]) > 0 && can_equip($item[Monodent of the Sea])
        && get_property("_utsSpadeLassoFailed") != "true"
        && (skeletonStoreFlooded() ? spadeLassoDigs() > 0
            : spadeLassoDigs() > 1 && get_property("_seadentWaveUsed") == "false"
                && get_property("uts_saveSeadentWave") != "true");
}

// ─── LEGENDARY ACORNDION ──────────────────────────────────────────────────────
boolean acorndionWorn() {
    return have_equipped($item[legendary acorndion]);
}

// One Outpost fight in the Acorndion plants a Refrain, so sea cows join the delay pool.
boolean acornOutpostWanted() {
    return my_path().id == 55
        && get_property("uts_acornOutpost") == "true"
        && available_amount($item[legendary acorndion]) > 0
        && (get_property("_utsAcornOutpost") == "" || get_property("_utsAcornOutpost") == "dressed")
        && seaCowNeeded()
        && $location[The Mer-Kin Outpost].turns_spent < 20
        && my_maxmp() >= 11;
}

// The fight acornOutpostDress() prepared, marked by plantAcorn() or acornBanish() at its start.
boolean acornPlantFight() {
    return acorndionWorn() && get_property("_utsAcornFight") != ""
        && get_property("_utsAcornFight") == get_property("_lastCombatStarted");
}

// CCS: casts the planting Refrain once, only in a fight dressed for it. The pref moves on first so no later round recasts.
void plantAcorn(string page_text) {
    if (current_round() == 0 || my_location() != $location[The Mer-Kin Outpost]
        || !acorndionWorn() || get_property("_utsAcornOutpost") != "dressed")
        return;
    set_property("_utsAcornOutpost", "tried");
    set_property("_utsAcornFight", get_property("_lastCombatStarted"));
    buffer cast;
    if (my_mp() < 11) {
        print("Acorndion worn in the Outpost with " + my_mp() + " MP, no Refrain.", "red");
        // Later fights retry, three fights in all.
        int misses = to_int(get_property("_utsAcornMpMisses")) + 1;
        set_property("_utsAcornMpMisses", to_string(misses));
        set_property("_utsAcornOutpost", misses < 3 ? "" : "lowmp");
        return;
    }
    if (have_skill($skill[Bawdy Refrain]))
        cast = use_skill($skill[Bawdy Refrain]);
    else if (contains_text(page_text, "value=\"7604\"") || contains_text(page_text, "Juvenile Refrain"))
        cast = use_skill($skill[Juvenile Refrain]);
    else {
        print("Acorndion worn in the Outpost but no Refrain on the fight page.", "red");
        set_property("_utsAcornOutpost", "noskill");
        return;
    }
    set_property("_utsAcornOutpost", "planted");
    print("Outpost acorn: Refrain cast.", "blue");
}

// The Outpost natives the Acorndion banishes. The healer stays for its prayerbeads.
boolean acornBanishTarget(monster mob) {
    return $monsters[Mer-kin burglar, Mer-kin raider] contains mob && !is_banished(mob)
        && !contains_text(get_property("_utsAcornBanished"), to_string(mob));
}

// These routes farm pristine scales with the Monodent in item-drop Outpost fights.
boolean outpostFarmsScales() {
    return my_familiar() != $familiar[Sword of S Words]
        && (highShiny() || available_amount($item[closed-circuit pay phone]) == 0 || lowShiny())
        && available_amount($item[pristine fish scale]) < 6;
}

// After the Refrain, Outpost fights stay in the Acorndion until each target has met one Chiasso.
boolean acornBanishWanted() {
    if (my_path().id != 55 || get_property("uts_acornOutpost") != "true"
        || available_amount($item[legendary acorndion]) == 0
        || get_property("_utsAcornOutpost") != "planted"
        || contains_text(get_property("_utsAcornBanished"), "stop")
        || !seaCowNeeded() || $location[The Mer-Kin Outpost].turns_spent >= 20
        || my_maxmp() < 8 || outpostFarmsScales())
        return false;
    return acornBanishTarget($monster[Mer-kin burglar]) || acornBanishTarget($monster[Mer-kin raider]);
}

// CCS: in a fight dressed for banishing, casts Chiasso (Concerto for an AT) once on each target.
void acornBanish(string page_text) {
    if (current_round() == 0 || my_location() != $location[The Mer-Kin Outpost]
        || !acorndionWorn() || get_property("_utsAcornBanishDress") != "dressed")
        return;
    set_property("_utsAcornBanishDress", "fought");
    set_property("_utsAcornFight", get_property("_lastCombatStarted"));
    if (!acornBanishTarget(last_monster()))
        return;
    if (my_mp() < 8) {
        print("Acorndion worn against a " + last_monster() + " with " + my_mp() + " MP, no Chiasso.", "red");
        return;
    }
    set_property("_utsAcornBanished", get_property("_utsAcornBanished") + last_monster() + ",");
    buffer cast;
    if (have_skill($skill[Concerto de los Muertos]))
        cast = use_skill($skill[Concerto de los Muertos]);
    else if (contains_text(page_text, "value=\"7603\"") || contains_text(page_text, "Chiasso de los Muertos"))
        cast = use_skill($skill[Chiasso de los Muertos]);
    else {
        print("Acorndion worn in the Outpost but no Chiasso on the fight page.", "red");
        set_property("_utsAcornBanished", get_property("_utsAcornBanished") + "stop,");
        return;
    }
    print("Outpost acorn: banish cast on the " + last_monster() + ".", "blue");
}

// The monster the crystal ball has locked into the Coral Corral, or none.
monster corralPrediction() {
    foreach i, entry in split_string(get_property("crystalBallPredictions"), "\\|") {
        string [int] part = split_string(entry, ":");
        if (count(part) >= 3 && part[1] == "The Coral Corral")
            return to_monster(part[2]);
    }
    return $monster[none];
}

// Before the tame, the crystal ball has locked the Corral onto a monster other than the seahorse.
boolean corralLockToBreak() {
    monster mob = corralPrediction();
    return get_property("seahorseName") == "" && mob != $monster[none] && mob != $monster[wild seahorse]
        && available_amount($item[miniature crystal ball]) > 0;
}

// seahorseTaming() puts the crystal ball on in the Corral only alongside the August scepter.
boolean corralWearsBall() {
    return have_item($item[august scepter]) && available_amount($item[miniature crystal ball]) > 0;
}

// Enough Shadow Affinity for a dodge: two fights, or one when the Rift already holds a prediction to meet.
boolean riftDodgeAffinity() {
    int left = have_effect($effect[shadow affinity]);
    return left >= 2 || (left == 1 && contains_text(get_property("crystalBallPredictions"), ":Shadow Rift"));
}

// The Rift wears the crystal ball while it is clearing a Corral lock, and the toy Cupid bow otherwise.
string riftFamiliarGear() {
    if (corralLockToBreak())
        return if_equip($item[miniature crystal ball]);
    return if_equip($item[toy cupid bow]);
}

boolean prayerbeadsShort() {
    return available_amount($item[mer-kin prayerbeads]) < 3;
}

// Whether a dolphin's item is still worth a turn. The predicates above answer
// that, so ask them rather than restating their numbers.
boolean stillWanted(item it) {
    switch (it) {
    case $item[Mer-kin healscroll]:
        // One held covers the next use, and healers keep dropping them.
        return item_amount($item[Mer-kin healscroll]) == 0;
    case $item[rusty broken diving helmet]:
    case $item[rusty porthole]:
    case $item[rusty rivet]:
        return diverHuntActive();
    case $item[sea leather]:
        return seaCowNeeded();
    case $item[Mer-kin cheatsheet]:
        // One is consumed per wordquiz, and each quiz is ten of the ninety wanted.
        return item_amount($item[Mer-kin cheatsheet]) * 10
            < 90 - to_int(get_property("merkinVocabularyMastery"));
    case $item[Mer-kin prayerbeads]:
        return prayerbeadsShort();
    case $item[Mer-kin bunwig]:
        return available_amount($item[mer-kin bunwig]) == 0;
    }
    // The rest are thrown or spent, so what the run wants of them moves. The
    // cowbell and the lasso outlive the seahorse as Yog-Urt delevelers.
    return true;
}

// ─── THE FORCE BUDGET ─────────────────────────────────────────────────────────
// 5 saber forces, 2 alloted for unholy diver
int saberChargesLeft() {
    if (available_amount($item[Fourth of May Cosplay Saber]) == 0)
        return 0;
    return 5 - get_property("_saberForceUses").to_int();
}

boolean diverForceReady() {
    return diverHuntActive() && saberChargesLeft() > 0;
}

// Charges available to each claimant, after every higher-priority claim.
int forcesAfterDiver() {
    return saberChargesLeft() - (diverHuntActive() ? 2 : 0);
}
int forcesAfterHealer() {
    return forcesAfterDiver() - (prayerbeadsShort() ? 1 : 0);
}
int saberForcesFree() {
    return forcesAfterHealer() - (seaCowNeeded() ? 1 : 0);
}

// Weapon-slot pin for the summoned diver fights, so the Force is castable.
string diverSaber() {
    if (diverForceReady())
        return "Fourth of May Cosplay Saber,";
    return "";
}

// The egg is capped at 11 a day and costs 50 familiar experience. A bare
// cast that fails sets the error state, which ends the run at the next
// statement -- mid-combat, from a consult script -- so check the page too:
// to_string() on this skill yields the literal %fn, which never matches.
void layMimicEgg(string page_text) {
    if (my_familiar() != $familiar[chest mimic])
        return;
    if (get_property("_mimicEggsObtained").to_int() >= 11)
        return;
    if ($familiar[chest mimic].experience < 50)
        return;
    if (!contains_text(page_text, "lay an egg"))
        return;
    use_skill($skill[%fn, lay an egg]);
}

// CCS entry. On the diver: lay the insurance egg for diver #2 while the fight
// is still open, then Force the drops. Returns true when it Forced -- the
// combat is over and the caller must end the consult pass.
boolean diverForce(monster mob, string page_text) {
    if (mob != $monster[unholy diver])
        return false;
    if (!diverForceReady())
        return false;
    if (!have_equipped($item[Fourth of May Cosplay Saber]))
        return false;
    if (!contains_text(page_text, "Use the Force"))
        return false;
    layMimicEgg(page_text);
    step("Use the Force -> unholy diver (rivets " + item_amount($item[rusty rivet]) + "/8)");
    use_skill($skill[Use the Force]);
    return true;
}

// ─── SEA COW: THE SAME TRICK AT THE CORRAL ────────────────────────────────────
// One Forced cow is a guaranteed leather + cowbell (both non-conditional).

// CCS entry, same contract as diverForce(): true means the fight is over and
// the caller must end the consult pass.
boolean seaCowForce(monster mob, string page_text) {
    if (mob != $monster[sea cow])
        return false;
    if (!seaCowNeeded())
        return false;
    if (forcesAfterHealer() <= 0)
        return false;
    if (have_equipped($item[pro skateboard]) && get_property("_epicMcTwistUsed") == "false")
        return false;
    if ($location[the coral corral].turns_spent <= 1
        && item_amount($item[sea leather]) == 0
        && available_amount($item[sea cowboy hat]) == 0)
        return false;
    if (!have_equipped($item[Fourth of May Cosplay Saber]))
        return false;
    if (!contains_text(page_text, "Use the Force"))
        return false;
    step("Use the Force -> sea cow");
    use_skill($skill[Use the Force]);
    return true;
}

// ─── OUTPOST HEALER AND LIBRARY RESEARCHER ────────────────────────────────────
boolean healerForce(monster mob, string page_text) {
    if (mob != $monster[Mer-kin healer])
        return false;
    if (!prayerbeadsShort())
        return false;
    if (forcesAfterDiver() <= 0)
        return false;
    if (!have_equipped($item[Fourth of May Cosplay Saber]))
        return false;
    if (!contains_text(page_text, "Use the Force"))
        return false;
    step("Use the Force -> Mer-kin healer (prayerbeads)");
    use_skill($skill[Use the Force]);
    return true;
}

string healerSaber() {
    if (highShiny()) return "";
    if (prayerbeadsShort()
        && forcesAfterDiver() > 0
        && available_amount($item[Fourth of May Cosplay Saber]) > 0)
        return "Fourth of May Cosplay Saber,";
    return "";
}

boolean researcherForce(monster mob, string page_text) {
    if (mob != $monster[Mer-kin researcher])
        return false;
    if (item_amount($item[mer-kin killscroll]) > 0
        && item_amount($item[mer-kin healscroll]) > 0)
        return false;
    if (saberForcesFree() <= 0)
        return false;
    if (!have_equipped($item[Fourth of May Cosplay Saber]))
        return false;
    if (!contains_text(page_text, "Use the Force"))
        return false;
    step("Use the Force -> Mer-kin researcher (scrolls)");
    use_skill($skill[Use the Force]);
    return true;
}

// ─── ROUTE-SPECIFIC SHARED HELPERS ───────────────────────────────────────────

// Keep duplicate.edu in an educate slot so Duplicate is castable in combat;
// duplicateMonster() below spends the one daily cast.
boolean duplicateEducated() {
    return get_property("sourceTerminalEducate1") == "duplicate.edu"
        || get_property("sourceTerminalEducate2") == "duplicate.edu";
}

boolean duplicateReady() {
    if (get_campground()[$item[Source terminal]] == 0)
        return false;
    if (get_property("_sourceTerminalDuplicateUses").to_int() >= 1)
        return false;
    return contains_text(get_property("sourceTerminalEducateKnown"), "duplicate.edu");
}

void sourceEducate() {
    if (!duplicateReady() || duplicateEducated())
        return;
    cli_execute("terminal educate duplicate.edu");
}

// CCS entry, cast at the top of the fight so nothing ends it first.
void duplicateMonster(monster mob, string page_text) {
    if (!duplicateReady() || !duplicateEducated())
        return;
    // Doubling pays only on a WIN, so never spend the day's cast on a fight
    // the saber is about to Force.
    boolean aboutToForce = have_equipped($item[Fourth of May Cosplay Saber])
        && ((mob == $monster[unholy diver] && diverForceReady())
            || (mob == $monster[sea cow] && seaCowNeeded() && forcesAfterHealer() > 0));
    if (aboutToForce)
        return;
    // Best killed tables the route meets: the golem (free fight, flat 100%
    // crayon shavings -- the Shub deleveler), then the unForced sea cow, the
    // sheet-grind monitor, and the diver only on saberless kits, where a
    // doubled kill rolls its whole table twice.
    boolean wanted = (mob == $monster[Black Crayon Golem] && item_amount($item[crayon shavings]) < 4)
        || (mob == $monster[sea cow] && seaCowNeeded() && !diverHuntActive())
        || (mob == $monster[Mer-kin monitor] && cheatsheetsNeeded())
        || (mob == $monster[unholy diver] && !diverPartsComplete()
            && available_amount($item[Fourth of May Cosplay Saber]) == 0);
    if (!wanted)
        return;
    if (!contains_text(page_text, "Duplicate"))
        return;
    step("Duplicate: " + mob);
    use_skill($skill[Duplicate]);
}

// ─── EIGHT DAYS A WEEK PILL KEEPER ────────────────────────────────────────────
// Take only the daily free pill -- the rest cost spleen the diet needs.
// `pill` is a mafia pillkeeper keyword, not a pill name.
void pillKeeper(string pill) {
    if (available_amount($item[Eight Days a Week Pill Keeper]) == 0)
        return;
    if (get_property("_freePillKeeperUsed") != "false")
        return;
    step("Pill keeper: " + pill);
    cli_execute("pillkeeper " + pill);
}

// ─── VAMPYRIC CLOAKE ──────────────────────────────────────────────────────────
// Pinned to the back slot so Become a Bat stays castable; all 10 daily form
// uses go to the bat.
boolean cloakeReady() {
    return available_amount($item[vampyric cloake]) > 0
        && get_property("_vampyreCloakeFormUses").to_int() < 10;
}

// Only the zones we grind purely for a drop count. Anywhere gated on turns spent
// or on finding a noncombat, a bigger item bonus buys nothing, and there are
// only 10 charges to spread across the run.
boolean cloakeZone(location loc) {
    return $locations[The Wreck of the Edgar Fitzsimmons, An Octopus's Garden,
        The Coral Corral, Mer-kin Library, Mer-kin Elementary School] contains loc;
}

// Pins the cloake into the back slot so the skill is actually available in
// combat. Callers set gear up before adv(), so the target zone is passed in
// explicitly -- my_location() is still the previous zone at that point.
string cloakeEquip(location loc) {
    if (cloakeReady() && cloakeZone(loc))
        return "vampyric cloake,";
    return "";
}

// Cast from the CCS at the top of every round. Cheap to call repeatedly: once
// the form is up, have_effect() short-circuits it, which also enforces the
// one-form-per-combat rule for free.
void becomeBat(string page_text) {
    if (!cloakeReady() || !cloakeZone(my_location()))
        return;
    if (have_effect($effect[Bat-Adjacent Form]) > 0)
        return;
    if (!have_equipped($item[vampyric cloake]))
        return;
    if (!contains_text(page_text, "Become a Bat"))
        return;
    use_skill($skill[Become a Bat]);
}

// ─── MAP THE MONSTERS ─────────────────────────────────────────────────────────
// Comprehensive Cartography gives 3 casts a day. Each turns the next fight in a
// zone into a monster of your choosing -- the same job as the Peridot of Peril,
// answered in UnderTheSea_Choice.ash from the same wantedMonster table.
//
// The Peridot is once per zone per day; these are the extra charges once the
// Peridot's is spent, longest odds first. The outpost is excluded: its
// lockkey gates on turns spent, so a chosen encounter saves nothing there.

boolean mapReady() {
    return have_skill($skill[Map the Monsters])
        && get_property("_monstersMapped").to_int() < 3
        && get_property("mappingMonsters") == "false";
}

// Only cast once the Peridot's charge for this zone is gone, so the two do not
// both spend themselves picking the same monster.
void mapMonster(location loc) {
    if (!mapReady())
        return;
    if (available_amount($item[peridot of peril]) > 0
        && !gotPeriled(loc))
        return;
    step("Map the Monsters armed for " + loc);
    use_skill($skill[Map the Monsters]);
}

// ─── TIME-SPINNER ─────────────────────────────────────────────────────────────
// mafia's "timespinner" CLI covers only food and pranks, so Travel to a
// Recent Fight's choice chain (1195 -> 1196, monid submit) is walked by hand.

boolean timeSpinnerReady() {
    return have_item($item[Time-Spinner])
        && to_int(get_property("_timeSpinnerMinutesUsed")) <= 7
        && my_adventures() > 0;
}

// Re-fight `mon` for one turn, guaranteed. Only fires straight after fighting
// that monster (last_monster()), which keeps it inside the recent-fights
// window without guessing at the window's exact size -- and works after
// summoned or Forced fights too, since the list records encounters, not wins.
boolean timeSpinnerFight(monster mon) {
    if (!timeSpinnerReady())
        return false;
    if (last_monster() != mon)
        return false;

    step("Time-Spinner: refighting " + mon);
    visit_url("inv_use.php?whichitem=" + to_int($item[Time-Spinner]) + "&pwd=" + my_hash());
    // mafia auto-resolves choices it has handling for, even on visit_url; if
    // nothing is live any manual answer would abort with "Invalid choice".
    if (!handling_choice()) {
        step("Time-Spinner choice was auto-resolved or never opened; skipping");
        return false;
    }
    int travel;
    int backOut;
    foreach num, optionText in available_choice_options() {
        if (contains_text(optionText, "Travel to a Recent Fight"))
            travel = num;
        if (contains_text(optionText, "Maybe Later"))
            backOut = num;
    }
    // Never leave the run parked inside a choice we could not read.
    if (travel == 0) {
        if (backOut > 0)
            run_choice(backOut);
        return false;
    }
    run_choice(travel);
    run_choice(1, "monid=" + to_int(mon));
    // The monid submit drops us into the fight; without this the session is
    // left mid-combat and the next adv() errors out.
    run_combat();
    return true;
}

void timeSpinnerRefight(location loc) {
    int target = zoneTarget(loc);
    if (target == 0)
        return;
    // Only worth a turn where the target is genuinely rare; these are the same
    // zones Map the Monsters spends its charges on.
    if (my_location() != loc)
        return;
    timeSpinnerFight(to_monster(target));
}

// ─── POCKET PROFESSOR ─────────────────────────────────────────────────────────
// The next lecture needs buffed familiar weight of n^2 + 1 lbs.
int professorLectureLimit() {
    int w = familiar_weight($familiar[Pocket Professor]) + weight_adjustment();
    int n;
    while ((n * n + 1) <= w)
        n += 1;
    return n;
}

boolean professorReady() {
    return have_familiar($familiar[Pocket Professor])
        && get_property("_pocketProfessorLectures").to_int() < professorLectureLimit();
}

void professorFamiliar() {
    if (!professorReady())
        return;
    // Rivet hunt: under the Force plan a diver pays 4 guaranteed rivets and
    // the second one is a Time-Spinner refight away -- lecture copies add
    // nothing, so keep the better drop familiar out.
    if (diverHuntActive()) {
        if (!diverForceReady())
            switchFamiliar($familiar[Pocket Professor]);
        return;
    }
    // Corral: once the Force budget there is spent, lecture copies of the sea
    // cow are the next cheapest source of leather and cowbells.
    if (seaCowNeeded() && forcesAfterHealer() <= 0) {
        switchFamiliar($familiar[Pocket Professor]);
        return;
    }
    // Otherwise the route still wants a familiar with good item drop while the
    // professor's lecture copies are still free.
    if (!have_familiar($familiar[Chest Mimic]))
        switchFamiliar($familiar[Pocket Professor]);
}

void lectureOnRelativity(monster mob, string page_text) {
    if (!professorReady())
        return;
    if (my_familiar() != $familiar[Pocket Professor])
        return;
    // Same targets as professorFamiliar(): the diver while rivets are owed,
    // the sea cow while its drops are.
    boolean wanted = (mob == $monster[unholy diver] && !diverPartsComplete())
        || (mob == $monster[sea cow] && seaCowNeeded());
    if (!wanted)
        return;
    // The skill refuses to fire below 2 adventures, even against a free fight.
    if (my_adventures() < 2)
        return;
    if (!contains_text(page_text, "lecture on relativity"))
        return;
    step("Lecture on Relativity: chaining a free " + mob);
    use_skill($skill[lecture on relativity]);
}

// ─── JANUARY'S GARBAGE TOTE: BROKEN CHAMPAGNE BOTTLE ──────────────────────────
// The bottle's ounces are spent only at the fattest rolled tables.
boolean champagneReady() {
    return have_item($item[broken champagne bottle])
        && get_property("garbageChampagneCharge").to_int() > 0;
}

// Only where a fat table is being ROLLED. Forced drops ignore item bonus, so
// while a Force plan covers the zone the ounces are banked instead.
string champagneEquip(location loc) {
    if (!champagneReady())
        return "";
    if (loc == $location[The Wreck of the Edgar Fitzsimmons] && !diverForceReady())
        return if_equip($item[broken champagne bottle]);
    // The corral inherits the bottle once the Force budget there is spent and
    // the cow's leather/cowbell rolls are back to probability.
    if (loc == $location[The Coral Corral] && seaCowNeeded() && forcesAfterHealer() <= 0)
        return if_equip($item[broken champagne bottle]);
    return "";
}

// Pull the bottle out of the tote once, if we own a tote and have not already
// spent its charges this ascension.
void garbageTote() {
    if (!have_item($item[January's Garbage Tote]))
        return;
    if (have_item($item[broken champagne bottle]))
        return;
    if (get_property("garbageChampagneCharge").to_int() <= 0)
        return;
    step("Garbage tote: fetching the broken champagne bottle");
    visit_url("inv_use.php?whichitem=" + $item[January's Garbage Tote].to_int() + "&pwd=" + my_hash());
    // Same auto-resolution caveat as everywhere: only answer a LIVE choice.
    if (!handling_choice()) {
        step("Tote choice was auto-resolved or never opened; skipping");
        return;
    }
    int grab;
    int leave;
    foreach num, optionText in available_choice_options() {
        if (contains_text(optionText, "champagne"))
            grab = num;
        if (contains_text(optionText, "Ignore the garbage"))
            leave = num;
    }
    // Never leave the run parked inside a choice we could not read.
    if (grab > 0)
        run_choice(grab);
    else if (leave > 0)
        run_choice(leave);
}

// ─── POWERFUL GLOVE ───────────────────────────────────────────────────────────
// Equipped only at re-roll sites, and only once Macrometeorite's casts are
// gone.
boolean gloveReady() {
    return have_item($item[Powerful Glove])
        && get_property("_powerfulGloveBatteryPowerUsed").to_int() <= 90;
}

// ─── METEOR LORE: MACROMETEORITE ──────────────────────────────────────────────
// Same re-roll as the glove's CHEAT CODE but from a skill; rerollEnemy()
// spends these casts first.
boolean macroReady() {
    return have_skill($skill[Macrometeorite])
        && get_property("_macrometeoriteUses").to_int() < 10;
}

string gloveEquip(location loc) {
    // Macrometeorite does the same job from a skill slot; while it has casts
    // left, the accessory slot goes back to the zirconia and backup camera.
    if (macroReady())
        return "";
    if (gloveReady() && loc == $location[The Wreck of the Edgar Fitzsimmons])
        return if_equip($item[Powerful Glove]);
    return "";
}

// ─── MUMMING TRUNK ────────────────────────────────────────────────────────────
// A second costume overwrites the first, so Prince George goes on whichever
// familiar the item setup actually picks -- hence called from
// use_familiar("itdrop") rather than at a fixed point in the run.
void mummery() {
    if (!have_item($item[mumming trunk]))
        return;
    // _mummeryMods records what has already been applied today; an Item Drop entry means Prince George is spent.
    if (contains_text(get_property("_mummeryMods"), "Item Drop"))
        return;
    if (my_familiar() == $familiar[none])
        return;
    cli_execute("mummery item");
}

// ─── REROLL / REPLACE / FEEL NOSTALGIC / OTOSCOPE ─────────────────────────
// These are called by UnderTheSeaCCS.ash directly.

// ─── SPACE JELLYFISH ──────────────────────────────────────────────────────────
// Extract stench jelly for NCforce(); jelly costs spleen the diet needs, so
// exactly one is taken.
boolean jellyfishReady() {
    return have_familiar($familiar[Space Jellyfish]);
}

void extractJelly(monster mob, string page_text) {
    if (my_familiar() != $familiar[Space Jellyfish])
        return;
    if (mob.attack_element != $element[stench] && mob.defense_element != $element[stench])
        return;
    // Spleen is contested; one forced noncombat is all we are after.
    if (item_amount($item[stench jelly]) > 0)
        return;
    if (!contains_text(page_text, "Extract Jelly"))
        return;
    use_skill($skill[Extract Jelly]);
}

// Casts whichever re-roller is available: Macrometeorite (Meteor Lore, 10 a
// day, no equipment slot) first, the glove's CHEAT CODE second. On true the
// fight holds a NEW monster and the caller MUST re-dispatch the CCS main()
// with last_monster() and a re-fetched fight page -- a bare return would fall
// through to the CCS's safety abort, since mafia does not re-invoke a consult
// script that returns mid-combat.
boolean rerollEnemy(string page_text) {
    if (macroReady() && contains_text(page_text, "Macrometeorite")) {
        step("Macrometeorite: re-rolling the monster");
        use_skill($skill[Macrometeorite]);
        return true;
    }
    if (gloveReady() && have_equipped($item[Powerful Glove])
        && contains_text(page_text, "CHEAT CODE: Replace Enemy")) {
        step("CHEAT CODE: re-rolling the monster");
        use_skill($skill[CHEAT CODE: Replace Enemy]);
        return true;
    }
    return false;
}

// Fitzsimmons policy: re-roll anything that is not the diver while rivets are
// still owed.
boolean replaceEnemy(monster mob, string page_text) {
    if (my_location() != $location[The Wreck of the Edgar Fitzsimmons])
        return false;
    // Never re-roll a free fight: it costs nothing, burns delay, and dies to
    // the location logic's fall-through kill.
    if (free_monster(mob))
        return false;
    // Never re-roll the monster we came for, and stop once its drops are in.
    if (mob == $monster[unholy diver])
        return false;
    if (diverPartsComplete())
        return false;
    return rerollEnemy(page_text);
}

// ─── EMOTION CHIP: FEEL NOSTALGIC ─────────────────────────────────────────────
// Feel Nostalgic pays only on a WIN and does nothing cast on the monster
// being copied.
void feelNostalgic(monster mob, string page_text) {
    if (!have_skill($skill[Feel Nostalgic]))
        return;
    if (get_property("_feelNostalgicUsed").to_int() >= 3)
        return;
    // The appended drops only pay out if this fight is WON. When the saber
    // still has Force charges the rest of the script may spend, free_kill()
    // may Use the Force out of the combat, forfeiting the win and the charge
    // with it -- so never overlap the two.
    if (saberForcesFree() > 0 && have_equipped($item[Fourth of May Cosplay Saber]))
        return;
    // Worth a charge only while the copied table still owes us something:
    // the diver's rivets, the sea cow's leather and cowbells, or the
    // monitor's cheatsheet (~capped at itdrop bonuses) during the grind.
    string copied = get_property("lastCopyableMonster");
    boolean wanted = (copied == "unholy diver" && !diverPartsComplete())
        || (copied == "sea cow" && seaCowNeeded())
        || (copied == "Mer-kin monitor" && cheatsheetsNeeded());
    if (!wanted)
        return;
    // Casting it on the monster we are nostalgic for does nothing.
    if (mob.to_string() == copied)
        return;
    if (!contains_text(page_text, "Feel Nostalgic"))
        return;
    step("Feel Nostalgic: re-rolling the " + copied + " table");
    use_skill($skill[Feel Nostalgic]);
}

// ─── LIL' DOCTOR BAG: OTOSCOPE ────────────────────────────────────────────────
// freeKill() equips the bag for Chest X-Ray; Otoscope rides along, cast
// early so free_kill() cannot end the fight first.
void otoscope(monster mob, string page_text) {
    // A fight the saber is about to Force has its drops forced anyway; the
    // +200% would be a wasted charge.
    if (diverForceReady() && have_equipped($item[Fourth of May Cosplay Saber]))
        return;
    if (get_property("_otoscopeUsed").to_int() >= 3)
        return;
    if (!have_equipped($item[Lil' Doctor&trade; bag]))
        return;
    if (mob != $monster[unholy diver])
        return;
    if (diverPartsComplete())
        return;
    if (!contains_text(page_text, "Otoscope"))
        return;
    step("Otoscope on " + mob);
    use_skill($skill[Otoscope]);
}

// Roughly how many noncombat forces this account can field. Deliberately does
// NOT count the Pill Keeper: this is the number we use to decide whether the
// free pill needs reserving for Sneakisol, so counting it would be circular.
int NCForceEstimate(){
    int force = 2;
    // Counts remaining CHARGES, not ownership.
    if (have_item($item[Apriling band tuba]))
        force += max(0, 3 - to_int(get_property("_aprilBandTubaUses")));
    if (available_amount($item[McHugeLarge left ski]) > 0)
        force += max(0, 3 - to_int(get_property("_mcHugeLargeAvalancheUses")));
    if (available_amount($item[Cincho de Mayo]) > 0)
        force += min(3, 1 + max(0, total_free_rests() - to_int(get_property("timesRested"))) / 2);
    if (available_amount($item[Jurassic Parka]) > 0)
        force += max(0, 5 - to_int(get_property("_spikolodonSpikeUses")));
    return force;
}

// ─── SOURCE TERMINAL ──────────────────────────────────────────────────────────
// items.enh is re-upped wherever +item setup already happens.

void sourceEnhance() {
    if (get_campground()[$item[Source terminal]] == 0)
        return;
    if (have_effect($effect[items.enh]) > 0)
        return;
    if (get_property("_sourceTerminalEnhanceUses").to_int() >= 3)
        return;
    cli_execute("terminal enhance items.enh");
}

// ─── REMAINING SHARED HELPERS ───────────────────────────────────────────────
// These were previously split across iotm.ash and are now consolidated here so
// UnderTheSea.ash and UnderTheSeaCCS.ash can share a single helper module.

void cargoPocket() {
    if (get_property("cargoPocketsEmptied") == "")
        set_property("cargoPocketsEmptied", "");
    // Comma-delimited match so a pocket number cannot match inside another.
    if (contains_text("," + get_property("cargoPocketsEmptied") + ",", ",494,"))
        return;
    step("Cargo shorts: opening pocket 494");
    cli_execute("cargo pocket 494");
}

// ─── KREMLIN'S GREATEST BRIEFCASE ─────────────────────────────────────────────
// Driven through Ezandora's Briefcase script, which owns the dial, handle
// and tab state machine; "Briefcase buff item" clicks until Items Are
// Forever lands.
void briefcase() {
    if (!have_item($item[Kremlin's Greatest Briefcase]))
        return;
    if (have_effect($effect[Items Are Forever]) > 0)
        return;
    // An unopened case has no tabs to read, so asking for a buff would only
    // burn clicks. Opening it is a two-day job and not something a run should
    // be spending its budget on.
    if (get_property("_kgbOpened") == "false")
        return;
    if (get_property("_kgbClicksUsed").to_int() >= 22)
        return;
    cli_execute("Briefcase buff item");
}

// ─── NONCOMBAT FORCER ─────────────────────────────────────────────────────────
// Spend the cheapest available forcer charge; NCForceEstimate() counts what
// remains.

void NCforce() {
    if (get_property("noncombatForcerActive") != "true") {
        if (available_amount($item[apriling band helmet]) > 0 && get_property("_aprilBandTubaUses").to_int() < 3 && have_item($item[Apriling band tuba])) {
            cli_execute("aprilband play tuba");
        // Enter the Cincho branch only if it can actually fire -- either
        // enough cinch already, or free rests left to restore it.
        } else if (available_amount($item[Cincho de Mayo]) > 0
            && (get_property("_cinchUsed").to_int() <= 40
                || get_property("timesRested").to_int() < total_free_rests())){
            while (get_property("_cinchUsed").to_int() > 40
                && get_property("timesRested").to_int() < total_free_rests()) {
                // The helmet sweetens the rest but is optional; equipping it
                // unowned hard-errors.
                if (available_amount($item[Apriling band helmet]) > 0)
                    cli_execute("unequip hat; equip apriling band helmet");
                cli_execute("camp rest free");
            }
            if (get_property("_cinchUsed").to_int() <= 40) {
                equip($slot[acc3], $item[cincho de mayo]);
                use_skill($skill[Cincho: Fiesta Exit]);
            }
        } else if (available_amount($item[Eight Days a Week Pill Keeper]) > 0
            && get_property("_freePillKeeperUsed") == "false") {
            // Sneakisol has Clara's bell's noncombat-forcing behaviour and is
            // free, so it comes before anything that costs a pull. If the free
            // pill already went on Fidoxene this call is a no-op.
            pillKeeper("free noncombat");
        } else if (available_amount($item[mchugelarge duffel bag]) == 0 && available_amount($item[jurassic parka]) == 0 && available_amount($item[allied radio backpack]) == 0){
            foreach it in $items[Handheld Allied radio, Clara's bell, stench jelly]{
                if (!pulledToday(it)){
                    if (it == $item[Clara's Bell] && storage_amount(it) == 0)
                        continue;
                    if (pulls_remaining() == 0)
                        return;
                    if (!pullSequence(it))
                        continue;
                    if (it == $item[Clara's bell])
                        use (it);
                    else if (it == $item[Handheld Allied radio])
                        cli_execute("alliedradio misc sniper");
                    else if (it == $item[stench jelly])
                        chew(it);
                    break;
                }
            }
        }
    }
}

// ─── TRICK OR TREAT ───────────────────────────────────────────────────────────

void candy(string action) {
    if (action == "fight"){
        int houseToVisit = index_of(get_property("_trickOrTreatBlock"), "D");
        visit_url("place.php?whichplace=town&action=town_trickortreat");
        visit_url("choice.php?whichchoice=804&pwd=" + my_hash() + "&option=3&whichhouse=" + houseToVisit);
        run_combat();
    } else if (action == "treat"){
        while(contains_text(get_property("_trickOrTreatBlock"),"L")){
            int houseToVisit = index_of(get_property("_trickOrTreatBlock"), "L");
            visit_url("place.php?whichplace=town&action=town_trickortreat");
            visit_url("choice.php?whichchoice=804&pwd=" + my_hash() + "&option=3&whichhouse=" + houseToVisit);
        }
    }
}

void useMapIfAvailable() {
    if (highShiny()) return;
    if (!have_equipped($item[backup camera])) return;
    if (free_monster(get_property("lastCopyableMonster").to_monster())) return;
    if (get_property("_mapToACandyRichBlockUsed") == "false" && item_amount($item[map to a candy-rich block]) > 0) 
        use($item[map to a candy-rich block]);
    if (get_property("_mapToACandyRichBlockUsed") == "true")
        candy("fight");
}

int [string] clan_to_ID {
    "Hyrule" : 72876,
    "Dread and Final" : 2047010985,
    "Dread Mart" : 2047010683,
    "Dread Outlet Bargain Market" : 2047010572,
    "Dreadleys" : 2047010988,
    "DreadNugget" : 2047010986,
    "Dreadway" : 2047010667,
    "Fart Sauce Annex" : 2047010939
};

void whitelist(string clan){
    visit_url("showclan.php?whichclan="+clan_to_ID[clan]+"&action=joinclan&confirm=on");
}

// ─── BANISH UTILITIES ─────────────────────────────────────────────────────────

record ban {
    string pref;
    skill banSkill;
};

ban [item] banMap = {
    // prefs are matched inside \Q..\E against banishedMonsters, so they must
    // be literal prefixes of the recorded banisher name -- no regex escaping.
    $item[spring shoes]:        new ban("Spring Kick",           $skill[spring kick]),
    $item[monodent of the sea]: new ban("Sea *dent",             $skill[Sea *dent: Throw a Lightning Bolt]),
    $item[Heartstone]:          new ban("Heartstone",            $skill[Heartstone: %banish]),
    $item[none]:                new ban("snokebomb",             $skill[snokebomb]),
};

// Returns all locations a given monster can appear in
location [int] monster_found_in(monster m) {
    location [int] output;
    foreach o in $locations[]
        if (o.get_location_monsters() contains m)
            output[count(output)] = o;
    return output;
}

// Returns the monster currently banished by a given banisher string
monster banished(string banisher) {
    matcher m = create_matcher("([^:]+):\\Q" + banisher,
        get_property("banishedMonsters")
    );
    return m.find() ? to_monster(m.group(1)) : $monster[none];
}

// True when the banisher is unused, or its last target doesn't appear at the location.
boolean banisherFree(string banisher, location loc) {
    monster used = banished(banisher);
    return used == $monster[none] || appearance_rates(loc, true)[used] == 0;
}

// Returns true if the given banisher has been used on a monster at your current location
boolean banishUsedAtYourLocation(string banisher) {
    foreach num in monster_found_in(banished(banisher)) {
        if (monster_found_in(banished(banisher))[num] == my_location())
            return true;
    }
    return false;
}

// Equips the appropriate banish gear for a location (that hasn't been used yet) and sets the slot override property.
// NOTE: has the side effect of setting an Override property — callers should be aware.
item banishGear(location loc) {
    item it;
    foreach ite in $items[spring shoes, monodent of the sea, Heartstone] {
        if (ite == $item[Heartstone] && get_property("heartstoneBanishUnlocked") == "false")
            continue;
        if (banisherFree(banMap[ite].pref, loc) && available_amount(ite) > 0) {
            it = ite;
            break;
        }
    }
    // No candidate leaves it at $item[none]; writing an override for it would
    // create a junk "noneOverride" property.
    if (it != $item[none]) {
        set_property(it.to_slot().to_string() + "Override", ", equip " + it);
        print(it.to_slot().to_string() + "Override");
    }
    return it;
}

// Returns the combat banish skill for the first equipped banish item
// whose target is no longer appearing at your location
skill combatBan() {
    foreach ite in $items[spring shoes, monodent of the sea, Heartstone] {
        if (ite == $item[Heartstone] && get_property("heartstoneBanishUnlocked") == "false")
            continue;
        if (have_equipped(ite)
            && banisherFree(banMap[ite].pref, my_location())) {
            print("Banish item being considered " + ite + " parsed banished monster is " + banished(banMap[ite].pref) + " and the calculated appearance rate at current location is " + appearance_rates(my_location())[banished(banMap[ite].pref)]);
            cli_execute("get banishedMonsters");
            return banMap[ite].banSkill;
        }
    }
    return $skill[none];
}

// ─── EVERFULL DART ────────────────────────────────────────────────────────────
string perks = get_property("everfullDartPerks");
boolean bullseyeReady() {
    int n = count_substring(perks, "25% Better bullseye targeting") + count_substring(perks, "25% better chance to hit bullseyes") + count_substring(perks, "25% More Accurate bullseye targeting");
    return (n >= 2);
}

boolean everfullReady(){
    if (!bullseyeReady())
        return false;
    return (contains_text(perks, "You are less impressed by bullseyes")
            && contains_text(perks, "Bullseyes do not impress you much"))
        || count_substring(perks, "Bullseyes do not impress you much") >= 2
        || count_substring(perks, "You are less impressed by bullseyes") >= 2;
    return true;
}

void darts() {
    while (to_int(get_property("_dartsLeft")) > 0
        && have_equipped($item[everfull dart holster])
        && current_round() > 0) {
        if (contains_text(get_property("everfullDartPerks"), "Butt")) {
            matcher m = create_matcher("(\\d+):butt", get_property("_currentDartboard"));
            if (!m.find()) break;
            use_skill(to_skill(to_int(m.group(1))));
        } else {
            use_skill($skill[Darts: Throw at %part1]);
        }
    }
}

// ─── DARTS, BCZ, TRAINSET, AND LEPRECONDO ──────────────────────────────────

// ─── TRAINSET ─────────────────────────────────────────────────────────────────

void trainset() {
    int pos = to_int(get_property("trainsetPosition")) % 8;
    int [int] slots = {
        (pos)     % 8: 8,   // next station
        (pos + 1) % 8: 1,
        (pos + 2) % 8: 15,
        (pos + 3) % 8: 20,
        (pos + 4) % 8: 3,
        (pos + 5) % 8: 7,
        (pos + 6) % 8: 2,
        (pos + 7) % 8: 19
    };
    visit_url("choice.php?forceoption=0?whichchoice=1485&option=1"
        + "&slot%5B0%5D=" + slots[0]
        + "&slot%5B1%5D=" + slots[1]
        + "&slot%5B2%5D=" + slots[2]
        + "&slot%5B3%5D=" + slots[3]
        + "&slot%5B4%5D=" + slots[4]
        + "&slot%5B5%5D=" + slots[5]
        + "&slot%5B6%5D=" + slots[6]
        + "&slot%5B7%5D=" + slots[7]);
}

// ─── LEPRECONDO ───────────────────────────────────────────────────────────────

string [int] lepRoomToNum = {
    1:"buckets of concrete",        2:"thrift store oil painting",
    3:"boxes of old comic books",   4:"second-hand hot plate",
    5:"beer cooler",                6:"free mattress",
    7:"gigantic chess set",         8:"UltraDance karaoke machine",
    9:"cupcake treadmill",          10:"beer pong table",
    11:"padded weight bench",       12:"internet-connected laptop",
    13:"sous vide laboratory",      14:"programmable blender",
    15:"sensory deprivation tank",  16:"fruit-smashing robot",
    17:"ManCave™ sports bar set",   18:"couch and flatscreen",
    19:"kegerator",                 20:"fine upholstered dining table set",
    21:"whiskeybed",                22:"high-end home workout system",
    23:"complete classics library", 24:"ultimate retro game console",
    25:"Omnipot",                   26:"fully-stocked wet bar",
    27:"four-poster bed"
};

void leprecondo(string input) {
    if (to_int(get_property("_leprecondoRearrangements")) >= 3)
        return;
    boolean [int] discovered;
    foreach i, s in split_string(get_property("leprecondoDiscovered"), ",") {
        if (s != "" && (lepRoomToNum contains to_int(s)))
            discovered[to_int(s)] = true;
    }
    // Wanted rooms first, then any other discovered piece. Furnish takes exactly four.
    int [int] lepRoom;
    int count = 0;
    foreach i, s in split_string(input, ",") {
        int val = to_int(s);
        if (count < 4 && (discovered contains val)) {
            lepRoom[count] = val;
            remove discovered[val];
            count += 1;
        }
    }
    foreach val in discovered {
        if (count >= 4)
            break;
        lepRoom[count] = val;
        count += 1;
    }
    if (count < 4) {
        print("Leprecondo skipped: only " + count + " furniture pieces discovered.", "red");
        return;
    }
    string furnish = "leprecondo furnish "
        + lepRoomToNum[lepRoom[3]] + ","
        + lepRoomToNum[lepRoom[2]] + ","
        + lepRoomToNum[lepRoom[1]] + ","
        + lepRoomToNum[lepRoom[0]];
    if (!cli_execute(furnish))
        print("Leprecondo furnish failed: " + furnish, "red");
}

void fillPrereqs(int outcomeSlot, string pitchType) {
    int filled = 0;
    int before = outcomeSlot - 1;
    while (filled < 2 && before >= 1) {
        if (get_property("pitchNum" + before) == "") {
            set_property("pitchNum" + before, pitchType);
            filled += 1;
        }
        before -= 1;
    }
    if (filled < 2)
        abort("Not enough open slots to fill prereqs for outcome at slot " + outcomeSlot);
}
boolean canBaseballBanish(int p){
    if (get_property("pitchNum9") == "")
        return false;
    for x from 8 to 6 {
        if (get_property("pitchNum" + x) != "" || x == p)
            return true;
    }
    return false;
}
void baseballD() {
    string [int] lineup = split_string(get_property("baseballTeam"), ",");
    int players;
    foreach num in lineup { players = num + 1; }
    if (players != 9) return;

    try {
        int YRPitchNum;
        int FKPitchNum;
        int BanishPitchNum;

        // Scan 9→3, take the latest slot for each outcome type
        for x from 9 to 3 {
            if (YRPitchNum == 0 && $strings[745,838,775,773,765,768,762,763] contains lineup[x-1]) {
                YRPitchNum = x;
                set_property("pitchNum" + x, "1");
            }
            if (FKPitchNum == 0 && $strings[2499] contains lineup[x-1]) {
                FKPitchNum = x;
                set_property("pitchNum" + x, "3");
            }
            // Banish (third pitch) only activates if slot 9 is already claimed by another outcome
            if (BanishPitchNum == 0 && $strings[764] contains lineup[x-1]
                && canBaseballBanish(x)) {
                BanishPitchNum = x;
                set_property("pitchNum" + x, "2");
            }
        }

        if (YRPitchNum == 0 && FKPitchNum == 0) {
            print("No yellow ray or free kill pitchers in lineup, skipping.", "red");
            return;
        }

        // Assigning other pitches
        int [int] pitchOrder   = {1: YRPitchNum, 2: BanishPitchNum, 3: FKPitchNum};
        string [int] pitchChoice = {1: "1", 2: "2",        3: "3"};

        //Ordering pitches from latest to earliest
        for i from 1 to 3 {
            for j from 1 to (3 - i) {
                if (pitchOrder[j] < pitchOrder[j+1]) {
                    int tmpS = pitchOrder[j];   pitchOrder[j]   = pitchOrder[j+1]; pitchOrder[j+1]   = tmpS;
                    string tmpP = pitchChoice[j]; pitchChoice[j] = pitchChoice[j+1]; pitchChoice[j+1] = tmpP;
                }
            }
        }

        foreach i in pitchOrder {
            if (pitchOrder[i] > 0)
                fillPrereqs(pitchOrder[i], pitchChoice[i]);
        }

        visit_url("inventory.php?pwd&action=pball&pwd=" + my_hash() + "&action=pball", false);
        for x from 1 to 9 {
            string pitch = get_property("pitchNum" + x);
            run_choice(pitch == "" ? 4 : to_int(pitch));
        }
        run_choice(6);

    } finally {
        for x from 1 to 9 {
            set_property("pitchNum" + x, "");
        }
    }
}

// ─── SEPT-EMBER CENSER ────────────────────────────────────────────────────────
// Claim the day's embers, then spend them all on Septapus summoning charms
// for the CCS to throw at the shadow slab.
void censer() {
    if (!have_item($item[Sept-Ember Censer]))
        return;
    if (get_property("_septEmberBalanceChecked") == "false")
        visit_url("shop.php?whichshop=september");
    int wanted = 3 - item_amount($item[Septapus summoning charm]);
    int afford = to_int(get_property("availableSeptEmbers")) / 2;
    if (afford < wanted)
        wanted = afford;
    if (wanted > 0)
        buy($coinmaster[Sept-Ember Censer], wanted, $item[Septapus summoning charm]);
}

// ─── RUN-START CHECKLISTS ─────────────────────────────────────────────────────
// Logged once at initialization: every supported IOTM and every pull the
// route may ask for, one per line -- blue check for present, red cross for
// absent. Purely informational; every use in the script is ownership-guarded
// regardless.
void iotmChecklist() {
    boolean [item] iotmItems = $items[monodent of the sea,
        The Eternity Codpiece,
        closed-circuit pay phone, 2002 Mr. Store Catalog, cursed monkey's paw,
        august scepter, Fourth of May Cosplay Saber, Peridot of Peril,
        blood cubic zirconia, baseball diamond, Heartstone, backup camera,
        Jurassic Parka, spring shoes, Everfull Dart Holster, Mayam Calendar,
        Leprecondo, Cincho de Mayo, McHugeLarge duffel bag,
        Apriling band helmet, April Shower Thoughts shield, bat wings,
        server room key, Time-Spinner, January's Garbage Tote, Powerful Glove,
        combat lover's locket, Lil' Doctor&trade; bag, mumming trunk,
        Kremlin's Greatest Briefcase, Cargo Cultist Shorts,
        Eight Days a Week Pill Keeper, Sept-Ember Censer, vampyric cloake,
        Unwrapped knock-off retro superhero cape, roman candelabra,
        miniature crystal ball, Archaeologist's Spade, latte lovers member's mug, V for Vivala mask,
        designer sweatpants, tearaway pants, autumn-aton, cosmic bowling ball,Clan VIP Lounge key];
    // The passive, not its combat skills: mafia learns Micrometeorite,
    // Macrometeorite and Meteor Shower only by parsing a fight page, so
    // outside combat have_skill() reads them as absent.
    boolean [skill] iotmSkills = $skills[Just the Facts, Map the Monsters,
        Meteor Lore, Feel Nostalgic];
    boolean [familiar] iotmFamiliars = $familiars[Grouper Groupie,
        Red-Nosed Snapper, Jill-of-All-Trades, Chest Mimic, Patriotic Eagle,
        Sword of S Words, Peace Turkey, Disgeist, Jumpsuited Hound Dog,
        Glover, Foul Ball, Space Jellyfish, Pocket Professor,
        Tiny Plastic Santa Claus Skeleton];

    print("IOTM check — supported IOTMs:");
    int owned;
    int total;
    foreach it in iotmItems {
        total += 1;
        if (have_item(it)) { owned += 1; print("✓ " + it, "blue"); }
        else print("✗ " + it, "red");
    }
    foreach sk in iotmSkills {
        total += 1;
        if (have_skill(sk)) { owned += 1; print("✓ " + sk, "blue"); }
        else print("✗ " + sk, "red");
    }
    foreach fam in iotmFamiliars {
        total += 1;
        if (have_familiar(fam)) { owned += 1; print("✓ " + fam, "blue"); }
        else print("✗ " + fam, "red");
    }
    total += 1;
    if (get_workshed() != $item[none]
        || have_item($item[Asdon Martin keyfob (on ring)])
        || have_item($item[model train set])
        || have_item($item[portable Mayo Clinic])
        || have_item($item[TakerSpace letter of Marque])) {
        owned += 1; print("✓ a workshed", "blue");
    } else
        print("✗ a workshed", "red");
    total += 1;
    if (get_campground() contains $item[Source terminal]) {
        owned += 1; print("✓ Source Terminal", "blue");
    } else
        print("✗ Source Terminal", "red");
    print("IOTM check: " + owned + " of " + total + " supported IOTMs owned.");
}

// Permable skills the route leans on. A skill that stops working the moment
// the IOTM granting it is gone belongs to iotmChecklist(); these survive a
// perm, so they are worth their own list. Informational -- nothing aborts.
record skillNeed {
    int tier;        // 2 required, 1 big turn saver, 0 optional
    string why;
};

skillNeed [skill] routeSkills = {
    // Required -- the run cannot finish without these.
    $skill[Saucegeyser]:            new skillNeed(2, "Kills most of what you fight. Without this or Saucestorm the run stops."),
    $skill[Cannelloni Cocoon]:      new skillNeed(2, "In-run healing."),
    $skill[Empathy of the Newt]:    new skillNeed(2, "Cast before fighting Shub-Jigguwatt."),
    $skill[Deep Dark Visions]:      new skillNeed(2, "The only way to learn the third dreadscroll answer."),

    // Big turn savers.
    $skill[Steely-Eyed Squint]:     new skillNeed(1, "A big once-a-day item drop boost, used to force the drops the run needs."),
    $skill[Unaccompanied Miner]:    new skillNeed(1, "Five free trips into the mine each day, so you need not pull a lodestone for the teflon ore."),
    $skill[Transcendent Olfaction]: new skillNeed(1, "Makes the Neptune flytrap, giant squid and Mer-kin tippler turn up far more often."),
    $skill[Holiday Multitasking]:   new skillNeed(1, "Three crafts a day that cost no adventure."),
    $skill[Tongue of the Walrus]:   new skillNeed(1, "Clears Beaten Up without spending turns resting."),
    $skill[Overclock(10)]:          new skillNeed(1, "Your first ten CyberRealm fights each day are free; used for the Mom quest and to recharge the eagle screech."),
    $skill[Garbage Nova]:           new skillNeed(1, "Extra damage against the school of many. Without it that fight just takes longer."),

    // Optional -- the run copes without any of these.
    $skill[Saucestorm]:             new skillNeed(0, "Backup finisher if you have no Saucegeyser. You need one of the two."),
    $skill[Snokebomb]:              new skillNeed(0, "Banishes a monster you would rather not fight."),
    $skill[Shattering Punch]:       new skillNeed(0, "Kills a monster for free, saving a turn."),
    $skill[Gingerbread Mob Hit]:    new skillNeed(0, "Kills a monster for free, saving a turn."),
    $skill[Perpetrate Mild Evil]:   new skillNeed(0, "Extra damage against the shadow slab."),
    $skill[Raise Backup Dancer]:    new skillNeed(0, "Extra damage in the Naughty Sorceress fight."),
    $skill[Summon Kokomo Resort Pass]: new skillNeed(0, "A free daily summon, picked up during daily setup."),
    $skill[The Ode to Booze]:       new skillNeed(0, "More adventures from every drink."),
    $skill[Ambidextrous Funkslinging]: new skillNeed(0, "Throws two potions at once, halving the fights spent identifying the murky potions."),
    $skill[Double-Fisted Skull Smashing]: new skillNeed(0, "Lets you wield a weapon in each hand, for better equipment."),
    $skill[Gallapagosian Mating Call]: new skillNeed(0, "Another way to make a monster reappear, and the only one that works on the black crayon golem."),
    $skill[Stuffed Mortar Shell]:   new skillNeed(0, "Extra damage while finishing fights without Saucegeyser."),
    $skill[Bind Spice Ghost]:       new skillNeed(0, "Pastamancer thrall for a little extra damage. Any one of the three is enough."),
    $skill[Bind Vermincelli]:       new skillNeed(0, "Pastamancer thrall for a little extra damage. Any one of the three is enough."),
    $skill[Bind Angel Hair Wisp]:   new skillNeed(0, "Pastamancer thrall for a little extra damage. Any one of the three is enough."),

    // Buffs the script puts up before the zones that need them.
    $skill[Fat Leon's Phat Loot Lyric]: new skillNeed(0, "Cast while the run is hunting a specific item drop."),
    $skill[The Ballad of Richie Thingfinder]: new skillNeed(0, "Cast while the run is hunting a specific item drop."),
    $skill[Singer's Faithful Ocelot]: new skillNeed(0, "Cast while the run is hunting a specific item drop."),
    $skill[Leash of Linguini]:      new skillNeed(0, "Cast while the run is hunting a specific item drop."),
    $skill[Who's Going to Pay This Drunken Sailor?]: new skillNeed(0, "Cast while the run is hunting a specific item drop."),
    $skill[Sauce Contemplation]:    new skillNeed(0, "Cast while the run is hunting a specific item drop."),
    $skill[Donho's Bubbly Ballad]:  new skillNeed(0, "Cast while the run is hunting a specific item drop."),
    $skill[The Sonata of Sneakiness]: new skillNeed(0, "Fewer combats, so the noncombats the run wants arrive sooner."),
    $skill[Hide From Seekers]:      new skillNeed(0, "Fewer combats, so the noncombats the run wants arrive sooner."),
    $skill[Smooth Movement]:        new skillNeed(0, "Fewer combats, so the noncombats the run wants arrive sooner."),
    $skill[Carlweather's Cantata of Confrontation]: new skillNeed(0, "More combats, for the zones the run needs to fight through."),
    $skill[Musk of the Moose]:      new skillNeed(0, "More combats, for the zones the run needs to fight through."),
    $skill[Attract Snakes]:         new skillNeed(0, "More combats, for the zones the run needs to fight through."),
    $skill[Astral Shell]:           new skillNeed(0, "Elemental resistance for the underwater boss fights."),
    $skill[Elemental Saucesphere]:  new skillNeed(0, "Elemental resistance for the underwater boss fights."),
    $skill[Scarysauce]:             new skillNeed(0, "Elemental resistance for the underwater boss fights."),
    $skill[Carol of the Hells]:     new skillNeed(0, "Buff for the Mer-kin Colosseum fights."),
    $skill[Elron's Explosive Etude]: new skillNeed(0, "Buff for the Mer-kin Colosseum fights."),
    $skill[Get Big]:                new skillNeed(0, "Buff for the Mer-kin Colosseum fights."),
    $skill[The Magical Mojomuscular Melody]: new skillNeed(0, "Buff for the Mer-kin Colosseum fights."),
    $skill[Manicotti Meditation]:   new skillNeed(0, "Buff for the Mer-kin Colosseum fights."),
    $skill[Moxie of the Mariachi]:  new skillNeed(0, "Buff for the Mer-kin Colosseum fights."),
};


// A skill you hold only because of your current class is gone next ascension,
// so an owned-but-unpermed skill is flagged. get_permed_skills() is empty
// until a charsheet parse fills it, and an empty map suppresses the note
// rather than marking everything unpermed.
void printSkillTier(int tier, string label) {
    boolean [skill] permed = get_permed_skills();
    print("Skill check — " + label + ":");
    foreach sk in routeSkills {
        if (routeSkills[sk].tier != tier)
            continue;
        if (!have_skill(sk))
            print("✗ " + sk + " — " + routeSkills[sk].why, "red");
        else if (count(permed) > 0 && !(permed contains sk))
            print("✓ " + sk + " (not permed) — " + routeSkills[sk].why, "blue");
        else
            print("✓ " + sk + " — " + routeSkills[sk].why, "blue");
    }
}

void skillChecklist() {
    int owned;
    int total;
    int missingRequired;
    foreach sk in routeSkills {
        total += 1;
        if (have_skill(sk))
            owned += 1;
        else if (routeSkills[sk].tier == 2)
            missingRequired += 1;
    }
    printSkillTier(2, "required");
    printSkillTier(1, "big turn savers");
    printSkillTier(0, "optional");
    print("Skill check: " + owned + " of " + total + " permable skills owned"
        + (missingRequired > 0 ? ", " + missingRequired + " REQUIRED missing" : "") + ".");
}

void pullChecklist() {
    boolean [item] pulls = $items[Mer-kin sneakmask, sea lasso, shark jumper,
        scale-mail underwear, Congressional Medal of Insanity,
        Flash Liquidizer Ultra Dousing Accessory, Mer-kin digpick, lodestone,
        comb jelly, Elf Guard SCUBA tank, rusty rivet, sea cowbell,
        Mer-kin prayerbeads, Mer-kin healscroll, Mer-kin killscroll,
        Mer-kin worktea, Mer-kin knucklebone, Mer-kin cheatsheet,
        Mer-kin hallpass, Mer-kin hidepaint, pro skateboard, software glitch,
        pulled yellow taffy, stuffed yam stinkbomb, waffle, skate blade,
        null-day exploit, New Age healing crystal, soggy used band-aid,
        damp old wallet, fish sauce, Aldebaran sardines,
        pie man was not meant to eat, Handheld Allied radio, Clara's bell,
        stench jelly, peppermint parasol, ink bladder, Mer-kin pinkslip,
        Louder Than Bomb, anchor bomb];

    print("Pull check — Hagnk's stock:");
    foreach it in pulls {
        // Catalog credits create these in-run; only worth stocking without it.
        if (have_item($item[2002 Mr. Store Catalog])
            && $items[pro skateboard, software glitch] contains it)
            continue;
        // Never auto-bought (see the pull loop) -- flag it as a nice-to-have.
        if (it == $item[Congressional Medal of Insanity] && storage_amount(it) == 0 && get_inventory()[it] == 0) {
            print("✗ " + it + " — Currently not optional, just too expensive to have the script buy on its own", "red");
            continue;
        }
        if (storage_amount(it) > 0 || get_inventory()[it] > 0)
            print("✓ " + it, "blue");
        else if (is_tradeable(it))
            print("✗ " + it + " — will be mall-bought if the route needs it", "red");
        else
            print("✗ " + it + " — NOT mall-buyable, acquire before it's needed", "red");
    }
}

// ─── FREE FIGHT SOURCES ───────────────────────────────────────────────────────
// The CCS keeps its own kill and run order. The allocator acts at freeRunFallback()'s call sites, the gym
// shadow brick and the McTwist Mob Hit. uts_allocLive=false turns all three off.

record freeSrc {
    string kind;        // kill, run or force
    boolean drops;      // the monster's items still drop
    boolean win;        // counts as a won fight
    boolean banishes;
    string capProp;     // daily counter; "true" counts as 1
    int cap;            // 0 when there is no fixed daily cap
    int tier;           // 0 renewable, 1 plentiful, 2 scarce, 3 precious
    string gate;        // tokens joined by " + ", read by freeSrcGateOk()
    boolean mayMiss;    // a kill that can leave the fight running
};

freeSrc [string] freeSources = {
    "darts":      new freeSrc("kill", true,  true,  false, "",                         0, 0, "equip:Everfull Dart Holster + noeffect:Everything Looks Red + skill:7521 + killable", true),
    "brick":      new freeSrc("kill", true,  true,  false, "_shadowBricksUsed",       13, 1, "throw:shadow brick + killable"),
    "bullets":    new freeSrc("kill", true,  true,  false, "_bczSweatBulletsCasts",    0, 1, "equip:blood cubic zirconia + bcz + skill:7573 + killable"),
    "clubback":   new freeSrc("kill", false, true,  false, "_clubEmTimeUsed",          5, 1, "equip:legendary seal-clubbing club + skill:7584"),
    "spit":       new freeSrc("kill", true,  true,  false, "",                         0, 2, "equip:Jurassic Parka + noeffect:Everything Looks Yellow + skill:7423 + killable"),
    "punch":      new freeSrc("kill", true,  true,  false, "_shatteringPunchUsed",     3, 2, "skill:149 + mp:30 + killable"),
    "xray":       new freeSrc("kill", true,  true,  false, "_chestXRayUsed",           3, 2, "equip:Lil' Doctor&trade; bag + skill:7307 + killable"),
    "gravel":     new freeSrc("kill", false, true,  false, "",                         0, 2, "throw:groveling gravel + killable"),
    "assert":     new freeSrc("kill", false, true,  false, "_assertYourAuthorityCast", 3, 2, "sheriff + skill:7532 + killable"),
    "mobhit":     new freeSrc("kill", true,  true,  false, "_gingerbreadMobHitUsed",   1, 3, "skill:163 + mp:30 + killable"),
    "springaway": new freeSrc("run",  false, false, false, "",                         0, 0, "equip:spring shoes + noeffect:Everything Looks Green + skill:7500"),
    // Spring Kick banishes until rollover without ending the fight. The Spring Away after it does.
    "springkick": new freeSrc("run",  false, false, true,  "",                         0, 0, "skill:7501 + equip:spring shoes + noeffect:Everything Looks Green + skill:7500"),
    "curveball":  new freeSrc("run",  false, false, true,  "",                         0, 0, "inv:cosmic bowling ball + skill:7405"),
    "boots":      new freeSrc("run",  false, false, false, "_banderRunaways",          0, 1, "fam:Pair of Stomping Boots + boots + runaway"),
    "navel":      new freeSrc("run",  false, false, false, "_navelRunaways",           3, 1, "equip:Greatest American Pants|navel ring of navel gazing + nofam:Pair of Stomping Boots + runaway"),
    "blankout":   new freeSrc("run",  false, false, false, "",                         0, 1, "throw:glob of Blank-Out"),
    "pinkslip":   new freeSrc("run",  false, false, false, "",                         0, 1, "throw:Mer-kin pinkslip + phylum:mer-kin"),
    "inkbladder": new freeSrc("run",  false, false, false, "",                         0, 2, "throw:ink bladder + underwater"),
    "latte":      new freeSrc("run",  false, false, true,  "_latteBanishUsed",         1, 1, "equip:latte lovers member's mug + skill:7301"),
    "parasol":    new freeSrc("run",  false, false, false, "_navelRunaways",           3, 2, "throw:peppermint parasol"),
    "snokebomb":  new freeSrc("run",  false, false, true,  "_snokebombUsed",           3, 2, "skill:150 + mp:50"),
    "hatred":     new freeSrc("run",  false, false, true,  "_feelHatredUsed",          3, 2, "skill:7359"),
    "anchorbomb": new freeSrc("run",  false, false, true,  "",                         0, 2, "throw:anchor bomb"),
    "stinkbomb":  new freeSrc("run",  false, false, true,  "",                         0, 2, "throw:stuffed yam stinkbomb"),
    "peasoup":    new freeSrc("run",  false, false, true,  "",                         0, 2, "throw:handful of split pea soup"),
    "grin":       new freeSrc("run",  false, false, true,  "_vmaskBanisherUsed",       1, 3, "equip:V for Vivala mask + skill:7015 + mp:30"),
    "force":      new freeSrc("force", true, false, false, "_saberForceUses",          5, 3, "equip:Fourth of May Cosplay Saber + saber + skill:7311"),
};

// Tie-break inside a tier: earlier ids are preferred.
string [int] freeSrcOrder = split_string("darts,springaway,curveball,springkick,clubback,brick,bullets,"
    + "boots,navel,blankout,pinkslip,latte,gravel,assert,spit,punch,xray,"
    + "parasol,inkbladder,snokebomb,hatred,anchorbomb,stinkbomb,peasoup,mobhit,grin,force", ",");

// The fight page's skill dropdown, or "" when the page has none.
string fightSkillMenu(string page_text) {
    int start = index_of(page_text, "<select name=whichskill>");
    if (start < 0)
        start = index_of(page_text, "<select name=\"whichskill\">");
    if (start < 0)
        return "";
    int stop = index_of(page_text, "</select>", start);
    if (stop < 0)
        return "";
    return substring(page_text, start, stop);
}

int freeSrcCount(string prop) {
    string v = get_property(prop);
    if (v == "true")
        return 1;
    if (!is_integer(v))
        return 0;
    return to_int(v);
}

// Worn, or socketed in a worn Eternity Codpiece, whose gems grant their skills.
boolean wornOrSocketed(item it) {
    if (have_equipped(it))
        return true;
    if (!have_equipped($item[The Eternity Codpiece]))
        return false;
    foreach sl in $slots[codpiece1, codpiece2, codpiece3, codpiece4, codpiece5]
        if (equipped_item(sl) == it)
            return true;
    return false;
}

boolean instakillImmune(monster mob) {
    if (mob.boss)
        return true;
    foreach i, attr in split_string(mob.attributes, " ")
        if (attr == "NOINSTAKILL")
            return true;
    return false;
}

// One gate token. skill:<id> is offered in the dropdown, equip:<a|b> is worn,
// inv:/throw:<item> is held (throw is also the action), runaway marks the action.
boolean freeSrcGateOk(string token, string menu) {
    int colon = index_of(token, ":");
    string key = colon < 0 ? token : substring(token, 0, colon);
    string arg = colon < 0 ? "" : substring(token, colon + 1);
    switch (key) {
    case "skill":
        return contains_text(menu, "value=\"" + arg + "\"")
            || contains_text(menu, "value=" + arg + ">")
            || contains_text(menu, "value=" + arg + " ");
    case "equip":
        foreach i, name in split_string(arg, "\\|") {
            item it = to_item(name);
            if (it != $item[none] && wornOrSocketed(it))
                return true;
        }
        return false;
    case "inv":
    case "throw":
        return to_item(arg) != $item[none] && item_amount(to_item(arg)) > 0;
    case "fam":
        return to_familiar(arg) != $familiar[none] && my_familiar() == to_familiar(arg);
    case "nofam":
        return my_familiar() != to_familiar(arg);
    case "noeffect":
        return to_effect(arg) != $effect[none] && have_effect(to_effect(arg)) == 0;
    case "mp":
        return my_mp() >= to_int(arg);
    case "phylum":
        return last_monster().phylum == to_phylum(arg);
    case "underwater":
        return my_location().environment == "underwater";
    case "killable":
        return !instakillImmune(last_monster());
    case "sheriff":
        return have_equipped($item[Sheriff moustache]) && have_equipped($item[Sheriff badge])
            && have_equipped($item[Sheriff pistol]);
    case "bcz":
        return my_basestat($stat[submoxie]) - 22500 >= BCZcost("SweatBulletsCasts");
    case "boots":
        return bootsRunaways() > freeSrcCount("_banderRunaways");
    case "saber":
        return saberForcesFree() > 0;
    case "runaway":
        return true;
    }
    return false;
}

boolean freeSrcReadyIn(string id, string menu) {
    if (!(freeSources contains id))
        return false;
    freeSrc src = freeSources[id];
    if (src.capProp != "" && src.cap > 0 && freeSrcCount(src.capProp) >= src.cap)
        return false;
    foreach i, token in split_string(src.gate, " \\+ ")
        if (!freeSrcGateOk(token, menu))
            return false;
    return true;
}

// Available now: cap left and every gate token passes against this fight page.
boolean freeSrcReady(string id, string page_text) {
    return freeSrcReadyIn(id, fightSkillMenu(page_text));
}

// Whether Do an epic McTwist! was cast this fight.
boolean mcTwistThisFight() {
    return contains_text(";" + get_property("_lastCombatActions"), ";sk7447;");
}

// A waffle is held and none has been thrown this fight.
boolean waffleUnthrown() {
    return item_amount($item[waffle]) > 0 && !contains_text(get_property("_lastCombatActions"), "it11311");
}

string corralNeed(monster mob) {
    boolean tameReady = item_amount($item[sea cowbell]) >= 3 && item_amount($item[sea lasso]) > 0
        && to_int(get_property("lassoTrainingCount")) == 20;
    if (mob == $monster[wild seahorse])
        return tameReady ? "TRAIN" : "RUN";
    boolean isNative = $monsters[sea cow, sea cowboy, Mer-kin rustler] contains mob;
    if (tameReady) {
        // The waffle may turn a native into the seahorse, so nothing is spent before it.
        if (isNative && waffleUnthrown())
            return "WAFFLE";
        if (!isNative || is_banished(mob))
            return "RUN";
        int banned;
        foreach m in $monsters[sea cow, sea cowboy, Mer-kin rustler]
            if (is_banished(m))
                banned += 1;
        return banned < 2 ? "RUN_BANISH" : "RUN";
    }
    if (mob == $monster[sea cow])
        return seaCowNeeded() ? "KILL_DROPS" : "RUN_BANISH";
    if (mob == $monster[sea cowboy])
        return doneWithCowboy() ? "RUN_BANISH" : "KILL_DROPS";
    if (mob == $monster[Mer-kin rustler])
        return "RUN_BANISH";
    return "SOFT";
}

string fightNeedZone(location loc, monster mob) {
    if (get_property("_utsScreechReaim") == "true")
        return "RUN";
    if (get_property("_utsPearlFarm") == "true")
        return "KILL_ANY";
    // A McTwist this fight doubles its drops, so the CCS kills it.
    if (mcTwistThisFight())
        return "KILL_DROPS";
    if (mob == $monster[unholy diver])
        return diverHuntActive() ? "KILL_DROPS" : "KILL_ANY";
    if (mob == $monster[some fish]) {
        // The CCS banishes a converted fish here. A curveballed one is killed by cleanUp(), not a free kill.
        if ($locations[The Marinara Trench, The Dive Bar, Anemone Mine] contains loc)
            return "RUN_BANISH";
        return available_amount($item[pristine fish scale]) < 6 ? "KILL_DROPS" : "SOFT";
    }
    if (mob == $monster[rotten dolphin thief])
        return "SOFT";
    switch (loc) {
    case $location[The Outskirts of Cobb's Knob]:
    case $location[The Sleazy Back Alley]:
    case $location[The Haunted Pantry]:
    case $location[Madness Bakery]:
        return "RUN";
    case $location[An Octopus's Garden]:
        return mob == $monster[Neptune flytrap] ? "KILL_DROPS" : "RUN_BANISH";
    case $location[The Wreck of the Edgar Fitzsimmons]:
    case $location[Mer-kin Gymnasium]:
        return "RUN_BANISH";
    case $location[The Marinara Trench]:
    case $location[The Dive Bar]:
    case $location[Anemone Mine]:
        if ((mob == $monster[giant squid] && item_amount($item[comb jelly]) == 0)
            || mob == $monster[Mer-kin tippler]
            || (mob == $monster[Mer-kin miner] && item_amount($item[Mer-kin digpick]) == 0))
            return "KILL_DROPS";
        return "RUN_BANISH";
    case $location[The Mer-Kin Outpost]:
        if (mob == $monster[Mer-kin healer] && item_amount($item[mer-kin prayerbeads]) < 2)
            return "KILL_DROPS";
        if (mob == $monster[Mer-kin burglar] || mob == $monster[Mer-kin raider])
            return "RUN_BANISH";
        if (get_property("merkinLockkeyMonster") == "" && available_amount($item[Mer-kin lockkey]) == 0)
            return "KILL_DROPS";
        return "RUN";
    case $location[The Coral Corral]:
        return corralNeed(mob);
    case $location[The Caliginous Abyss]:
        return "KILL_ANY";
    case $location[Mer-kin Elementary School]:
        return "KILL_DROPS";
    case $location[Mer-kin Library]:
        if (mob == $monster[Mer-kin drifter] && to_int(get_property("merkinVocabularyMastery")) >= 90)
            return "RUN_BANISH";
        return "KILL_DROPS";
    case $location[Mer-kin Colosseum]:
        return "BOSS";
    case $location[The Skate Park]:
    case $location[Shadow Rift (The Misspelled Cemetary)]:
        return "TRAIN";
    }
    return "NONE";
}

// FREE, SOFT, KILL_DROPS, KILL_ANY, RUN, RUN_BANISH, TRAIN, WAFFLE, BOSS or NONE.
string fightNeed(location loc, monster mob) {
    if (mob == $monster[none])
        return "NONE";
    if (free_monster(mob))
        return "FREE";
    string need = fightNeedZone(loc, mob);
    if ($strings[SOFT, KILL_ANY, KILL_DROPS] contains need && instakillImmune(mob))
        return "BOSS";
    return need;
}

// A kill cheap enough to end a fight the CCS meant to run from: tier 1 or less, or gravel.
boolean freeSrcFallbackOk(string id) {
    freeSrc s = freeSources[id];
    return s.kind == "kill" && id != "clubback" && (s.tier <= 1 || id == "gravel");
}

// Pass 0 is the need's first choice, pass 1 its fallback.
// FALLBACK is the kill a run need falls back to: no-drop first, then drops.
boolean freeSrcFits(string need, string id, int pass) {
    freeSrc s = freeSources[id];
    boolean isKill = s.kind == "kill";
    boolean isRun = s.kind == "run";
    switch (need) {
    case "RUN":
        return pass == 0 && isRun && !s.banishes;
    case "RUN_BANISH":
        return isRun && s.banishes == (pass == 0);
    case "KILL_ANY":
        return isKill && id != "clubback" && s.drops == (pass == 1);
    case "KILL_DROPS":
        return pass == 0 && isKill && s.drops;
    case "SOFT":
        return isKill && id != "clubback" && s.tier <= 1 && s.drops == (pass == 1);
    case "FALLBACK":
        return freeSrcFallbackOk(id) && s.drops == (pass == 1);
    case "BOSS":
        return pass == 0 && id == "clubback";
    }
    return false;
}

// Tier for ordering. A kill need ranks a kill that may miss as scarce, after the sure kills of that tier.
int freeSrcRank(string need, string id) {
    freeSrc s = freeSources[id];
    if (s.mayMiss && $strings[KILL_ANY, KILL_DROPS, FALLBACK] contains need)
        return max(s.tier, 2);
    return s.tier;
}

// First ready id for the need, by pass, then rank, sure before may-miss, then freeSrcOrder.
// A run need with no run ready falls back to the FALLBACK choice, marked (fallback).
string chooseFreeFrom(string need, boolean [string] ready) {
    for pass from 0 to 1
        for t from 0 to 3
            for miss from 0 to 1
                foreach i, id in freeSrcOrder
                    if (ready[id] && (freeSources contains id) && freeSrcRank(need, id) == t
                        && freeSources[id].mayMiss == (miss == 1) && freeSrcFits(need, id, pass))
                        return id;
    if ($strings[RUN, RUN_BANISH] contains need) {
        string kill = chooseFreeFrom("FALLBACK", ready);
        if (kill != "")
            return kill + "(fallback)";
    }
    return "";
}

// The source id in a chosen entry such as brick(fallback).
string freeSrcBase(string entry) {
    if (index_of(entry, "(") > 0)
        entry = substring(entry, 0, index_of(entry, "("));
    return entry;
}

// ─── Reservations ───
// Claims are fights still ahead that want a scarce source, keyed "location|monster,monster",
// where an empty location matches any. "drops" claims want a drop-keeping kill, "banish" a banish.

// The loop in outpost() is still running.
boolean outpostAhead() {
    return (item_amount($item[Mer-kin stashbox]) == 0 && get_property("corralUnlocked") == "false")
        || $strings[step6, step7, step8] contains get_property("questS02Monkees");
}

// Shub() still has gymnasium visits to make.
boolean gymAhead() {
    return my_path().id == 55 && (available_amount($item[Mer-kin gladiator mask]) == 0
        || available_amount($item[Mer-kin gladiator tailpiece]) == 0);
}

boolean [string] freeClaims(string kind) {
    boolean [string] c;
    if (kind == "drops") {
        if (get_property("questS02Monkees") == "unstarted" && item_amount($item[wriggling flytrap pellet]) == 0)
            c[$location[An Octopus's Garden] + "|" + $monster[Neptune flytrap]] = true;
        if (item_amount($item[mer-kin prayerbeads]) < 2)
            c[$location[The Mer-Kin Outpost] + "|" + $monster[Mer-kin healer]] = true;
        if (outpostAhead() && available_amount($item[pristine fish scale]) < 6)
            c[$location[The Mer-Kin Outpost] + "|" + $monster[some fish]] = true;
        if (to_int(get_property("momSeaMonkeeProgress")) < 40)
            c["|" + $monster[eye in the darkness]] = true;
    } else if (kind == "banish") {
        if (outpostAhead() && !(is_banished($monster[Mer-kin raider]) && is_banished($monster[Mer-kin burglar])))
            c[$location[The Mer-Kin Outpost] + "|" + $monster[Mer-kin raider] + "," + $monster[Mer-kin burglar]] = true;
        if (get_property("seahorseName") == "" && !is_banished($monster[Mer-kin rustler]))
            c[$location[The Coral Corral] + "|" + $monster[Mer-kin rustler]] = true;
        if (gymAhead() && !is_banished($monster[Mer-kin trainer]))
            c[$location[Mer-kin Gymnasium] + "|" + $monster[Mer-kin trainer]] = true;
    }
    return c;
}

boolean freeClaimMatches(string key, location loc, monster mob) {
    int bar = index_of(key, "|");
    if (bar < 0)
        return false;
    string where = substring(key, 0, bar);
    if (where != "" && where != to_string(loc))
        return false;
    foreach i, name in split_string(substring(key, bar + 1), ",")
        if (name == to_string(mob))
            return true;
    return false;
}

// The claim kind a reserved source serves, or "" for an unreserved one.
string freeClaimKind(string id) {
    if ($strings[punch, bullets] contains id)
        return "drops";
    if (id == "snokebomb")
        return "banish";
    return "";
}

boolean freeClaimHere(string kind, location loc, monster mob) {
    foreach key in freeClaims(kind)
        if (freeClaimMatches(key, loc, mob))
            return true;
    return false;
}

// Sweat Bullets casts a substat budget pays for, after `casts` casts today.
int bczCastsLeft(int budget, int casts) {
    int n;
    int left = budget;
    while (casts + n < 30 && bczCostAt(casts + n) <= left) {
        left -= bczCostAt(casts + n);
        n += 1;
    }
    return n;
}

int bricksLeft() {
    return max(0, min(13 - freeSrcCount("_shadowBricksUsed"), item_amount($item[shadow brick])));
}

int bulletsLeft() {
    if (available_amount($item[blood cubic zirconia]) == 0 && !wornOrSocketed($item[blood cubic zirconia]))
        return 0;
    return bczCastsLeft(my_basestat($stat[submoxie]) - 22500, freeSrcCount("_bczSweatBulletsCasts"));
}

// Charges left today. Bullets count by substat budget, an uncapped source as 99.
int freeSrcLeft(string id) {
    if (id == "bullets")
        return bulletsLeft();
    if (!(freeSources contains id) || freeSources[id].cap <= 0)
        return 99;
    return max(0, freeSources[id].cap - freeSrcCount(freeSources[id].capProp));
}

// Drop claims fall to bricks, then bullets, then punch. Banish claims fall to snokebomb.
int reservedFrom(string id, int dropClaims, int banishClaims, int bricks, int bullets) {
    switch (id) {
    case "bullets":
        return max(0, dropClaims - bricks);
    case "punch":
        return max(0, dropClaims - bricks - bullets);
    case "snokebomb":
        return banishClaims;
    }
    return 0;
}

int reserved(string id) {
    if (freeClaimKind(id) == "")
        return 0;
    return reservedFrom(id, count(freeClaims("drops")), count(freeClaims("banish")), bricksLeft(), bulletsLeft());
}

// Every charge left is reserved and this fight is not one of the claims.
boolean freeSrcKept(int left, int res, boolean claimedHere) {
    return res > 0 && left - res <= 0 && !claimedHere;
}

boolean freeSrcHeld(string id, location loc, monster mob) {
    int res = reserved(id);
    if (res == 0)
        return false;
    return freeSrcKept(freeSrcLeft(id), res, freeClaimHere(freeClaimKind(id), loc, mob));
}

// The source the allocator would spend on this fight, or "".
string chooseFree(string need, string page_text) {
    if ($strings[FREE, TRAIN, WAFFLE, NONE] contains need)
        return "";
    string menu = fightSkillMenu(page_text);
    boolean [string] ready;
    foreach id in freeSources
        ready[id] = freeSrcReadyIn(id, menu) && !freeSrcHeld(id, my_location(), last_monster());
    return chooseFreeFrom(need, ready);
}

boolean allocLiveOn() {
    return get_property("uts_allocLive") != "false";
}

// A shadow brick is held, under the daily 13, for a live killable non-free monster.
// Leaves the kill to a ready Assert, Spit or Darts.
boolean allocLiveBrickReady(string page_text) {
    return allocLiveOn() && !highShiny() && current_round() > 0 && !free_monster(last_monster())
        && !freeSrcReady("assert", page_text) && !freeSrcReady("spit", page_text)
        && !freeSrcReady("darts", page_text)
        && !instakillImmune(last_monster()) && item_amount($item[shadow brick]) > 0
        && freeSrcCount("_shadowBricksUsed") < 13;
}

// Gingerbread Mob Hit is unused, known and affordable for a live monster McTwisted this fight.
boolean allocLiveMobHitReady() {
    return allocLiveOn() && !highShiny() && current_round() > 0 && mcTwistThisFight()
        && !free_monster(last_monster()) && !instakillImmune(last_monster())
        && get_property("_gingerbreadMobHitUsed") != "true"
        && have_skill($skill[Gingerbread Mob Hit])
        && my_mp() >= mp_cost($skill[Gingerbread Mob Hit]);
}

// Uses a source through the skill or thrown item in its gate. False when the gate names neither.
boolean freeSrcSpend(string id) {
    if (!(freeSources contains id))
        return false;
    foreach i, token in split_string(freeSources[id].gate, " \\+ ") {
        if (index_of(token, "skill:") == 0) {
            buffer cast = use_skill(to_skill(to_int(substring(token, 6))));
            return true;
        }
        if (index_of(token, "throw:") == 0) {
            buffer thrown = throw_item(to_item(substring(token, 6)));
            return true;
        }
    }
    return false;
}

// CCS, where a failed run is followed by a paid kill: a fight that still needs a run and has none
// ready gets the allocator's fallback kill. A curveballed monster is left to that paid kill.
void freeRunFallback(string page_text) {
    if (!allocLiveOn() || highShiny() || current_round() == 0 || free_monster(last_monster()))
        return;
    if (get_property("_curveballMonster") == to_string(last_monster())
        && to_int(get_property("_curveballFightsLeft")) > 0)
        return;
    string need = fightNeed(my_location(), last_monster());
    if (!($strings[RUN, RUN_BANISH] contains need))
        return;
    string menu = fightSkillMenu(page_text);
    boolean [string] ready;
    foreach id in freeSources
        ready[id] = freeSrcReadyIn(id, menu) && !freeSrcHeld(id, my_location(), last_monster());
    // Gravel keeps no drops, so some fish keeps its pristine scale chance while scales are short.
    if (last_monster() == $monster[some fish] && available_amount($item[pristine fish scale]) < 6)
        ready["gravel"] = false;
    string pick = chooseFreeFrom(need, ready);
    if (!contains_text(pick, "(fallback)"))
        return;
    string id = freeSrcBase(pick);
    if (id == "darts" && to_int(get_property("_dartsLeft")) == 0)
        return;
    print("Free fight: no run left, " + id + " on the " + last_monster() + ".", "gray");
    boolean spent = freeSrcSpend(id);
}
