local NWODiceMaps = {}

NWODiceMaps.DiceMap =
{
    ["Melee Attack Roll"] = "Melee Attack",
    ["Melee Defence Roll"] = "Melee Defence",
    ["Ranged Attack Roll"] = "Ranged Attack",
    ["Ranged Defence Roll"] = "Ranged Defence",

    ["Hiding Roll"] = "Hiding",
    ["Perception Roll"] = "Perception",
    ["Skill Roll"] = "Skill",

    ["Robustness Roll"] = "Robustness",
    ["Resolve Roll"] = "Resolve",

    ["Death Roll"] = "Death",
    ["Injury Roll"] = "Injury",
}

NWODiceMaps.CategoriesMap =
{
    ["Blunt"] = "LongBlunt",
    ["SmallBlunt"] = "ShortBlunt",
    ["Spear"] = "Spear",
    ["LongBlade"] = "LongBlade",
    ["SmallBlade"] = "ShortBlade",
    ["Axe"] = "Axe",

}

NWODiceMaps.PerksMap =
{
    ["LongBlunt"] = Perks.Blunt,
    ["ShortBlunt"] = Perks.SmallBlunt,
    ["Spear"] = Perks.Spear,
    ["LongBlade"] = Perks.LongBlade,
    ["ShortBlade"] = Perks.SmallBlade,
    ["Axe"] = Perks.Axe,
}

NWODiceMaps.Handguns =
{
    ["Base.Pistol"] = true,
    ["Base.Pistol2"] = true,
    ["Base.Pistol3"] = true,
    ["Base.Pistol_M45A1"] = true,
    ["Base.Glock17"] = true,
    ["Base.ColtAce"] = true,
    ["Base.Pistol_Compact"] = true,
    ["Base.FN57"] = true,
    ["Base.CP33"] = true,
    ["Base.CZ75"] = true,
    ["Base.454CasullAuto_Black"] = true,
    ["Base.454CasullAuto_Silver"] = true,
    ["Base.MK2"] = true,
    ["Base.MK2SD"] = true,
    ["Base.MK23SOCOM"] = true,
    ["Base.TEC9"] = true,
    ["Base.Makarov"] = true,
    ["Base.USP45"] = true,
    ["SGuns.ScrapPistol"] = true,
    ["IvyMod.PipePistol9mm"] = true,
    ["IvyMod.PipePistol45"] = true,
    ["IvyMod.Welrod"] = true,
    ["IvyMod.Ambassador"] = true,
    ["IvyMod.Tracker"] = true,
}

NWODiceMaps.Revolvers =
{
    ["Base.Revolver"] = true,
    ["Base.Revolver_Long"] = true,
    ["Base.Revolver_Short"] = true,
    ["Base.Revolver_M29"] = true,
    ["Base.ColtPython"] = true,
    ["Base.ColtPythonStubby"] = true,
    ["Base.ColtPythonHunter"] = true,
    ["Base.ColtAnaconda"] = true,
    ["Base.ColtPeacemaker"] = true,
    ["Base.ColtSingleAction22"] = true,
    ["IvyMod.3shot"] = true,
    ["IvyMod.ScrapColt"] = true,
    ["IvyMod.ScrapColt45"] = true,
}

NWODiceMaps.Shotguns =
{
    ["Base.DoubleBarrelShotgun"] = true,
    ["Base.DoubleBarrelShotgunSawnoff"] = true,
    ["Base.Shotgun"] = true,
    ["Base.ShotgunSawnoff"] = true,
    ["Base.Mossberg500"] = true,
    ["Base.Mossberg500Tactical"] = true,
    ["Base.Remington870Wood"] = true,
    ["Base.Remington870Sawnoff"] = true,
    ["Base.SPAS12"] = true,
    ["Base.LAW12"] = true,
    ["Base.ShotgunShort"] = true,
    ["Base.DoubleBarrelShotgunShort"] = true,
    ["Base.OUShotgun"] = true,
    ["Base.OUShotgunShort"] = true,
    ["Base.OUShotgunSawnoff"] = true,
    ["Base.M1887"] = true,
    ["Base.M1887Short"] = true,
    ["Base.M1887Sawn"] = true,
    ["Base.AA12"] = true,
    ["Base.AssaultRifleMasterkeyShotgun"] = true,
    ["Base.M2400_Shotgun"] = true,
    ["Base.MP153"] = true,
    ["Base.MP153sawn"] = true,
    ["Base.Saiga12"] = true,
    ["IvyMod.ScrapDB"] = true,
    ["IvyMod.ScrapDBSideBySide"] = true,
    ["IvyMod.ShotgunPistol"] = true,
    ["IvyMod.Thunderdrum"] = true,
}

