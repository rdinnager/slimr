## SLiM 6.0 recipe 4.2.3: Basic output, Sampling individuals for output
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_4_2_3_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.01)
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.01))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
        sim.addSubpop("p2", 500)
        p1.setMigrationRates(p2, 0.01)
        p2.setMigrationRates(p1, 0.01)
    }),

    slim_block(10000, late(), {
        allIndividuals = sim.subpopulations.individuals
        w = asFloat(allIndividuals.countOfMutationsOfType(m2) + 1)
        sampledIndividuals = sample(allIndividuals, 10, weights = w)
        sampledIndividuals.haplosomes.outputHaplosomes()
    })
)

attr(recipe_4_2_3_script, "original_slim") <- slimr::slim_get_recipe("4.2.3")
