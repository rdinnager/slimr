## SLiM 6.0 recipe 9.9: Keeping a reference to a sweep mutation
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_9_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", asFloat(1), "f", 0.5)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1000, late(), {
        target = sample(p1.haplosomes, 1)
        mut = target.addNewDrawnMutation(m2, 10000)
        defineConstant("SWEEP", mut)
    }),

    slim_block(1000, 100000, late(), {
        if (!SWEEP.isSegregating) {
            cat(ifelse(SWEEP.isFixed, "FIXED\n", "LOST\n"))
            sim.simulationFinished()
        }
    })
)

attr(recipe_9_9_script, "original_slim") <- slimr::slim_get_recipe("9.9")
