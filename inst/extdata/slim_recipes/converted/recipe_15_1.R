## SLiM 6.0 recipe 15.1: A minimal nonWF model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_1_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K", 500)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(), {
        subpop.addCrossed(individual, subpop.sampleIndividuals(1))
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 10)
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

attr(recipe_15_1_script, "original_slim") <- slimr::slim_get_recipe("15.1")
