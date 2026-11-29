// Copyright (C) 2026 Vasily Nishchiret
// SPDX-License-Identifier: GPL-3.0-or-later
// Independent standalone combat actors. These use only base UZDoom APIs.

class ARPGStandaloneAxePuff : Actor
{
    Default { +NOBLOCKMAP +NOGRAVITY +PUFFONACTORS }
    States
    {
    Spawn:
        ARXA RSTUVWX 4 Bright;
        Stop;
    }
}

class ARPGStandaloneEnemy : Actor
{
    Actor lastPlayer;
    bool rewarded;

    Default
    {
        Health 66;
        Radius 20;
        Height 56;
        Speed 5;
        PainChance 128;
        Mass 150;
        Monster;
        Tag "Training foe";
        AttackSound "arpg/enemy/attack";
        PainSound "arpg/enemy/pain";
        DeathSound "arpg/enemy/death";
    }

    override int DamageMobj(Actor inflictor, Actor source, int damage, Name mod,
        int flags, double angle)
    {
        if (damage > 0 && source is "ARPGStandalonePlayer") lastPlayer = source;
        return Super.DamageMobj(inflictor, source, damage, mod, flags, angle);
    }

    void A_StandaloneStrike()
    {
        if (target == null || target.health <= 0 || !CheckMeleeRange(64)) return;
        A_StartSound(AttackSound, CHAN_WEAPON);
        target.DamageMobj(self, self, 6, 'Melee');
    }

    void A_StandaloneReward()
    {
        if (rewarded) return;
        rewarded = true;
        let hero = ARPGStandalonePlayer(lastPlayer);
        if (hero == null) return;
        hero.AddStandaloneXP(ARPGStandaloneBalance.ENEMY_XP);
        hero.GiveInventory("ARPGStandaloneMana2", ARPGStandaloneBalance.GREEN_MANA_PER_KILL);
        if (random[StandaloneDrop](0, 1) == 0)
            Actor.Spawn("ARPGStandalonePickup", Pos);
    }

    States
    {
    Spawn:
        ARET A 10 A_Look;
        Loop;
    See:
        ARET ABCD 5 A_Chase;
        Loop;
    Melee:
        ARET EF 6 A_FaceTarget;
        ARET G 8 A_StandaloneStrike;
        Goto See;
    Pain:
        ARET H 7 A_Pain;
        Goto See;
    Death:
        ARET I 4 A_StandaloneReward;
        ARET J 4 A_Scream;
        ARET KL 4;
        ARET M 4 A_NoBlocking;
        ARET NOP 4;
        ARET Q -1;
        Stop;
    XDeath:
        AREB A 4 A_StandaloneReward;
        AREB B 4 A_Scream;
        AREB CD 4;
        AREB E 4 A_NoBlocking;
        AREB FGHIJK 4;
        AREB L -1;
        Stop;
    Ice:
        ARET R 5;
        ARET R 1;
        Goto Death;
    }
}
