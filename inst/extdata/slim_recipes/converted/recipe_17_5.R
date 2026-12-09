## SLiM 6.0 recipe 17.5: Mate choice with a nearest-neighbor search
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_5_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMOptions(dimensionality = "xy")
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
        initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 0.3)
        i1.setInteractionFunction("n", asFloat(3), 0.1)
        initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 0.1)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
        p1.individuals.setSpatialPosition(p1.pointUniform(500))
    }),

    slim_block(1, Inf, late(), {
        i1.evaluate(p1)
        inds = sim.subpopulations.individuals
        competition = i1.totalOfNeighborStrengths(inds)
        inds.fitnessScaling = 1.1 - competition/size(inds)
    }),

    slim_block(2, Inf, first(), {
        i2.evaluate(p1)
    }),

    slim_block(mateChoice(), {
        neighbors = i2.nearestNeighbors(individual, 3)
        return((size(neighbors) %?% sample(neighbors, 1) %else% float(0)))
    }),

    slim_block(modifyChild(), {
        do
        {
            pos = parent1.spatialPosition + rnorm(2, 0, 0.02)
        }
        while (!p1.pointInBounds(pos)) slimr_special__
        child.setSpatialPosition(pos)
        return(T)
    }),

    slim_block(2000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_17_5_script, "original_slim") <- slimr::slim_get_recipe("17.5")
