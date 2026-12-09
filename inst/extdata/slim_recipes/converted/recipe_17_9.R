## SLiM 6.0 recipe 17.9: Speciation due to spatial variation in selection
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_9_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("SIGMA_C", 0.1)
        defineConstant("SIGMA_K", 0.5)
        defineConstant("SIGMA_M", 0.1)
        defineConstant("SLOPE", asFloat(1))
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
        p1.setSpatialBounds(c(asFloat(0), asFloat(0), -SLOPE, asFloat(1), asFloat(1), SLOPE))
        p1.individuals.setSpatialPosition(p1.pointUniform(N))
        p1.individuals.z = asFloat(0)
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
        optima = (inds.x - 0.5) * SLOPE
        inds.fitnessScaling = asFloat(1) + dnorm(phenotypes, optima, SIGMA_K)
        inds.z = phenotypes
        for (ind in inds) {
            hue = ((ind.z + SLOPE)/(SLOPE * 2)) * 0.66
            ind.color = rgb2color(hsv2rgb(c(hue, asFloat(1), asFloat(1))))
        }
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

    slim_block(1, 5001, late(), {
        if (sim.cycle == 1) cat("  cyc    mean      sd\n")
        if (sim.cycle%%100 == 1) {
            phenotypes = p1.individuals.z
            cat(format("%%5d  ", sim.cycle))
            cat(format("%%6.2f  ", mean(phenotypes)))
            cat(format("%%6.2f\n", sd(phenotypes)))
        }
    })
)

attr(recipe_17_9_script, "original_slim") <- slimr::slim_get_recipe("17.9")
