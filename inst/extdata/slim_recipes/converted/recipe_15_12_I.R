## SLiM 6.0 recipe 15.12: Implementing a Wright-Fisher model with a nonWF model I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_12_I_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeMutationType("m2", asFloat(0), "f", -0.5)
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.05))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(), {
        K = sim.getValue("K")
        parents1 = p1.sampleIndividuals(K, replace = T)
        parents2 = p1.sampleIndividuals(K, replace = T)
        for (i in seqLen(K)) p1.addCrossed(parents1[i], parents2[i])
        self.active = 0
    }),

    slim_block(1, early(), {
        sim.setValue("K", 500)
        sim.addSubpop("p1", sim.getValue("K"))
    }),

    slim_block(early(), {
        inds = sim.subpopulations.individuals
        inds[inds.age > 0] %.% fitnessScaling = asFloat(0)
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_15_12_I_script, "original_slim") <- slimr::slim_get_recipe("15.12_I")
