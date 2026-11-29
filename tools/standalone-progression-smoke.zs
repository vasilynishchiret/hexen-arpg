// Copyright (C) 2026 Vasily Nishchiret
// SPDX-License-Identifier: GPL-3.0-or-later
// Loaded only by tools/test-standalone-combat.ps1, never by the game package.
version "5.0"

class ARPGStandaloneCombatSmoke : EventHandler
{
    int phase;
    int initialPickups;
    int healthBeforeBatch;
    ARPGStandaloneEnemy mapEnemy;

    int CountPickups()
    {
        int count = 0;
        let iterator = ThinkerIterator.Create("ARPGStandalonePickup");
        while (iterator.Next() != null) count++;
        return count;
    }

    void FireAxe(ARPGStandalonePlayer hero)
    {
        mapEnemy.SetOrigin((40, 0, 0), false);
        hero.player.SetPsprite(PSP_WEAPON, hero.player.ReadyWeapon.FindState("Fire"));
    }

    override void WorldTick()
    {
        if (level.MapName != 'MAP01') return;
        let hero = ARPGStandalonePlayer(players[0].mo);
        if (hero == null) return;
        let blue = Ammo(hero.FindInventory("ARPGStandaloneMana1"));
        let green = Ammo(hero.FindInventory("ARPGStandaloneMana2"));
        if (blue == null || green == null)
        {
            Console.Printf("COMBAT_SMOKE_FAIL standalone mana missing");
            phase = 99;
            return;
        }
        if (phase == 0 && level.maptime >= 1)
        {
            phase = 1;
            let iterator = ThinkerIterator.Create("ARPGStandaloneEnemy");
            mapEnemy = ARPGStandaloneEnemy(iterator.Next());
            if (mapEnemy == null || !mapEnemy.bIsMonster || mapEnemy.health != 66)
            {
                Console.Printf("COMBAT_SMOKE_FAIL map enemy missing");
                return;
            }
            if (hero.standaloneLevel != 1 || hero.standaloneXP != 0 ||
                hero.standaloneNextXP != 100 || hero.GetMaxHealth(false) != 100 ||
                blue.Amount != 30 || green.Amount != 30 ||
                blue.MaxAmount != 200 || green.MaxAmount != 200)
            {
                Console.Printf("COMBAT_SMOKE_FAIL starting progression L=%d XP=%d/%d HPmax=%d mana=%d/%d",
                    hero.standaloneLevel, hero.standaloneXP, hero.standaloneNextXP,
                    hero.GetMaxHealth(false), blue.Amount, green.Amount);
                return;
            }
            initialPickups = CountPickups();
            mapEnemy.SetOrigin((40, 0, 0), false);
            mapEnemy.target = hero;
            mapEnemy.A_StandaloneStrike();
            if (hero.health != 94)
            {
                Console.Printf("COMBAT_SMOKE_FAIL enemy melee HP=%d", hero.health);
                return;
            }
            mapEnemy.target = null;
            FireAxe(hero);
            return;
        }
        if (phase == 1 && level.maptime >= 12)
        {
            phase = 2;
            if (mapEnemy.health != 44)
            {
                Console.Printf("COMBAT_SMOKE_FAIL axe hit 1 enemy HP=%d", mapEnemy.health);
                return;
            }
            FireAxe(hero);
            return;
        }
        if (phase == 2 && level.maptime >= 23)
        {
            phase = 3;
            if (mapEnemy.health != 22)
            {
                Console.Printf("COMBAT_SMOKE_FAIL axe hit 2 enemy HP=%d", mapEnemy.health);
                return;
            }
            FireAxe(hero);
            return;
        }
        if (phase == 3 && level.maptime >= 34)
        {
            phase = 4;
            if (mapEnemy.health > 0)
            {
                Console.Printf("COMBAT_SMOKE_FAIL axe hit 3 enemy HP=%d", mapEnemy.health);
                return;
            }
            return;
        }
        if (phase == 4 && level.maptime >= 40)
        {
            phase = 5;
            if (hero.standaloneXP != 25 || hero.standaloneLevel != 1 ||
                blue.Amount != 31 || green.Amount != 35)
            {
                Console.Printf("COMBAT_SMOKE_FAIL first reward XP=%d L=%d mana=%d/%d",
                    hero.standaloneXP, hero.standaloneLevel, blue.Amount, green.Amount);
                return;
            }
            mapEnemy.A_StandaloneReward();
            if (hero.standaloneXP != 25 || green.Amount != 35)
            {
                Console.Printf("COMBAT_SMOKE_FAIL duplicate reward XP=%d green=%d",
                    hero.standaloneXP, green.Amount);
                return;
            }
            healthBeforeBatch = hero.health;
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
        if (phase == 5 && level.maptime >= 45)
        {
            phase = 6;
            if (hero.standaloneLevel != 4 || hero.standaloneXP != 8 ||
                hero.standaloneNextXP != 246 || hero.GetMaxHealth(false) != 115 ||
                hero.health != healthBeforeBatch + 15 || green.Amount != 115 ||
                CountPickups() <= initialPickups)
            {
                Console.Printf("COMBAT_SMOKE_FAIL multi-level L=%d XP=%d/%d HPmax=%d green=%d drops=%d",
                    hero.standaloneLevel, hero.standaloneXP, hero.standaloneNextXP,
                    hero.GetMaxHealth(false), green.Amount, CountPickups());
                return;
            }
            green.Amount = 198;
            Actor foe = Actor.Spawn("ARPGStandaloneEnemy", (128, 0, 0));
            foe.DamageMobj(hero, hero, 66, 'Melee');
            return;
        }
        if (phase == 6 && level.maptime >= 50)
        {
            phase = 7;
            if (green.Amount != 200 || hero.standaloneXP != 33)
            {
                Console.Printf("COMBAT_SMOKE_FAIL mana cap green=%d XP=%d", green.Amount, hero.standaloneXP);
                return;
            }
            blue.Amount = 200;
            int healthBeforeLargeXP = hero.health;
            hero.AddStandaloneXP(1000);
            if (hero.standaloneLevel != 7 || hero.standaloneXP != 7 ||
                hero.standaloneNextXP != 605 || hero.GetMaxHealth(false) != 130 ||
                hero.health != healthBeforeLargeXP + 15)
            {
                Console.Printf("COMBAT_SMOKE_FAIL large XP L=%d XP=%d/%d HPmax=%d",
                    hero.standaloneLevel, hero.standaloneXP, hero.standaloneNextXP,
                    hero.GetMaxHealth(false));
                return;
            }
            return;
        }
        if (phase == 7 && level.maptime >= 86)
        {
            phase = 8;
            if (blue.Amount != 200 || green.Amount != 200)
                Console.Printf("COMBAT_SMOKE_FAIL mana maximum blue=%d green=%d", blue.Amount, green.Amount);
            else
                Console.Printf("COMBAT_SMOKE_PASS axe_hits=3 level=%d XP=%d/%d HPmax=%d mana=%d/%d pickups=%d",
                    hero.standaloneLevel, hero.standaloneXP, hero.standaloneNextXP,
                    hero.GetMaxHealth(false), blue.Amount, green.Amount, CountPickups());
        }
    }
}
