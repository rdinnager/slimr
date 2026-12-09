## SLiM 6.0 recipe 17.10: A simple biogeographic landscape model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_10_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMOptions(dimensionality = "xy")
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
        initializeInteractionType(1, "xy", reciprocal = T, maxDistance = asFloat(30))
        i1.setInteractionFunction("n", asFloat(5), asFloat(10))
        initializeInteractionType(2, "xy", reciprocal = T, maxDistance = asFloat(30))
        i2.setInteractionFunction("n", asFloat(1), asFloat(10))
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 1000)
        p1.setSpatialBounds(c(asFloat(0), asFloat(0), asFloat(539), asFloat(216)))
        mapImage = Image(r_inline(system.file("extdata", "recipe_resources", "world_map_540x217.png", package = "slimr")))
        map = p1.defineSpatialMap("world", "xy", asFloat(1) - mapImage.floatK, valueRange = c(asFloat(0), asFloat(1)), colors = c("#0000CC", "#55FF22"))
        defineConstant("WORLD", map)
        for (ind in p1.individuals) {
            ind.x = rnorm(1, asFloat(300), asFloat(1))
            ind.y = rnorm(1, asFloat(100), asFloat(1))
        }
    }),

    slim_block(1, Inf, late(), {
        i1.evaluate(p1)
        inds = sim.subpopulations.individuals
        competition = i1.totalOfNeighborStrengths(inds)/size(inds)
        competition = pmin(competition, 0.99)
        inds.fitnessScaling = asFloat(1) - competition
    }),

    slim_block(2, Inf, first(), {
        i2.evaluate(p1)
    }),

    slim_block(mateChoice(), {
        return(i2.strength(individual))
    }),

    slim_block(modifyChild(), {
        do
        {
            pos = parent1.spatialPosition + rnorm(2, 0, asFloat(2))
        }
        while (!p1.pointInBounds(pos)) slimr_special__
        if (WORLD.mapValue(pos) == asFloat(0)) return(F)
        child.setSpatialPosition(pos)
        return(T)
    }),

    slim_block(2000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_17_10_script, "original_slim") <- slimr::slim_get_recipe("17.10")
