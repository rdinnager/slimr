## SLiM 6.0 recipe 5.3.1: Migration and admixture, A linear stepping-stone model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_3_1_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("COUNT", 10)
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        for (i in 0:(COUNT - 1)) sim.addSubpop(i, 500)
        subpops = sim.subpopulations
        for (i in 1:(COUNT - 1)) subpops[i] %.% setMigrationRates(i - 1, 0.2)
        for (i in 0:(COUNT - 2)) subpops[i] %.% setMigrationRates(i + 1, 0.05)
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_5_3_1_script, "original_slim") <- slimr::slim_get_recipe("5.3.1")
