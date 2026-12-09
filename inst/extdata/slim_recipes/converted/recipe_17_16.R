## SLiM 6.0 recipe 17.16: A spatial model with carrying-capacity density
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_16_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        initializeSLiMOptions(dimensionality = "xy")
        defineConstant("K", 300)
        defineConstant("S", 0.1)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
        initializeInteractionType(1, "xy", reciprocal = T, maxDistance = S * 3)
        i1.setInteractionFunction("n", asFloat(1), S)
        initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 0.1)
    }),

    slim_block(2, Inf, first(), {
        i2.evaluate(p1)
    }),

    slim_block(reproduction(), {
        mate = i2.nearestNeighbors(individual, 1)
        for (i in seqLen(rpois(1, 0.1))) {
            if (mate.size()) offspring = subpop.addCrossed(individual, mate) else offspring = subpop.addSelfed(individual)
            do
            {
                pos = individual.spatialPosition + rnorm(2, 0, 0.02)
            }
            while (!p1.pointInBounds(pos)) slimr_special__
            offspring.setSpatialPosition(pos)
        }
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 1)
        p1.individuals.setSpatialPosition(p1.pointUniform(1))
    }),

    slim_block(early(), {
        i1.evaluate(p1)
        inds = p1.individuals
        competition = i1.localPopulationDensity(inds)
        inds.fitnessScaling = K/competition
    }),

    slim_block(late(), {
        for (ind in p1.individuals) {
            do
            {
                newPos = ind.spatialPosition + runif(2, -0.01, 0.01)
            }
            while (!p1.pointInBounds(newPos)) slimr_special__
            ind.setSpatialPosition(newPos)
        }
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_17_16_script, "original_slim") <- slimr::slim_get_recipe("17.16")
