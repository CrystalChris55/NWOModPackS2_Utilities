-- Skip vanilla professions

ProfessionFramework.RemoveDefaultProfessions = true

local addProfession = ProfessionFramework.addProfession

addProfession('survivor', {
    name = "UI_prof_survivor",
    icon = "prof_scavenger",
    cost = 12,
    xp = {
        [Perks.Fitness] = 1,
        [Perks.Strength] = 1,
},
    traits = {},
    freeRecipes = {},
})