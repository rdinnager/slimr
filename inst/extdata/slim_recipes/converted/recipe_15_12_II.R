## SLiM 6.0 recipe 15.12: Implementing a Wright-Fisher model with a nonWF model II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_12_II_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", asFloat(0), "f", -0.5)
        c(m1, m2) %.% convertToSubstitution = T
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.05))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(), {
        K = sim.getValue("K")
        inds = p1.individuals
        fitness = p1.cachedFitness(NULL)
        parents1 = sample(inds, K, replace = T, weights = fitness)
        parents2 = sample(inds, K, replace = T, weights = fitness)
        for (i in seqLen(K)) p1.addCrossed(parents1[i], parents2[i])
        self.active = 0
    }),

    slim_block(1, early(), {
        sim.setValue("K", 500)
        sim.addSubpop("p1", sim.getValue("K"))
    }),

    slim_block(survival(), {
        return((individual.age == 0))
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_15_12_II_script, "original_slim") <- slimr::slim_get_recipe("15.12_II")
