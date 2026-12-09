## SLiM 6.0 recipe 15.6: A metapopulation extinction-colonization model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_6_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K", 50)
        defineConstant("N", 10)
        defineConstant("m", 0.01)
        defineConstant("e", 0.1)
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
        for (i in 1:N) sim.addSubpop(i, (i == 1) %?% 10 %else% 0)
    }),

    slim_block(early(), {
        nIndividuals = sum(sim.subpopulations.individualCount)
        nMigrants = rpois(1, nIndividuals * m)
        migrants = sample(sim.subpopulations.individuals, nMigrants)
        for (migrant in migrants) {
            do
            {
                dest = sample(sim.subpopulations, 1)
            }
            while (dest == migrant.subpopulation) slimr_special__
            dest.takeMigrants(migrant)
        }
        for (subpop in sim.subpopulations) {
            if (runif(1) < e) sim.killIndividuals(subpop.individuals) else subpop.fitnessScaling = K/subpop.individualCount
        }
    }),

    slim_block(late(), {
        if (sum(sim.subpopulations.individualCount) == 0) stop("Global extinction in cycle " + sim.cycle + ".")
    }),

    slim_block(2000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_15_6_script, "original_slim") <- slimr::slim_get_recipe("15.6")
