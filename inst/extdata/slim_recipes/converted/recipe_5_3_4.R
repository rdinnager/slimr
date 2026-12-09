## SLiM 6.0 recipe 5.3.4: Migration and admixture, A random, sparse spatial metapopulation
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_3_4_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.3)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, late(), {
        mSide = 10
        for (i in 1:(mSide * mSide)) sim.addSubpop(i, 500)
        subpops = sim.subpopulations
        for (x in 1:mSide) for (y in 1:mSide) {
            destID = (x - 1) + (y - 1) * mSide + 1
            ds = subpops[destID - 1]
            if (x > 1) ds.setMigrationRates(destID - 1, runif(1, asFloat(0), 0.05))
            if (x < mSide) ds.setMigrationRates(destID + 1, runif(1, asFloat(0), 0.05))
            if (y > 1) ds.setMigrationRates(destID - mSide, runif(1, asFloat(0), 0.05))
            if (y < mSide) ds.setMigrationRates(destID + mSide, runif(1, asFloat(0), 0.05))
            xd = ((x - 1)/(mSide - 1)) * 0.9 + 0.05
            yd = ((y - 1)/(mSide - 1)) * 0.9 + 0.05
            ds.configureDisplay(c(xd, yd), 0.4)
        }
        subpops[sample(0:99, 25)] %.% setSubpopulationSize(0)
        target_subpop = sample(sim.subpopulations, 1)
        sample(target_subpop.haplosomes, 10) %.% addNewDrawnMutation(m2, 20000)
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_5_3_4_script, "original_slim") <- slimr::slim_get_recipe("5.3.4")
