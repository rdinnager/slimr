## SLiM 6.0 recipe 9.8: Fixation probabilities under Hill-Robertson interference
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_8_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-06)
        initializeMutationType("m1", 0.5, "f", 0.05)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 1000)
    }),

    slim_block(6000, late(), {
        s = 0.05
        N = 1000
        p_fix = (1 - exp(-2 * s))/(1 - exp(-4 * N * s))
        n_gens = 1000
        mu = 1e-06
        locus_size = 100000
        expected = mu * locus_size * n_gens * 2 * N * p_fix
        subs = sim.substitutions
        actual = sum(subs.fixationTick >= 5000)
        cat("P(fix) = " + p_fix + "\n")
        cat("Expected fixations: " + expected + "\n")
        cat("Actual fixations: " + actual + "\n")
        cat("Ratio, actual/expected: " + (actual/expected) + "\n")
    })
)

attr(recipe_9_8_script, "original_slim") <- slimr::slim_get_recipe("9.8")
