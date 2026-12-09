## SLiM 6.0 recipe 5.3.3: Migration and admixture, A two-dimensional subpopulation matrix
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_3_3_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        metapopSide = 3
        metapopSize = metapopSide * metapopSide
        for (i in 1:metapopSize) sim.addSubpop(i, 500)
        subpops = sim.subpopulations
        for (x in 1:metapopSide) for (y in 1:metapopSide) {
            destID = (x - 1) + (y - 1) * metapopSide + 1
            destSubpop = subpops[destID - 1]
            if (x > 1) destSubpop.setMigrationRates(destID - 1, 0.05)
            if (x < metapopSide) destSubpop.setMigrationRates(destID + 1, 0.05)
            if (y > 1) destSubpop.setMigrationRates(destID - metapopSide, 0.05)
            if (y < metapopSide) destSubpop.setMigrationRates(destID + metapopSide, 0.05)
        }
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_5_3_3_script, "original_slim") <- slimr::slim_get_recipe("5.3.3")
