## SLiM 6.0 recipe 16.8: Modeling haplodiploidy with addRecombinant()
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_8_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("K", 2000)
        defineConstant("P_OFFSPRING_MALE", 0.8)
        initializeSLiMModelType("nonWF")
        initializeMutationRate(1e-08)
        initializeMutationType("m1", asFloat(0), "f", asFloat(0))
        m1.convertToSubstitution = T
        m1.setDefaultHemizygousDominanceForTrait(NULL, asFloat(1))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 999999)
        initializeRecombinationRate(1e-06)
        initializeSex()
    }),

    slim_block(reproduction(NULL, "F"), {
        gen1 = individual.haploidGenome1
        gen2 = individual.haploidGenome2
        if (rbinom(1, 1, P_OFFSPRING_MALE)) {
            subpop.addRecombinant(gen1, gen2, NULL, NULL, NULL, NULL, "M", randomizeStrands = T)
        } else {
            mate = subpop.sampleIndividuals(1, sex = "M")
            subpop.addRecombinant(gen1, gen2, NULL, mate.haploidGenome1, NULL, NULL, "F", randomizeStrands = T)
        }
    }),

    slim_block(1, early(), {
        mCount = asInteger(K * P_OFFSPRING_MALE)
        fCount = K - mCount
        sim.addSubpop("p1", mCount, sexRatio = asFloat(1), haploid = T)
        sim.addSubpop("p2", fCount, sexRatio = asFloat(0), haploid = F)
        p1.takeMigrants(p2.individuals)
        p2.removeSubpopulation()
    }),

    slim_block(early(), {
        p1.fitnessScaling = K/p1.individualCount
    }),

    slim_block(10000, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_16_8_script, "original_slim") <- slimr::slim_get_recipe("16.8")
