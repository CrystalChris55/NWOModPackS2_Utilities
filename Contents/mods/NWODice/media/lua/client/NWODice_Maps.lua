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

NWODiceMaps.AssaultRifles =
{
    ["Base.AC556"] = true,
    ["Base.AC556Short"] = true,
    ["Base.AK47"] = true,
    ["Base.AK47Bayonet"] = true,
    ["Base.AR15"] = true,
    ["Base.AR15Bayonet"] = true,
    ["Base.AR15Short"] = true,
    ["Base.BrowningAR"] = true,
    ["Base.BrowningARShort"] = true,
    ["Base.M733"] = true,
    ["Base.TLOG_AssaultRifle"] = true,
    ["Base.FN_FAL"] = true,
    ["Base.FN_FALShort"] = true,
    ["Base.TLOG_Specter"] = true,
    ["Base.ScrapGatling"] = true,
    ["Base.Mac10"] = true,
    ["Base.AssaultRifle"] = true,
    ["Base.AssaultRifleBayonet"] = true,
    ["Base.AssaultRifleShort"] = true,
    ["Base.M16A2"] = true,
    ["Base.M16A2BayonetM16A2Short"] = true,
    ["Base.M3Grease"] = true,
    ["Base.M60"] = true,
    ["Base.M633"] = true,
    ["Base.MP5"] = true,
    ["Base.TLOG_MPX"] = true,
    ["Base.TLOG_FullAutoRifle"] = true,
    ["Base.SARB"] = true,
    ["Base.SAR"] = true,
    ["Base.SSMGUnfolded"] = true,
    ["Base.SSMGFolded"] = true,
    ["Base.UZI"] = true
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
