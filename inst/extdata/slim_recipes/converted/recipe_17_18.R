## SLiM 6.0 recipe 17.18: A sexual, age-structured spatial model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_18_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        initializeSLiMOptions(dimensionality = "xy")
        initializeSex()
        defineConstant("K", 300)
        defineConstant("S", 0.1)
        initializeInteractionType(1, "xy", reciprocal = T, maxDistance = S * 3)
        i1.setInteractionFunction("n", asFloat(1), S)
        initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 0.1)
        i2.setConstraints("receiver", sex = "F", minAge = 2, maxAge = 4)
        i2.setConstraints("exerter", sex = "M", minAge = 2)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", K)
        p1.individuals.setSpatialPosition(p1.pointUniform(K))
    }),

    slim_block(2, Inf, first(), {
        i2.evaluate(p1)
    }),

    slim_block(reproduction(NULL, "F"), {
        mate = i2.nearestInteractingNeighbors(individual, 1)
        if (mate.size() > 0) subpop.addCrossed(individual, mate, count = rpois(1, 1.5))
    }),

    slim_block(early(), {
        inds = p1.individuals
        ages = inds.age
        inds4 = inds[ages == 4]
        inds5 = inds[ages == 5]
        inds6 = inds[ages >= 6]
        death4 = (runif(inds4.size()) < 0.1)
        death5 = (runif(inds5.size()) < 0.3)
        sim.killIndividuals(c(inds4[death4], inds5[death5], inds6))
        p1.deviatePositions(NULL, "reprising", INF, "n", 0.02)
        i1.evaluate(p1)
        inds = p1.individuals
        competition = i1.localPopulationDensity(inds)
        inds.fitnessScaling = K/competition
    }),

    slim_block(10000, late(), {
        
    })
)

attr(recipe_17_18_script, "original_slim") <- slimr::slim_get_recipe("17.18")
