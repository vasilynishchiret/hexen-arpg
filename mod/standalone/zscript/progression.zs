// Copyright (C) 2026 Vasily Nishchiret
// SPDX-License-Identifier: GPL-3.0-or-later
// Standalone copies of the currently used ARPG progression constants.
// No Hexen actor or resource classes are referenced here.

class ARPGStandaloneBalance : Object
{
    const START_XP = 100;
    const XP_GROWTH_PERCENT = 135;
    const HP_PER_LEVEL = 5;
    const BLUE_REGEN_TICS = 35;
    const GREEN_MANA_PER_KILL = 5;
    const START_MANA1 = 30;
    const START_MANA2 = 30;
    const BASE_MANA_MAX = 200;
    const ENEMY_XP = 25;
}

class ARPGStandaloneMana1 : Ammo
{
    Default
    {
        Inventory.Amount 1;
        Inventory.MaxAmount ARPGStandaloneBalance.BASE_MANA_MAX;
        Tag "Blue mana";
    }
}

class ARPGStandaloneMana2 : Ammo
{
    Default
    {
        Inventory.Amount 1;
        Inventory.MaxAmount ARPGStandaloneBalance.BASE_MANA_MAX;
        Tag "Green mana";
    }
}

class ARPGStandaloneManaRegen : EventHandler
{
    override void WorldTick()
    {
        for (int i = 0; i < MAXPLAYERS; i++)
        {
            let hero = ARPGStandalonePlayer(players[i].mo);
            if (hero == null || hero.health <= 0) continue;
            hero.standaloneManaTicks++;
            if (hero.standaloneManaTicks >= ARPGStandaloneBalance.BLUE_REGEN_TICS)
            {
                hero.standaloneManaTicks -= ARPGStandaloneBalance.BLUE_REGEN_TICS;
                hero.GiveInventory("ARPGStandaloneMana1", 1);
            }
        }
    }
}
