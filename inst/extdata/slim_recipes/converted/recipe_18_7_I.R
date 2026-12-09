## SLiM 6.0 recipe 18.7: Analyzing selection coefficients in Python with tskit I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_18_7_I_script <- slim_script(

    slim_block(initialize(), {
        initializeTreeSeq()
        initializeMutationRate(1e-10)
        initializeMutationType("m1", 0.5, "g", 0.1, 0.1)
        initializeMutationType("m2", 0.5, "g", -0.1, 0.1)
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), asFloat(1)))
        initializeGenomicElement(g1, 0, 100000000 - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(20000, late(), {
        sim.treeSeqOutput("./selcoeff.trees")
    })
)

attr(recipe_18_7_I_script, "original_slim") <- slimr::slim_get_recipe("18.7_I")
