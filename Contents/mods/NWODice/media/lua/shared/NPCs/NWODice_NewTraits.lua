local addTrait = ProfessionFramework.addTrait

addTrait('NWODiceFastCoagulation', {
    name = "UI_trait_NWODiceFastCoagulation",
    description = "UI_trait_NWODiceFastCoagulationDesc",
    cost = 0,
    profession = true,
})

addTrait('NWODiceHeavyLifter', {
    name = "UI_trait_NWODiceHeavyLifter",
    description = "UI_trait_NWODiceHeavyLifterDesc",
    cost = 0,
    profession = true,
})

addTrait('NWODiceStrong', {
    name = "UI_trait_strong",
    description = "UI_trait_strongdesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Strength] = 2,
    },
    exclude = { "NWODiceWeak", "NWODiceVeryWeak" }
})

addTrait('NWODiceVeryStrong', {
    name = "UI_trait_verystrong",
    description = "UI_trait_verystrongdesc",
    cost = 4,
    profession = false,
    xp = {
        [Perks.Strength] = 4,
    },
    exclude = { "NWODiceWeak", "NWODiceVeryWeak", "NWODiceStrong" }
})

 addTrait('NWODiceWeak', {
     name = "UI_trait_NWODiceWeak",
     description = "UI_trait_NWODiceWeakDesc",
     cost = -2,
     profession = false,
     xp = {
         [Perks.Strength] = -2,
     },
     exclude = { "NWODiceVeryWeak" }
 })

addTrait('NWODiceVeryWeak', {
     name = "UI_trait_NWODiceVeryWeak",
     description = "UI_trait_NWODiceVeryWeakDesc",
     cost = -4,
     profession = false,
     xp = {
         [Perks.Strength] = -4,
     },
 })

addTrait('NWODiceFit', {
    name = "UI_trait_fit",
    description = "UI_trait_fitdesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Fitness] = 2,
    },
    exclude = { "NWODiceUnfit", "NWODiceVeryUnfit" }
})

addTrait('NWODiceVeryFit', {
    name = "UI_trait_veryfit",
    description = "UI_trait_veryfitdesc",
    cost = 4,
    profession = false,
    xp = {
        [Perks.Fitness] = 4,
    },
    exclude = { "NWODiceUnfit", "NWODiceVeryUnfit", "NWODiceFit" }
})


 addTrait('NWODiceUnfit', {
     name = "UI_trait_NWODiceUnfit",
     description = "UI_trait_NWODiceUnfitDesc",
     cost = -2,
     profession = false,
     xp = {
         [Perks.Fitness] = -2,
     },
     exclude = { "NWODiceVeryUnfit" }
 })

 addTrait('NWODiceVeryUnfit', {
     name = "UI_trait_NWODiceVeryUnfit",
     description = "UI_trait_NWODiceVeryUnfitDesc",
     cost = -4,
     profession = false,
     xp = {
         [Perks.Fitness] = -4,
     },
 })

--[[
===================================
===================================
AMATEUR TRAITS
===================================
===================================
]]

addTrait('NWODiceAmateurDoctor', {
    name = "UI_trait_NWODiceAmateurDoctor",
    description = "UI_trait_NWODiceAmateurDoctorDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.Doctor] = 1,
    },
    exclude = { "NWODiceExperiencedDoctor", "NWODiceExpertDoctor" }
})

addTrait('NWODiceAmateurMechanic', {
    name = "UI_trait_NWODiceAmateurMechanic",
    description = "UI_trait_NWODiceAmateurMechanicDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.Mechanics] = 1,
    },
    exclude = { "NWODiceExperiencedMechanic", "NWODiceExpertMechanic" }
})

addTrait('NWODiceAmateurMetalworker', {
    name = "UI_trait_NWODiceAmateurMetalworker",
    description = "UI_trait_NWODiceAmateurMetalworkerDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.MetalWelding] = 1,
    },
    exclude = { "NWODiceExperiencedMetalworker", "NWODiceExpertMetalworker" }
})

