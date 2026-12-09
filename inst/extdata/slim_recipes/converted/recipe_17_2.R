## SLiM 6.0 recipe 17.2: Spatial competition
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_2_script <- slim_script(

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
        p1.individuals.x = runif(p1.individualCount)
        p1.individuals.y = runif(p1.individualCount)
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
            child.x = parent1.x + rnorm(1, 0, 0.02)
        }
        while ((child.x < asFloat(0)) | (child.x > asFloat(1))) slimr_special__
        do
        {
            child.y = parent1.y + rnorm(1, 0, 0.02)
        }
        while ((child.y < asFloat(0)) | (child.y > asFloat(1))) slimr_special__
        return(T)
    }),

    slim_block(2000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_17_2_script, "original_slim") <- slimr::slim_get_recipe("17.2")
