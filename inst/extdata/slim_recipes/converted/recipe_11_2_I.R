## SLiM 6.0 recipe 11.2: Sequential mate search I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_11_2_I_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", -0.025)
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.01))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1, 10001, early(), {
        if (sim.cycle%%1000 == 1) {
            fixedMuts = sum(sim.substitutions.mutationType == m2)
            osize = fixedMuts * 2 + p1.individuals.countOfMutationsOfType(m2)
            catn(sim.cycle + ": Mean ornament size == " + mean(osize))
        }
    }),

    slim_block(mateChoice(), {
        fixedMuts = sum(sim.substitutions.mutationType == m2)
        for (attempt in 1:5) {
            mate = sample(p1.individuals, 1, T, weights)
            osize = fixedMuts * 2 + mate.countOfMutationsOfType(m2)
            if (runif(1) < log(osize + 1) * 0.1 + attempt * 0.1) return(mate)
        }
        return(float(0))
    })
)

attr(recipe_11_2_I_script, "original_slim") <- slimr::slim_get_recipe("11.2_I")