addTrait('NWODiceAmateurHomesteader', {
    name = "UI_trait_NWODiceAmateurHomesteader",
    description = "UI_trait_NWODiceAmateurHomesteaderDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.Farming] = 1,
        [Perks.Cooking] = 1,
        [Perks.Woodwork] = 1,
    },
    exclude = { "NWODiceExperiencedHomesteader", "NWODiceExpertHomesteader" }
})

addTrait('NWODiceAmateurShooter', {
    name = "UI_trait_NWODiceAmateurShooter",
    description = "UI_trait_NWODiceAmateurShooterDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.Aiming] = 1,
        [Perks.Reloading] = 1,
    },
    exclude = { "NWODiceExperiencedShooter", "NWODiceExpertShooter" }
})

addTrait('NWODiceAmateurOutdoorsman', {
    name = "UI_trait_NWODiceAmateurOutdoorsman",
    description = "UI_trait_NWODiceAmateurOutdoorsmanDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.PlantScavenging] = 1,
        [Perks.Fishing] = 1,
        [Perks.Trapping] = 1,
    },
    exclude = { "NWODiceExperiencedOutdoorsman", "NWODiceExpertOutdoorsman" }
})

addTrait('NWODiceAmateurAthlete', {
    name = "UI_trait_NWODiceAmateurAthlete",
    description = "UI_trait_NWODiceAmateurAthleteDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.Sprinting] = 1,
        [Perks.Nimble] = 1,
    },
    exclude = { "NWODiceExperiencedAthlete", "NWODiceExpertAthlete" }
})

addTrait('NWODiceAmateurRogue', {
    name = "UI_trait_NWODiceAmateurRogue",
    description = "UI_trait_NWODiceAmateurRogueDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.Lightfoot] = 1,
        [Perks.Sneak] = 1,
    },
    exclude = { "NWODiceExperiencedRogue", "NWODiceExpertRogue" }
})

addTrait('NWODiceAmateurFighterSurvival', {
    name = "UI_trait_NWODiceAmateurFighterSurvival",
    description = "UI_trait_NWODiceAmateurFighterSurvivalDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.Axe] = 1,
        [Perks.Spear] = 1,
        [Perks.Maintenance] = 1,
    },
    exclude = { "NWODiceExperiencedFighterSurvival", "NWODiceExpertFighterSurvival" }
})

addTrait('NWODiceAmateurFighterBlunt', {
    name = "UI_trait_NWODiceAmateurFighterBlunt",
    description = "UI_trait_NWODiceAmateurFighterBluntDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.Blunt] = 1,
        [Perks.SmallBlunt] = 1,
        [Perks.Maintenance] = 1,
    },
    exclude = { "NWODiceExperiencedFighterBlunt", "NWODiceExpertFighterBlunt" }
})

addTrait('NWODiceAmateurFighterBlade', {
    name = "UI_trait_NWODiceAmateurFighterBlade",
    description = "UI_trait_NWODiceAmateurFighterBladeDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.LongBlade] = 1,
        [Perks.SmallBlade] = 1,
        [Perks.Maintenance] = 1,
    },
    exclude = { "NWODiceExperiencedFighterBlade", "NWODiceExpertFighterBlade" }
})

--[[
===================================
===================================
EXPERIENCED TRAITS
===================================
===================================
]]


addTrait('NWODiceExperiencedDoctor', {
    name = "UI_trait_NWODiceExperiencedDoctor",
    description = "UI_trait_NWODiceExperiencedDoctorDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Doctor] = 2,
    },
})

addTrait('NWODiceExperiencedMechanic', {
    name = "UI_trait_NWODiceExperiencedMechanic",
    description = "UI_trait_NWODiceExperiencedMechanicDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Mechanics] = 2,
    },
})

addTrait('NWODiceExperiencedMetalworker', {
    name = "UI_trait_NWODiceExperiencedMetalworker",
    description = "UI_trait_NWODiceExperiencedMetalworkerDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.MetalWelding] = 2,
    },
    recipes = {
        "Build Furnace",
        "Build Anvil",
        "Build Grindstone",
        "Craft Bellows",
        "Melt Anvil",
        "Prepare Wood for Charcoal Pit",
        "Build Charcoal Pit",
        "Craft Mold",
        "Fill Mold",
        "Craft Tongs",
        "Forge Tongs",
        "Forge Hand Drill",
        "Forge Metal Cutter",
    },
})

