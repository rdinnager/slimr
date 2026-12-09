## SLiM 6.0 recipe 4.2.2: Basic output, Random population sample
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_4_2_2_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(5000, late(), {
        p1.outputSample(10)
    }),

    slim_block(10000, late(), {
        sim.outputFull()
    })
)

attr(recipe_4_2_2_script, "original_slim") <- slimr::slim_get_recipe("4.2.2")
