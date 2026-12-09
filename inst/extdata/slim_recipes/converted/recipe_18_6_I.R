## SLiM 6.0 recipe 18.6: Measuring the coalescence time of a model I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_18_6_I_script <- slim_script(

    slim_block(initialize(), {
        initializeTreeSeq(checkCoalescence = T)
        initializeMutationRate(0)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 100000000 - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1, Inf, late(), {
        if (sim.treeSeqCoalesced()) {
            catn(sim.cycle + ": COALESCED")
            sim.simulationFinished()
        }
    }),

    slim_block(100000, late(), {
        catn("NO COALESCENCE BY CYCLE 100000")
    })
)

attr(recipe_18_6_I_script, "original_slim") <- slimr::slim_get_recipe("18.6_I")