addTrait('NWODiceExperiencedHomesteader', {
    name = "UI_trait_NWODiceExperiencedHomesteader",
    description = "UI_trait_NWODiceExperiencedHomesteaderDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Farming] = 2,
        [Perks.Cooking] = 2,
        [Perks.Woodwork] = 2,
    },
})

addTrait('NWODiceExperiencedShooter', {
    name = "UI_trait_NWODiceExperiencedShooter",
    description = "UI_trait_NWODiceExperiencedShooterDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Aiming] = 2,
        [Perks.Reloading] = 2,
    },
})

addTrait('NWODiceExperiencedOutdoorsman', {
    name = "UI_trait_NWODiceExperiencedOutdoorsman",
    description = "UI_trait_NWODiceExperiencedOutdoorsmanDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.PlantScavenging] = 2,
        [Perks.Fishing] = 2,
        [Perks.Trapping] = 2,
    },
})

addTrait('NWODiceExperiencedAthlete', {
    name = "UI_trait_NWODiceExperiencedAthlete",
    description = "UI_trait_NWODiceExperiencedAthleteDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Sprinting] = 2,
        [Perks.Nimble] = 2,
    },
})

addTrait('NWODiceExperiencedRogue', {
    name = "UI_trait_NWODiceExperiencedRogue",
    description = "UI_trait_NWODiceExperiencedRogueDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Lightfoot] = 2,
        [Perks.Sneak] = 2,
    },
})

addTrait('NWODiceExperiencedFighterSurvival', {
    name = "UI_trait_NWODiceExperiencedFighterSurvival",
    description = "UI_trait_NWODiceExperiencedFighterSurvivalDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Axe] = 2,
        [Perks.Spear] = 2,
        [Perks.Maintenance] = 2,
    },
})

addTrait('NWODiceExperiencedFighterBlunt', {
    name = "UI_trait_NWODiceExperiencedFighterBlunt",
    description = "UI_trait_NWODiceExperiencedFighterBluntDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Blunt] = 2,
        [Perks.SmallBlunt] = 2,
        [Perks.Maintenance] = 2,
    },
})

addTrait('NWODiceExperiencedFighterBlade', {
    name = "UI_trait_NWODiceExperiencedFighterBlade",
    description = "UI_trait_NWODiceExperiencedFighterBladeDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.LongBlade] = 2,
        [Perks.SmallBlade] = 2,
        [Perks.Maintenance] = 2,
    },
})

--[[
===================================
===================================
EXPERT TRAITS
===================================
===================================
]]

addTrait('NWODiceExpertDoctor', {
    name = "UI_trait_NWODiceExpertDoctor",
    description = "UI_trait_NWODiceExpertDoctorDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.Doctor] = 3,
    },
    exclude = { "NWODiceExperiencedDoctor" }
})

addTrait('NWODiceExpertMechanic', {
    name = "UI_trait_NWODiceExpertMechanic",
    description = "UI_trait_NWODiceExpertMechanicDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.Mechanics] = 3,
    },
    exclude = { "NWODiceExperiencedMechanic" }
})

addTrait('NWODiceExpertMetalworker', {
    name = "UI_trait_NWODiceExpertMetalworker",
    description = "UI_trait_NWODiceExpertMetalworkerDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.MetalWelding] = 3,
    },
    recipes = {
        "Build Furnace",
        "Build Anvil",
        "Build Grindstone",
        "Craft Bellows",
        "Melt Anvil",
        "Prepare Wood for Charcoal Pit",
        "Build Charcoal Pit",
        "Craft Mold",
        "Fill Mold",
        "Craft Tongs",
        "Forge Tongs",
        "Forge Hand Drill",
        "Forge Metal Cutter",
        "Melt Metal",
        "Forge Iron Ingot",
        "Make Metal Walls",
        "Make Metal Fences",
        "Make Metal Containers",
        "Make Metal Sheet",
        "Make Small Metal Sheet",
        "Make Metal Roof",
        "Forge Metal Sheet",
        "Forge Metal Pipe",
        "Forge Metal Bar",
    },
    exclude = { "NWODiceExperiencedMetalworker" }
})

