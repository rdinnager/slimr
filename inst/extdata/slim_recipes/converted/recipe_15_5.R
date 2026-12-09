## SLiM 6.0 recipe 15.5: Beneficial mutations and absolute fitness
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_5_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K", 500)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeMutationType("m2", asFloat(1), "f", 0.5)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(), {
        for (i in 1:5) subpop.addCrossed(individual, subpop.sampleIndividuals(1))
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 10)
    }),

    slim_block(100, early(), {
        mutant = sample(p1.individuals.haplosomes, 10)
        mutant.addNewDrawnMutation(m2, 10000)
    }),

    slim_block(early(), {
        p1.fitnessScaling = K/p1.individualCount
    }),

    slim_block(late(), {
        inds = p1.individuals
        catn(sim.cycle + ": " + size(inds) + " (" + max(inds.age) + ")")
    }),

    slim_block(2000, late(), {
        sim.outputFull(ages = T)
    })
)

attr(recipe_15_5_script, "original_slim") <- slimr::slim_get_recipe("15.5")
