## SLiM 6.0 recipe 14.5: Estimating model parameters with ABC
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_5_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(mu)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 999999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 100)
    }),

    slim_block(1000, late(), {
        cat(sim.mutations.size() + "\n")
    })
)

attr(recipe_14_5_script, "original_slim") <- slimr::slim_get_recipe("14.5")