addTrait('NWODiceExpertHomesteader', {
    name = "UI_trait_NWODiceExpertHomesteader",
    description = "UI_trait_NWODiceExpertHomesteaderDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.Farming] = 3,
        [Perks.Cooking] = 3,
        [Perks.Woodwork] = 3,
    },
    exclude = { "NWODiceExperiencedHomesteader" }
})

addTrait('NWODiceExpertShooter', {
    name = "UI_trait_NWODiceExpertShooter",
    description = "UI_trait_NWODiceExpertShooterDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.Aiming] = 3,
        [Perks.Reloading] = 3,
    },
    exclude = { "NWODiceExperiencedShooter" }
})

addTrait('NWODiceExpertOutdoorsman', {
    name = "UI_trait_NWODiceExpertOutdoorsman",
    description = "UI_trait_NWODiceExpertOutdoorsmanDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.PlantScavenging] = 3,
        [Perks.Fishing] = 3,
        [Perks.Trapping] = 3,
    },
    exclude = { "NWODiceExperiencedOutdoorsman" }
})

addTrait('NWODiceExpertAthlete', {
    name = "UI_trait_NWODiceExpertAthlete",
    description = "UI_trait_NWODiceExpertAthleteDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.Sprinting] = 3,
        [Perks.Nimble] = 3,
    },
    exclude = { "NWODiceExperiencedAthlete" }
})

addTrait('NWODiceExpertRogue', {
    name = "UI_trait_NWODiceExpertRogue",
    description = "UI_trait_NWODiceExpertRogueDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.Lightfoot] = 3,
        [Perks.Sneak] = 3,
    },
    exclude = { "NWODiceExperiencedRogue" }
})

addTrait('NWODiceExpertFighterSurvival', {
    name = "UI_trait_NWODiceExpertFighterSurvival",
    description = "UI_trait_NWODiceExpertFighterSurvivalDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.Axe] = 3,
        [Perks.Spear] = 3,
        [Perks.Maintenance] = 3,
    },
    exclude = { "NWODiceExperiencedFighterSurvival" }
})

addTrait('NWODiceExpertFighterBlunt', {
    name = "UI_trait_NWODiceExpertFighterBlunt",
    description = "UI_trait_NWODiceExpertFighterBluntDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.Blunt] = 3,
        [Perks.SmallBlunt] = 3,
        [Perks.Maintenance] = 3,
    },
    exclude = { "NWODiceExperiencedFighterBlunt" }
})

addTrait('NWODiceExpertFighterBlade', {
    name = "UI_trait_NWODiceExpertFighterBlade",
    description = "UI_trait_NWODiceExpertFighterBladeDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.LongBlade] = 3,
        [Perks.SmallBlade] = 3,
        [Perks.Maintenance] = 3,
    },
    exclude = { "NWODiceExperiencedFighterBlade" }
})
--[[
===================================
===================================
Injuries traits
===================================
===================================
]]
addTrait('NWODiceTemporaryInjury', {
    name = "UI_trait_NWODiceTemporaryInjury",
    description = "UI_trait_NWODiceTemporaryInjuryDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceBattleHardened', {
    name = "UI_trait_NWODiceBattleHardened",
    description = "UI_trait_NWODiceBattleHardenedDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceScarred', {
    name = "UI_trait_NWODiceScarred",
    description = "UI_trait_NWODiceScarredDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceImpairedHearing', {
    name = "UI_trait_NWODiceImpairedHearing",
    description = "UI_trait_NWODiceImpairedHearingDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceMentalScar', {
    name = "UI_trait_NWODiceMentalScar",
    description = "UI_trait_NWODiceMentalScarDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceLimp', {
    name = "UI_trait_NWODiceLimp",
    description = "UI_trait_NWODiceLimpDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceBlurredVision', {
    name = "UI_trait_NWODiceBlurredVision",
    description = "UI_trait_NWODiceBlurredVisionDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceSpinalInjury', {
    name = "UI_trait_NWODiceSpinalInjury",
    description = "UI_trait_NWODiceSpinalInjuryDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceDamagedMuscles', {
    name = "UI_trait_NWODiceDamagedMuscles",
    description = "UI_trait_NWODiceDamagedMusclesDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceDamagedNerves', {
    name = "UI_trait_NWODiceDamagedNerves",
    description = "UI_trait_NWODiceDamagedNervesDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceMissingEye', {
    name = "UI_trait_NWODiceMissingEye",
    description = "UI_trait_NWODiceMissingEyeDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceMissingFingers', {
    name = "UI_trait_NWODiceMissingFingers",
    description = "UI_trait_NWODiceMissingFingersDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceBadlyHealedLimb', {
    name = "UI_trait_NWODiceBadlyHealedLimb",
    description = "UI_trait_NWODiceBadlyHealedLimbDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceDamagedOrgans', {
    name = "UI_trait_NWODiceDamagedOrgans",
    description = "UI_trait_NWODiceDamagedOrgansDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceBrainDamage', {
    name = "UI_trait_NWODiceBrainDamage",
    description = "UI_trait_NWODiceBrainDamageDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceDamagedTendons', {
    name = "UI_trait_NWODiceDamagedTendons",
    description = "UI_trait_NWODiceDamagedTendonsDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceMentalTrauma', {
    name = "UI_trait_NWODiceMentalTrauma",
    description = "UI_trait_NWODiceMentalTraumaDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceMissingLeg', {
    name = "UI_trait_NWODiceMissingLeg",
    description = "UI_trait_NWODiceMissingLegDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceMissingArm', {
    name = "UI_trait_NWODiceMissingArm",
    description = "UI_trait_NWODiceMissingArmDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceBlind', {
    name = "UI_trait_NWODiceBlind",
    description = "UI_trait_NWODiceBlindDesc",
    cost = -1,
    profession = true,
})

