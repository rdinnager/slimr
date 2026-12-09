## SLiM 6.0 recipe 9.10: Tracking the fate of background mutations
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_10_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 3000000)
        initializeMutationRate(1e-06)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.8, "f", 0.5)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-07)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1000, late(), {
        target = sample(p1.haplosomes, 1)
        defineConstant("BACKGROUND", target.mutations)
        mut = target.addNewDrawnMutation(m2, asInteger(L/2))
        defineConstant("SWEEP", mut)
    }),

    slim_block(1000, Inf, late(), {
        if (!SWEEP.isSegregating & !SWEEP.isFixed) stop("LOST")
    }),

    slim_block(1500, late(), {
        nonSeg = BACKGROUND[!BACKGROUND.isSegregating]
        fixed = nonSeg[nonSeg.isFixed]
        lost = nonSeg[!nonSeg.isFixed]
        writeFile("fixed.txt", paste(fixed.position, sep = ", "))
        writeFile("lost.txt", paste(lost.position, sep = ", "))
    })
)

attr(recipe_9_10_script, "original_slim") <- slimr::slim_get_recipe("9.10")
