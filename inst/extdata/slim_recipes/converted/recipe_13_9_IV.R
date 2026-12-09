## SLiM 6.0 recipe 13.9: A variety of fitness functions IV (truncation selection)
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_13_9_IV_script <- slim_script(

    slim_block(initialize(), {
        initializeTrait("quant", "additive")
        initializeMutationType("m1", NAN, "f", asFloat(0))
        initializeMutationType("m2", NAN, "n", asFloat(0), 0.15)
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 5000)
    }),

    slim_block(10000, late(), {
        sim.demandPhenotype(NULL, "quant")
        inds = sim.subpopulations.individuals
        phenotypes = inds.quant
        cat("Phenotypes: " + mean(phenotypes))
    }),

    slim_block(10001, Inf, late(), {
        sim.demandPhenotype(NULL, "quant")
        inds = sim.subpopulations.individuals
        phenotypes = inds.quant
        inds.fitnessScaling = ifelse(phenotypes < asFloat(0), asFloat(0), asFloat(1))
        if (sim.cycle%%10 == 0) cat(", " + mean(phenotypes))
    }),

    slim_block(15000, late(), {
        m2muts = sim.mutationsOfType(m2)
        freqs = sim.mutationFrequencies(NULL, m2muts)
        effects = m2muts.quantEffectSize
        catn()
        print(cbind(freqs, effects))
    })
)

attr(recipe_13_9_IV_script, "original_slim") <- slimr::slim_get_recipe("13.9_IV")