addTrait('NWODiceWastelander', {
    name = "UI_trait_NWODiceWastelander",
    description = "UI_trait_NWODiceWastelanderDesc",
    cost = 0,
    profession = true,
})

addTrait('NWODiceBunkerDweller', {
    name = "UI_trait_NWODiceBunkerDweller",
    description = "UI_trait_NWODiceBunkerDwellerDesc",
    cost = 0,
    profession = true,
})

-- Tailor Solo addition --

addTrait('NWODiceAmateurTailor', {
    name = "UI_trait_NWODiceAmateurTailor",
    description = "UI_trait_NWODiceAmateurTailorDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.Tailoring] = 1,
    },
    exclude = { "NWODiceExperiencedTailor", "NWODiceExpertTailor" }
})

addTrait('NWODiceExperiencedTailor', {
    name = "UI_trait_NWODiceExperiencedTailor",
    description = "UI_trait_NWODiceExperiencedTailorDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Tailoring] = 2,
    },
    exclude = { "NWODiceAmateurTailor", "NWODiceExpertTailor" }
})

addTrait('NWODiceExpertTailor', {
    name = "UI_trait_NWODiceExpertTailor",
    description = "UI_trait_NWODiceExpertTailorDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.Tailoring] = 3,
    },
    exclude = { "NWODiceAmateurTailor", "NWODiceExperiencedTailor" }
})

-- Electricity Solo Addition --

addTrait('NWODiceAmateurElectrician', {
    name = "UI_trait_NWODiceAmateurElectrician",
    description = "UI_trait_NWODiceAmateurElectricianDesc",
    cost = 1,
    profession = false,
    xp = {
        [Perks.Electricity] = 1,
    },
    exclude = { "NWODiceExperiencedElectrician", "NWODiceExpertElectrician" }
})

addTrait('NWODiceExperiencedElectrician', {
    name = "UI_trait_NWODiceExperiencedElectrician",
    description = "UI_trait_NWODiceExperiencedElectricianDesc",
    cost = 2,
    profession = false,
    xp = {
        [Perks.Electricity] = 2,
    },
    exclude = { "NWODiceAmateurElectrician", "NWODiceExpertElectrician" }
})

addTrait('NWODiceExpertElectrician', {
    name = "UI_trait_NWODiceExpertElectrician",
    description = "UI_trait_NWODiceExpertElectricianDesc",
    cost = 3,
    profession = false,
    xp = {
        [Perks.Electricity] = 3,
    },
    exclude = { "NWODiceAmateurElectrician", "NWODiceExperiencedElectrician" }
})