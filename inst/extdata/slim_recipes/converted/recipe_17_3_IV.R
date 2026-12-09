## SLiM 6.0 recipe 17.3: Boundaries and boundary conditions IV (reprising boundaries)
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_3_IV_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMOptions(dimensionality = "xy")
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
        initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 0.3)
        i1.setInteractionFunction("n", asFloat(3), 0.1)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
        p1.individuals.setSpatialPosition(p1.pointUniform(500))
    }),

    slim_block(1, Inf, late(), {
        i1.evaluate(p1)
    }),

    slim_block(fitnessEffect(), {
        totalStrength = i1.totalOfNeighborStrengths(individual)
        return(1.1 - totalStrength/p1.individualCount)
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

attr(recipe_17_3_IV_script, "original_slim") <- slimr::slim_get_recipe("17.3_IV")
