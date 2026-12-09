## SLiM 6.0 recipe 13.3: A simple quantitative-trait model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_13_3_script <- slim_script(

    slim_block(initialize(), {
        initializeTrait("trait1", "additive")
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "n", asFloat(0), 0.05)
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.01))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(late(), {
        sim.demandPhenotype(NULL, "trait1")
        inds = p1.individuals
        phenotype = inds.trait1
        fitness = dnorm(phenotype, asFloat(10), 0.5)/dnorm(asFloat(10), asFloat(10), 0.5)
        inds.fitnessScaling = fitness
    }),

    slim_block(20000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_13_3_script, "original_slim") <- slimr::slim_get_recipe("13.3")
