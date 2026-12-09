## SLiM 6.0 recipe 17.12: Periodic spatial boundaries
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_12_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMOptions(dimensionality = "xy", periodicity = "xy")
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
        initializeInteractionType("i1", "xy", reciprocal = T, maxDistance = 0.2)
        i1.setInteractionFunction("n", asFloat(1), 0.1)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 2000)
        p1.individuals.setSpatialPosition(p1.pointUniform(2000))
    }),

    slim_block(late(), {
        i1.evaluate(p1)
        focus = sample(p1.individuals, 1)
        s = i1.strength(focus)
        inds = p1.individuals
        for (i in seqAlong(s)) inds[i] %.% color = rgb2color(c(asFloat(1) - s[i], asFloat(1) - s[i], s[i]))
        focus.color = "red"
    }),

    slim_block(modifyChild(), {
        pos = parent1.spatialPosition + rnorm(2, 0, 0.02)
        child.setSpatialPosition(p1.pointPeriodic(pos))
        return(T)
    }),

    slim_block(1000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_17_12_script, "original_slim") <- slimr::slim_get_recipe("17.12")
