// Copyright (C) 2026 Vasily Nishchiret
// SPDX-License-Identifier: GPL-3.0-or-later

class ARPGStandalonePlayer : PlayerPawn
{
    Default
    {
        Health 100;
        Radius 16;
        Height 56;
        Speed 1;
        Player.DisplayName "Explorer";
        Player.ViewHeight 41;
        Player.JumpZ 8;
        Player.StartItem "ARPGStandaloneWeapon";
        Player.WeaponSlot 1, "ARPGStandaloneWeapon";
    }
    int standaloneXP;

    void AddStandaloneXP(int amount)
    {
        if (amount > 0) standaloneXP += amount;
    }
    override void PostBeginPlay()
    {
        Super.PostBeginPlay();
        if (level.MapName == 'MAP01')
        {
            // The single test token is independent of engine game actor tables.
            let tokens = ThinkerIterator.Create("ARPGStandalonePickup");
            if (tokens.Next() == null)
                Spawn("ARPGStandalonePickup", (160, 0, 0));
        }
    }
    States
    {
    Spawn:
        ARPL A -1;
        Loop;
    See:
        ARPL A 4;
        Loop;
    Pain:
        ARPL A 4;
        Goto Spawn;
    Death:
        ARPL A -1;
        Stop;
    }
}

class ARPGStandalonePuff : Actor
{
    Default { +NOBLOCKMAP +NOGRAVITY }
    States
    {
    Spawn:
        ARFX A 5 Bright;
        Stop;
    }
}

class ARPGStandaloneWeapon : Weapon
{
    Default
    {
        Weapon.SelectionOrder 100;
        Weapon.SlotNumber 1;
        Weapon.AmmoUse1 0;
        Tag "Training axe";
    }
    States
    {
    Ready:
        ARXA A 1 A_WeaponReady;
        Loop;
    Select:
        ARXA A 1 A_Raise;
        Loop;
    Deselect:
        ARXA A 1 A_Lower;
        Loop;
    Fire:
        ARXA B 4 Offset(15, 32) A_StartSound("arpg/axe/swing", CHAN_WEAPON);
        ARXA C 3 Offset(15, 32);
        ARXA D 2 Offset(15, 32);
        ARXA D 1 Offset(-5, 70) A_CustomPunch(22, false, 0, "ARPGStandaloneAxePuff", 96);
        ARXA D 2 Offset(-25, 90);
        ARXA E 1 Offset(15, 32);
        ARXA E 2 Offset(10, 54);
        ARXA E 7 Offset(10, 150);
        ARXA A 1 Offset(0, 60);
        ARXA A 1 Offset(0, 52);
        ARXA A 1 Offset(0, 44);
        ARXA A 1 Offset(0, 36);
        ARXA A 1;
        Goto Ready;
    Spawn:
        ARXA A -1;
        Stop;
    }
}

class ARPGStandalonePickup : Inventory
{
    Default
    {
        Inventory.Amount 1;
        Inventory.MaxAmount 20;
        Inventory.PickupMessage "Picked up a prototype token";
        +FLOATBOB;
        +SPECIAL;
    }
    States
    {
    Spawn:
        ARIT A -1 Bright;
        Stop;
    }
}

class ARPGStandaloneStatusBar : BaseStatusBar
{
    HUDFont numberFont;

    override void Init()
    {
        Super.Init();
        numberFont = HUDFont.Create("ConsoleFont");
    }

    override void Draw(int state, double ticFrac)
    {
        Super.Draw(state, ticFrac);
        if (CPlayer == null || CPlayer.mo == null) return;
        let tokens = CPlayer.mo.FindInventory("ARPGStandalonePickup");
        BeginHUD();
        let hero = ARPGStandalonePlayer(CPlayer.mo);
        DrawString(numberFont, String.Format("HP %d  XP %d  Tokens %d",
            CPlayer.health, hero == null ? 0 : hero.standaloneXP,
            tokens == null ? 0 : tokens.Amount), (8, 8),
            0, Font.CR_GOLD);
    }
}
