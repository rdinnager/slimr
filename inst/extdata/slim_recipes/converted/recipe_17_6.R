## SLiM 6.0 recipe 17.6: Divergence due to phenotypic competition with an interaction() callback
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_6_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("OPTIMUM", asFloat(5))
        defineConstant("SIGMA_K", asFloat(1))
        defineConstant("SIGMA_C", 0.4)
        defineConstant("NORM", dnorm(asFloat(0), mean = 0, sd = SIGMA_C))
        initializeTrait("quant", "a")
        initializeMutationType("m1", NAN, "f", asFloat(0))
        initializeMutationType("m2", NAN, "n", asFloat(0), asFloat(1))
        initializeGenomicElementType("g1", c(m1, m2), c(1, 0.01))
        initializeGenomicElement(g1, 0, 100000 - 1)
        initializeMutationRate(1e-06)
        initializeRecombinationRate(1e-08)
        initializeInteractionType(1, "", reciprocal = T)
        i1.setInteractionFunction("f", asFloat(1))
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1, Inf, late(), {
        inds = sim.subpopulations.individuals
        sim.demandPhenotype(NULL, "quant")
        phenotypes = inds.quant
        inds.fitnessScaling = asFloat(1) + dnorm(phenotypes, OPTIMUM, SIGMA_K)
        i1.evaluate(p1)
        competition = sapply(inds, "sum(i1.strength(applyValue));")
        effects = asFloat(1) - competition/size(inds)
        inds.fitnessScaling = inds.fitnessScaling * effects
    }),

    slim_block(interaction(i1), {
        return(dnorm(exerter.quant, receiver.quant, SIGMA_C)/NORM)
    }),

    slim_block(1, 2001, late(), {
        if (sim.cycle == 1) cat("  cyc    mean      sd\n")
        if (sim.cycle%%100 == 1) {
            phenotypes = p1.individuals.quant
            cat(format("%%5d  ", sim.cycle))
            cat(format("%%6.2f  ", mean(phenotypes)))
            cat(format("%%6.2f\n", sd(phenotypes)))
        }
    })
)

attr(recipe_17_6_script, "original_slim") <- slimr::slim_get_recipe("17.6")