NWODiceMaps.BoltActionRifles =
{
    ["Base.VarmintRifle"] = true,
    ["Base.VarmintRifle_Sawn"] = true,
    ["Base.HuntingRifle"] = true,
    ["Base.HuntingRifle_Sawn"] = true,
    ["Base.Rugerm7722"] = true,
    ["Base.Rugerm7722_Sawn"] = true,
    ["Base.M24Rifle"] = true,
    ["Base.SniperRifle"] = true,
    ["Base.M1903Springfield"] = true,
    ["Base.M1903Springfield_Sawn"] = true,
    ["Base.Winchester77"] = true,
    ["Base.Winchester77_Sawn"] = true,
    ["Base.M2400_Rifle"] = true,
    ["Base.Mosin"] = true,
    ["Base.SV98"] = true,
    ["SGuns.SSR"] = true,
    ["IvyMod.Piperifle9mm"] = true,
    ["IvyMod.Piperifle9mmMag"] = true,
    ["IvyMod.Piperifle45"] = true,
    ["IvyMod.Piperifle45Mag"] = true,
    ["IvyMod.Martini"] = true,
    ["IvyMod.HuntingRifle223"] = true,
    ["IvyMod.HuntingRifleIVY"] = true,
    ["IvyMod.Mini14"] = true,
    ["IvyMod.SniperRifle"] = true,
    ["IvyMod.BullpupSniper"] = true,
}

NWODiceMaps.LeverActionRifles =
{
    ["Base.LeverRifle"] = true,
    ["Base.Winchester94"] = true,
    ["Base.Winchester73"] = true,
    ["Base.Rossi92"] = true,
    ["Base.Winchester94Sawn"] = true,
    ["Base.Winchester73Sawn"] = true,
    ["Base.Rossi92Sawn"] = true,
    ["IvyMod.LeverCarbine38"] = true,
    ["IvyMod.LeverRifle44Mag"] = true,
    ["IvyMod.LeverCarbine45"] = true,
    ["IvyMod.LeverRifle45"] = true,
}

NWODiceMaps.AssaultRifles =
{
    ["Base.AssaultRifle"] = true,
    ["Base.AssaultRifleBayonet"] = true,
    ["Base.AssaultRifleShort"] = true,
    ["Base.FN_FAL"] = true,
    ["Base.CAR15"] = true,
    ["Base.CAR15D"] = true,
    ["Base.CAR15DFolded"] = true,
    ["Base.FN_FALShort"] = true,
    ["Base.M16A2"] = true,
    ["Base.M16A2Bayonet"] = true,
    ["Base.M16A2Short"] = true,
    ["Base.M733"] = true,
    ["Base.AR15"] = true,
    ["Base.AR15Bayonet"] = true,
    ["Base.AR15Short"] = true,
    ["Base.Mini14"] = true,
    ["Base.Mini14Short"] = true,
    ["Base.Mini14Folded"] = true,
    ["Base.Mini14Unfolded"] = true,
    ["Base.AC556"] = true,
    ["Base.AC556Short"] = true,
    ["Base.BrowningAR"] = true,
    ["Base.BrowningARShort"] = true,
    ["Base.AK47"] = true,
    ["Base.AK47Bayonet"] = true,
    ["Base.AK47S"] = true,
    ["Base.TLOG_AssaultRifle"] = true,
    ["Base.TLOG_Specter"] = true,
    ["Base.TLOG_FullAutoRifle"] = true,
    ["Base.SARB"] = true,
    ["Base.SAR"] = true,
    ["Base.SKS"] = true,
    ["Base.SKSMag"] = true,
    ["Base.SKSMagShort"] = true,
    ["Base.SKSShort"] = true,
    ["Base.SKSBayonet"] = true,
    ["Base.SKSMagBayonet"] = true,
    ["Base.AssaultRifle2"] = true,
    ["Base.M14A1"] = true,
    ["Base.M1Garand"] = true,
    ["Base.scar17"] = true,
    ["Base.M4A1"] = true,
    ["Base.Block2"] = true,
    ["Base.SPR"] = true,
    ["Base.SPRSD"] = true,
    ["Base.n418sd"] = true,
    ["Base.n418"] = true,
    ["Base.1522"] = true,
    ["Base.AssaultRifleMasterkey"] = true,
    ["Base.HK416"] = true,
    ["Base.Galil"] = true,
    ["Base.AK104"] = true,
    ["Base.AK105"] = true,
    ["Base.AK74"] = true,
    ["Base.AKS74U"] = true,
    ["Base.SVD"] = true,
    ["Base.SVT40"] = true,
    ["Base.VSS"] = true,
    ["SGuns.SAR"] = true,
    ["SGuns.SARB"] = true,
    ["IvyMod.Bastard"] = true,
    ["IvyMod.ScrapAK"] = true,
}

