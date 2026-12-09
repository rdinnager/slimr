## SLiM 6.0 recipe 14.3: Reading initial simulation state from an MS output file I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_3_I_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 1000)
    }),

    slim_block(20000, late(), {
        p1.outputMSSample(2000, replace = F, filePath = "ms.txt")
    })
)

attr(recipe_14_3_I_script, "original_slim") <- slimr::slim_get_recipe("14.3_I")
