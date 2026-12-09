## SLiM 6.0 recipe 17.19: Modeling indirect competition mediated by resource availability
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_19_script <- slim_script(

    slim_block(all = initialize(), {
        initializeSLiMModelType("nonWF")
        initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 1.5)
        initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 3, sexSegregation = "FM")
    }),

    slim_block(resourceNode = initialize(), {
        initializeSpecies(avatar = "🪣", color = "cornflowerblue")
        initializeSLiMOptions(dimensionality = "xy")
    }),

    slim_block(forager = initialize(), {
        initializeSpecies(avatar = "🤤", color = "red")
        initializeSLiMOptions(dimensionality = "xy")
        initializeSex()
    }),

    slim_block(1, early(), {
        xs = rep(seq(0.5, 100), 100)
        ys = repEach(seq(0.5, 100), 100)
        resourceNode.addSubpop("p1", 10000)
        p1.setSpatialBounds(c(0, 0, 100, 100))
        p1.individuals.x = xs
        p1.individuals.y = ys
        p1.individuals.tagF = asFloat(10)
        forager.addSubpop("p2", 100000)
        p2.setSpatialBounds(p1.spatialBounds)
        p2.individuals.setSpatialPosition(p2.pointUniform(p2.individualCount))
    }),

    slim_block(2, Inf, first(), {
        i2.evaluate(p2)
    }),

    slim_block(forager = reproduction(NULL, "F"), {
        litterSize = rpois(1, 8)
        if (litterSize == 0) return
        mate = i2.drawByStrength(individual, 1, p2)
        if (size(mate) == 0) return
        subpop.addCrossed(individual, mate, count = litterSize)
    }),

    slim_block(2, 100, early(), {
        offspring = p2.subsetIndividuals(maxAge = 0)
        p2.deviatePositions(offspring, "reprising", INF, "n", 1.5)
        i1.evaluate(c(p2, p1))
        p2.individuals.fitnessScaling = asFloat(0)
        for (node in p1.individuals) {
            f = i1.nearestNeighbors(node, p2.individualCount, p2)
            f.fitnessScaling = f.fitnessScaling + node.tagF/size(f)
        }
        p2.individuals.fitnessScaling = pmin(p2.individuals.fitnessScaling, asFloat(1))
    })
)

attr(recipe_17_19_script, "original_slim") <- slimr::slim_get_recipe("17.19")
