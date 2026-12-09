## SLiM 6.0 recipe 17.8: Sympatric speciation facilitated by assortative mating
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_8_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("OPTIMUM", asFloat(5))
        defineConstant("SIGMA_K", asFloat(1))
        defineConstant("SIGMA_C", 0.4)
        defineConstant("SIGMA_M", 0.5)
        defineConstant("NORM", dnorm(asFloat(0), mean = 0, sd = SIGMA_C))
        initializeSLiMOptions(dimensionality = "x")
        initializeTrait("quant", "a")
        initializeMutationType("m1", NAN, "f", asFloat(0))
        initializeMutationType("m2", NAN, "n", asFloat(0), asFloat(1))
        initializeGenomicElementType("g1", c(m1, m2), c(1, 0.01))
        initializeGenomicElement(g1, 0, 100000 - 1)
        initializeMutationRate(1e-06)
        initializeRecombinationRate(1e-08)
        initializeInteractionType(1, "x", reciprocal = T, maxDistance = SIGMA_C * 3)
        i1.setInteractionFunction("n", asFloat(1), SIGMA_C)
        initializeInteractionType(2, "x", reciprocal = T, maxDistance = SIGMA_M * 3)
        i2.setInteractionFunction("n", asFloat(1), SIGMA_M)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
        p1.setSpatialBounds(c(asFloat(0), asFloat(10)))
    }),

    slim_block(1, Inf, late(), {
        inds = sim.subpopulations.individuals
        sim.demandPhenotype(NULL, "quant")
        phenotypes = inds.quant
        inds.fitnessScaling = asFloat(1) + dnorm(phenotypes, OPTIMUM, SIGMA_K)
        inds.x = phenotypes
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

    slim_block(1, 2001, late(), {
        if (sim.cycle == 1) cat("  cyc    mean      sd\n")
        if (sim.cycle%%100 == 1) {
            phenotypes = p1.individuals.x
            cat(format("%%5d  ", sim.cycle))
            cat(format("%%6.2f  ", mean(phenotypes)))
            cat(format("%%6.2f\n", sd(phenotypes)))
        }
    })
)

attr(recipe_17_8_script, "original_slim") <- slimr::slim_get_recipe("17.8")
