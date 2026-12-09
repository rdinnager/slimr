## SLiM 6.0 recipe 17.13: Density-dependent fecundity with summarizeIndividuals()
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_13_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMOptions(dimensionality = "xy")
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 1000)
        p1.individuals.setSpatialPosition(p1.pointUniform(1000))
    }),

    slim_block(late(), {
        inds = p1.individuals
        bounds = p1.spatialBounds
        density = summarizeIndividuals(inds, c(10, 10), bounds, operation = "individuals.size();", empty = asFloat(0), perUnitArea = T)
        density = density/max(density)
        p1.defineSpatialMap("density", "xy", density, F, range(density), c("black", "orange", "red"))
    }),

    slim_block(modifyChild(), {
        pos = parent1.spatialPosition + rnorm(2, 0, 0.01)
        pos = p1.pointReflected(pos)
        if (runif(1) < p1.spatialMapValue("density", pos)) return(F)
        child.setSpatialPosition(pos)
        return(T)
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_17_13_script, "original_slim") <- slimr::slim_get_recipe("17.13")
