## SLiM 6.0 recipe 18.11: Optimizing tree-sequence simplification
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_18_11_script <- slim_script(

    slim_block(initialize(), {
        setSeed(0)
        initializeTreeSeq(simplificationInterval = 1000)
        initializeMutationRate(0)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 100000000 - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 10000)
    }),

    slim_block(50001, late(), {
        
    })
)

attr(recipe_18_11_script, "original_slim") <- slimr::slim_get_recipe("18.11")
