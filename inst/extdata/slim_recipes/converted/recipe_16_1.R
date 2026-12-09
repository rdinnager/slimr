## SLiM 6.0 recipe 16.1: Pollen flow
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_1_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K", 200)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(), {
        fertilizedOvules = rbinom(1, 30, 0.5)
        other = (subpop == p1) %?% p2 %else% p1
        pollenSources = ifelse(runif(fertilizedOvules) < 0.99, subpop, other)
        for (source in pollenSources) subpop.addCrossed(individual, source.sampleIndividuals(1))
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 10)
        sim.addSubpop("p2", 10)
    }),

    slim_block(early(), {
        for (subpop in sim.subpopulations) subpop.fitnessScaling = K/subpop.individualCount
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_16_1_script, "original_slim") <- slimr::slim_get_recipe("16.1")
