local NWODiceModifiers = {}

--[[
Robustness → ROB
Perception → PER
Initiative → INI
Stealth → STL
Resolve → RSV

Ranged Attack → RATK
Ranged Defense → RDEF
Melee Attack → MATK
Melee Defense → MDEF
]]

NWODiceModifiers.Traits =
{
    ["ThickSkinned"] = { ROB = 2 },
    ["KeenHearing"] = { PER = 2 },
    ["NWODiceHeavyLifter"] = { ROB = 1 },
    ["IronGut"] = { ROB = 1 },
    ["NightVision"] = { PER = 2 },
    ["AdrenalineJunkie"] = { INI = 2 },
    ["Graceful"] = { STL = 2 },
    ["FastHealer"] = { ROB = 1 },
    ["Resilient"] = { ROB = 1 },
    ["Brave"] = { RSV = 2 },
    ["Inconspicuous"] = { STL = 2 },
    ["EagleEyed"] = { RATK = 1, PER = 2 },
    ["Desensitized"] = { RSV = 4 },
    ["ProneToIllness"] = { ROB = -1 },
    ["SlowHealer"] = { ROB = -1 },
    ["Thinskinned"] = { ROB = -2 },
    ["WeakStomach"] = { ROB = -1 },
    ["Hemophobic"] = { RSV = -1 },
    ["Agoraphobic"] = { RSV = -2 },
    ["Claustophobic"] = { RSV = -2 },
    ["Cowardly"] = { RSV = -2 },
    ["Pacifist"] = { INI = -2, RATK = -1, MATK = -1,},
    ["ShortSighted"] = { RATK = -1, PER = -1 },
    ["Clumsy"] = { STL = -2 },
    ["Conspicuous"] = { STL = -2 },
    ["HardOfHearing"] = { PER = -2 },
    ["Deaf"] = { PER = -4 },
    ["Smoker"] = { ROB = -1 },
    ["NWODiceWastelander"] = { RSV = 1 },
    ["NWODiceBunkerDweller"] = { ROB = 1 },
    ["NWODiceBattleHardened"] = { RSV = 2 },
    ["NWODiceScarred"] = { ROB = -1, RSC = 1 },
    ["NWODiceImpairedHearing"] = { PER = -1 },
    ["NWODiceMentalScar"] = { RSV = -1 },
    ["NWODiceLimp"] = { INI = -1 },
    ["NWODiceBlurredVision"] = { PER = -2 },
    ["NWODiceSpinalInjury"] = { ROB = -2 },
    ["NWODiceDamagedMuscles"] = { INI = -2 },
    ["NWODiceDamagedNerves"] = { RSV = -1, ROB = -2 },
    ["NWODiceMissingEye"] = { RATK = -1, PER = -2 },
    ["NWODiceMissingFingers"] = { MATK = -1, MDEF = -1 },
    ["NWODiceBadlyHealedLimb"] = { MATK = -2, MDEF = -2 },
    ["NWODiceDamagedOrgans"] = { MATK = -1, MDEF = -1, ROB = 2 },
    ["NWODiceBrainDamage"] = { PER = -4, INI = -2, RSV = 4 },
    ["NWODiceDamagedTendons"] = { RATK = -1, RDEF = -1, MATK = -1, MDEF = -1, ROB = -2 },
    ["NWODiceMentalTrauma"] = { RSV = -6 },
    ["NWODiceMissingLeg"] = { INI = -4, ROB = -1 },
    ["NWODiceMissingArm"] = { RATK = -3, MATK = -3, MDEF = -3 },
    ["NWODiceBlind"] = { RATK = -5, RDEF = -5, MATK = -5, MDEF = -5, PER = -5 },
}

return NWODiceModifiers
