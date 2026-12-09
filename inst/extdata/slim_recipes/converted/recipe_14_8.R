## SLiM 6.0 recipe 14.8: Using mutation rate variation to model varying functional density
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_8_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationType("m1", 0.5, "f", -0.01)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
        ends = c(20000, 30000, 70000, 90000, 99999)
        densities = c(1e-09, 2e-08, 1e-09, 5e-08, 1e-09)
        initializeMutationRate(densities, ends)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(200000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_14_8_script, "original_slim") <- slimr::slim_get_recipe("14.8")
