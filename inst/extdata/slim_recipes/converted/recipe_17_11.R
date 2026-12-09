## SLiM 6.0 recipe 17.11: Local adaptation on a heterogeneous landscape map
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_11_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("SIGMA_C", 0.1)
        defineConstant("SIGMA_K", 0.5)
        defineConstant("SIGMA_M", 0.1)
        defineConstant("N", 500)
        initializeSLiMOptions(dimensionality = "xyz")
        initializeTrait("quant", "a")
        initializeMutationType("m1", NAN, "f", asFloat(0))
        initializeMutationType("m2", NAN, "n", asFloat(0), asFloat(1))
        initializeGenomicElementType("g1", c(m1, m2), c(1, 0.1))
        initializeGenomicElement(g1, 0, 100000 - 1)
        initializeMutationRate(1e-06)
        initializeRecombinationRate(1e-08)
        initializeInteractionType(1, "xyz", reciprocal = T, maxDistance = SIGMA_C * 3)
        i1.setInteractionFunction("n", asFloat(1), SIGMA_C)
        initializeInteractionType(2, "xyz", reciprocal = T, maxDistance = SIGMA_M * 3)
        i2.setInteractionFunction("n", asFloat(1), SIGMA_M)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", N)
        p1.setSpatialBounds(c(asFloat(0), asFloat(0), asFloat(0), asFloat(1), asFloat(1), asFloat(1)))
        p1.individuals.setSpatialPosition(p1.pointUniform(N))
        p1.individuals.z = asFloat(0)
        defineConstant("MAPVALUES", matrix(runif(25, 0, 1), ncol = 5))
        map = p1.defineSpatialMap("map1", "xy", MAPVALUES, interpolate = T, valueRange = c(asFloat(0), asFloat(1)), colors = c("red", "yellow"))
        defineConstant("OPTIMUM", map)
    }),

    slim_block(modifyChild(), {
        do
        {
            pos = c(parent1.xy + rnorm(2, 0, 0.005), asFloat(0))
        }
        while (!p1.pointInBounds(pos)) slimr_special__
        child.setSpatialPosition(pos)
        return(T)
    }),

    slim_block(1, Inf, late(), {
        inds = sim.subpopulations.individuals
        sim.demandPhenotype(NULL, "quant")
        phenotypes = inds.quant
        optimum = OPTIMUM.mapValue(inds.xy)
        inds.fitnessScaling = asFloat(1) + dnorm(phenotypes, optimum, SIGMA_K)
        inds.z = phenotypes
        inds.color = OPTIMUM.mapColor(phenotypes)
        i1.evaluate(p1)
        competition = sapply(inds, "sum(i1.strength(applyValue));")
        effects = asFloat(1) - competition/size(inds)
        inds.fitnessScaling = inds.fitnessScaling * effects
    }),

    slim_block(2, Inf, first(), {
        i2.evaluate(p1)
    }),

    slim_block(mateChoice(), {
        return(i2.strength(individual))
    }),

    slim_block(10000, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_17_11_script, "original_slim") <- slimr::slim_get_recipe("17.11")
