## SLiM 6.0 recipe 5.1.2: Subpopulation size, Exponential growth V
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_1_2_V_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 100)
    }),

    slim_block(1000, Inf, early(), {
        newSize = asInteger(round(1.03^(sim.cycle - 999) * 100))
        if (newSize >= 2000) {
            newSize = 2000
            community.deregisterScriptBlock(self)
        }
        p1.setSubpopulationSize(newSize)
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_5_1_2_V_script, "original_slim") <- slimr::slim_get_recipe("5.1.2_V")
