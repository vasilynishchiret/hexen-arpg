// Copyright (C) 2026 Vasily Nishchiret
// SPDX-License-Identifier: GPL-3.0-or-later
// Loaded only by tools/test-standalone-combat.ps1, never by the game package.
version "5.0"

class ARPGStandaloneCombatSmoke : EventHandler
{
    int phase;
    int initialPickups;

    int CountPickups()
    {
        int count = 0;
        let iterator = ThinkerIterator.Create("ARPGStandalonePickup");
        while (iterator.Next() != null) count++;
        return count;
    }

    override void WorldTick()
    {
        if (level.MapName != 'MAP01') return;
        let hero = ARPGStandalonePlayer(players[0].mo);
        if (hero == null) return;
        if (phase == 0 && level.maptime >= 1)
        {
            phase = 1;
            let iterator = ThinkerIterator.Create("ARPGStandaloneEnemy");
            Actor foe = Actor(iterator.Next());
            if (foe == null || !foe.bIsMonster || foe.health != 66)
            {
                Actor manual = Actor.Spawn("ARPGStandaloneEnemy", (128, 0, 0));
                Console.Printf("COMBAT_SMOKE_FAIL initial enemy present=%d health=%d",
                    foe != null, foe == null ? -999 : foe.health);
                Console.Printf("COMBAT_SMOKE_DIAG manual spawn=%d hp=%d",
                    manual != null, manual == null ? -999 : manual.health);
                let all = ThinkerIterator.Create("Actor");
                Actor entry;
                while ((entry = Actor(all.Next())) != null)
                    Console.Printf("COMBAT_SMOKE_ACTOR %s", entry.GetClassName());
                return;
            }
            initialPickups = CountPickups();
            foe.SetOrigin((40, 0, 0), false);
            foe.target = hero;
            ARPGStandaloneEnemy(foe).A_StandaloneStrike();
            if (hero.health != 94)
            {
                Console.Printf("COMBAT_SMOKE_FAIL enemy melee HP=%d", hero.health);
                return;
            }
            foe.DamageMobj(hero, hero, 66, 'Melee');
            return;
        }
        if (phase == 1 && level.maptime >= 25)
        {
            phase = 2;
            if (hero.standaloneXP != 25)
            {
                Console.Printf("COMBAT_SMOKE_FAIL first kill XP=%d", hero.standaloneXP);
                return;
            }
            for (int i = 0; i < 16; i++)
            {
                Actor foe = Actor.Spawn("ARPGStandaloneEnemy", (128, 0, 0));
                if (foe == null)
                {
                    Console.Printf("COMBAT_SMOKE_FAIL spawn %d", i);
                    return;
                }
                foe.DamageMobj(hero, hero, 66, 'Melee');
            }
            return;
        }
        if (phase == 2 && level.maptime >= 30)
        {
            phase = 3;
            if (hero.standaloneXP != 425)
            {
                Console.Printf("COMBAT_SMOKE_FAIL total XP=%d", hero.standaloneXP);
                return;
            }
            int pickups = CountPickups();
            if (pickups <= initialPickups)
                Console.Printf("COMBAT_SMOKE_FAIL no drop after 17 kills");
            else
                Console.Printf("COMBAT_SMOKE_PASS XP=%d pickups=%d initial=%d", hero.standaloneXP, pickups, initialPickups);
        }
    }
}
