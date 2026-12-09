## SLiM 6.0 recipe 9.7: Adaptive introgression
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_7_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", asFloat(1), "f", 0.5)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        subpopCount = 10
        for (i in 1:subpopCount) sim.addSubpop(i, 500)
        for (i in 2:subpopCount) sim.subpopulations[i - 1] %.% setMigrationRates(i - 1, 0.01)
        for (i in 1:(subpopCount - 1)) sim.subpopulations[i - 1] %.% setMigrationRates(i + 1, 0.2)
    }),

    slim_block(100, late(), {
        target = sample(p1.haplosomes, 1)
        target.addNewDrawnMutation(m2, 10000)
    }),

    slim_block(100, 100000, late(), {
        if (sim.countOfMutationsOfType(m2) == 0) {
            fixed = (sum(sim.substitutions.mutationType == m2) == 1)
            cat(ifelse(fixed, "FIXED\n", "LOST\n"))
            sim.simulationFinished()
        }
    })
)

attr(recipe_9_7_script, "original_slim") <- slimr::slim_get_recipe("9.7")