NWODiceMaps.LMGs =
{
    ["Base.M60"] = true,
    ["Base.M249"] = true,
    ["Base.PKM"] = true,
    ["SGuns.ScrapGatling"] = true,
}

NWODiceMaps.SMGs =
{
    ["Base.MP5"] = true,
    ["Base.MP5SD"] = true,
    ["Base.MP5Unfolded"] = true,
    ["Base.MP5Folded"] = true,
    ["Base.UZI"] = true,
    ["Base.UziFolded"] = true,
    ["Base.UziUnfolded"] = true,
    ["Base.M633"] = true,
    ["Base.Mac10"] = true,
    ["Base.MAC10Folded"] = true,
    ["Base.MAC10Unfolded"] = true,
    ["Base.M3Grease"] = true,
    ["Base.TLOG_MPX"] = true,
    ["Base.SSMGUnfolded"] = true,
    ["Base.SSMGFolded"] = true,
    ["Base.P90"] = true,
    ["Base.MP7"] = true,
    ["Base.Vector45"] = true,
    ["Base.Vector9"] = true,
    ["Base.Bizon"] = true,
    ["Base.UMP45"] = true,
    ["Base.Vityaz"] = true,
    ["Base.PPSH"] = true,
    ["SGuns.SSMGUnfolded"] = true,
    ["SGuns.SSMGFolded"] = true,
    ["SGuns.ScrapSMG"] = true,
    ["IvyMod.STEN"] = true,
    ["IvyMod.VectorSMG"] = true,
}

NWODiceMaps.Crossbows =
{
    ["KCMweapons.HandCrossbow"] = true,
    ["KCMweapons.KCM_Compound"] = true,
    ["KCMweapons.KCM_Compound02"] = true,
    ["KCMweapons.KCM_Handmade"] = true,
    ["KCMweapons.KCM_Handmade02"] = true,
}

NWODiceMaps.Flamethrowers =
{
    ["Base.TLOG_Flamethrower"] = true,
}

NWODiceMaps.SkillRollMap =
{
    ["Cooking"] = Perks.Cooking,
    ["Carpentry"] = Perks.Woodwork,
    ["Farming"] = Perks.Farming,
    ["Fishing"] = Perks.Fishing,
    ["Trapping"] = Perks.Trapping,
    ["Foraging"] = Perks.PlantScavenging,
    ["First Aid"] = Perks.Doctor,
    ["Electrical"] = Perks.Electricity,
    ["Metalworking"] = Perks.MetalWelding,
    ["Mechanics"] = Perks.Mechanics,
    ["Tailoring"] = Perks.Tailoring,
    ["Reloading"] = Perks.Reloading,
    ["Nimble"] = Perks.Nimble,
    ["Strength"] = Perks.Strength,
    ["Fitness"] = Perks.Fitness,
}

NWODiceMaps.InjuriesMap =
{
    [20] = "Battle-Hardened",
    [19] = "Heavily Injured",
    [18] = "Scarred",
    [17] = "Impaired Hearing",
    [16] = "Mental Scar",
    [15] = "Limp",
    [14] = "Blurred Vision",
    [13] = "Spinal Injury",
    [12] = "Damaged Muscles",
    [11] = "Damaged Nerves",
    [10] = "Missing Eye",
    [9] = "Missing Fingers",
    [8] = "Badly Healed Limb",
    [7] = "Damaged Organs",
    [6] = "Brain Damage",
    [5] = "Damaged Tendons",
    [4] = "Mental Trauma",
    [3] = "Missing Leg",
    [2] = "Missing Arm",
    [1] = "Blind",
}

NWODiceMaps.CooldownGroups = {
    Dice = "Dice",
    Toggle = "Toggle",
    DeathInjury = "DeathInjury",
    ArmourHP = "ArmourHP",
    EndTurn = "EndTurn"
}


function NWODiceMaps.getCooldownTime(group)
    return SandboxVars.NWODice[group .. "Cooldown"] or 500
end

NWODiceMaps.ActiveCooldowns = {}

return NWODiceMaps